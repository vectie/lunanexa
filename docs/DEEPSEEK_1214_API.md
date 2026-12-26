# DeepSeek 1214 图文对话与工具调用

使用已获此模型授权的企业密钥。从 [模型列表](https://suanli.kechuangfuwu.com:8443/user/v1/models) 查看 `deepseek-v4.1-flash-1214` 的 `supports_tool_calls`、`input_modalities`、`max_input_tokens`、`default_output_tokens` 和 `max_output_tokens`。查询和对话都要带同一把密钥。客户端只需要配置 [OpenAI Base URL](https://suanli.kechuangfuwu.com:8443/user/v1)。

## 并发与排队

每个对话使用独立的 `X-Conversation-ID` 请求头，后续轮次和重试沿用原值。使用不超过 256 个字符的随机标识，不要放入密钥或对话内容。同一把密钥下，同一对话的请求依次执行。不同对话可并行，其他密钥有请求时按空出的名额轮换。未提供可靠标识的请求会独立调度。

从响应头 `X-LunaNexa-Queue-Ms` 查看估算和等待准入共用了多少毫秒。取消时关闭原请求，收到回复后不要自动重发。队列已满时返回 429，等待超时返回 503，重试前请退避。该响应头不包含模型读入提示词或生成回复的时间。

如需核对单次请求，可在 `POST /user/v1/chat/completions` 添加 `X-Moon-Trace-ID`，例如 `trace-42.a`。每次请求使用独立标识，限 1–128 个 ASCII 字母、数字或 `-_.:`，不要放入身份信息或密钥。公共 Qwen 4 和企业 DeepSeek 1214 的普通与流式请求成功时，均在 HTTP 响应头原样回传该标识。无效值会被忽略，鉴权等前置错误不保证回显。它不参与会话排队或 KV 复用。

## 复用自己的长对话前缀

新版网关和推理服务同时启用后，每次发送完整消息即可。保留历史顺序，把新问题追加在末尾。服务端在当前授权范围内匹配最长的已保存前缀，不向客户端返回缓存凭据。设置 `"cache_prompt": false` 可跳过本次读取和保存。通过响应或 SSE 末帧的 `usage.prompt_tokens_details.cached_tokens` 查看实际复用量。模型服务重启后首次请求需要重新计算。

### 仍返回临时凭据的旧版本

在模型列表中确认 `supports_prompt_cache` 为 `true`。使用同一个模型、同一把企业密钥和同一个会话的消息。

1. 首次请求加上顶层字段 `"cache_prompt": true`。在响应的 `usage.prompt_cache_key` 读取临时凭据。使用 SSE 时，在结束前最后一个带 `usage` 的数据帧中读取。
2. 后续请求仍发送完整的 `messages`，另加顶层字段 `prompt_cache_key`，值为第一步返回的字符串。可以在原文后追加新问题。
3. 从 `usage.prompt_tokens_details.cached_tokens` 读取实际复用的位置数。凭据过期、前缀内容变化或缓存被淘汰时，服务会重新计算。

当前运行时按 512 个位置对齐，只保存完整前缀，并始终重算最后一块。短请求可能没有凭据。凭据最长有效一小时，服务重启后失效。客户端应按账户和会话分开保管，避免把凭据写进网址、日志或共享记录。该选项不会自动开启其他模型的缓存。

## 发送两张图片

把下面的 JSON 保存为 `request.json`。内置的两张 PNG 依次为红、蓝。换图时保留 `data:image/…;base64,` 前缀。

```json
{
  "model": "deepseek-v4.1-flash-1214",
  "messages": [
    {
      "role": "user",
      "content": [
        {
          "type": "image_url",
          "image_url": {
            "url": "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAIAAAD91JpzAAAAGUlEQVR4AQEOAPH/APoAAPoAAAD6AAD6AAAfTgPpjZDYwgAAAABJRU5ErkJggg=="
          }
        },
        {
          "type": "text",
          "text": "再看下一张。"
        },
        {
          "type": "image_url",
          "image_url": {
            "url": "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAIAAAD91JpzAAAAGUlEQVR4AQEOAPH/AAAA/wAA/wAAAP8AAP8X9gP9z4n3RAAAAABJRU5ErkJggg=="
          }
        },
        {
          "type": "text",
          "text": "请按顺序写出两张图的颜色。"
        }
      ]
    }
  ],
  "max_completion_tokens": 32,
  "stream": false
}
```

从已配置 `LUNANEXA_MAAS_API_KEY` 的终端发送请求。密钥通过管道传入。

```sh
printf 'Authorization: Bearer %s\n' "$LUNANEXA_MAAS_API_KEY" |
  curl --fail-with-body -sS -N -H @- -H 'Content-Type: application/json' \
    --data-binary @request.json \
    https://suanli.kechuangfuwu.com:8443/user/v1/chat/completions
```

## 调用客户端函数

在 WorkBuddy 的自定义协议中填写 [Chat Completions 完整地址](https://suanli.kechuangfuwu.com:8443/user/v1/chat/completions)，模型填 `deepseek-v4.1-flash-1214`。当模型列表返回 `supports_tool_calls: true` 时，可以同时开启工具调用和图片输入。

下面的请求可用上面的命令发送。示例函数由客户端提供。

```json
{
  "model": "deepseek-v4.1-flash-1214",
  "messages": [{"role": "user", "content": "请查货号 ZX-85 的每箱件数。"}],
  "tools": [{
    "type": "function",
    "function": {
      "name": "lookup_pack",
      "description": "根据货号查询每箱件数",
      "parameters": {
        "type": "object",
        "properties": {"sku": {"type": "string"}},
        "required": ["sku"]
      }
    }
  }],
  "tool_choice": "auto",
  "parallel_tool_calls": false,
  "max_completion_tokens": 512
}
```

1. 当 `finish_reason` 为 `tool_calls`，把返回的 `choices[0].message` 原样追加到 `messages`。流式请求先按 `delta.tool_calls[].index` 合并片段，等到完整结束再处理。
2. 解析 `function.arguments` 里的 JSON 字符串，在客户端校验函数名、参数和执行权限。执行后为每个调用追加一条结果，例如 `{"role":"tool","tool_call_id":"实际返回的调用 ID","content":"{\"per_pack\":37}"}`。
3. 带上完整消息历史和工具定义再次请求，直到 `finish_reason` 为 `stop`。若返回 `length` 或连接中断，请勿执行残缺调用。

`tool_choice` 支持 `auto`、`none`、`required` 和 `{"type":"function","function":{"name":"lookup_pack"}}`。只指定本轮所需的函数，回传结果后改回 `auto`，让模型可以结束对话。启用并行时须回传全部 ID 对应的结果。

## 输入与输出

- 用户消息可以交错放置文字、PNG、JPEG 和静态 WebP。请传内嵌图片数据，远程网址和本地文件路径不会被读取。
- 输入上限 524,288 个位置，含模板、历史消息、图片、工具定义和回传结果。每张图最多占 1,024 个位置，所有图片共用 4,096 个位置和 16,777,216 个解码像素。包括 Base64 的请求体请控制在 8 MiB 内。
- 输出默认 **32,768**，最高 **131,072**，与 524,288 输入分别计数。可设置 `max_completion_tokens` 或 `max_tokens`，同时给出时值须一致。省略或填 null 使用默认值。模型可以提前结束。客户端显式发送的旧值 16,384 仍会生效。
- 长文请使用 `"stream": true`，按 SSE 读取。忽略以冒号开头的保活行，保留末尾的 `usage` 和 `finish_reason`，核对 `[DONE]`。网关允许连续读写之间空闲 240 秒。客户端也要给预填充和生成留出时间。
- 双机部署启用分页，最多同时推进 8 路请求。较长请求使用分页存储，切换开销受输入长度和并发数影响。遇到 503 时稍后重试。收到部分输出后若连接中断，先检查是否收到完整结束标记。

## 工具调用验收

同一把企业密钥在启用前发送带工具的请求返回 HTTP 400。启用后，模型列表返回 `supports_tool_calls: true`。以下函数由测试客户端本地执行，货号与库存为测试数据。

| 模式 | 第一次调用 | 第二次调用 | 最终回答 |
|---|---|---|---|
| JSON | `lookup_pack("ZX-85") → 37` | `multiply(37, 7) → 259` | 259 |
| SSE | `lookup_pack("ZX-85") → 43` | `multiply(43, 7) → 301` | 301 |

两轮调用都由模型自动选择。单轮并行测试中，两条结果倒序回传，仍能正确对应各自货号。重复或缺少调用 ID 返回 400。截断到 3 个输出 token 时返回 `length`，没有可执行调用。匿名请求返回 401。

## 图文验收记录

在已授权的客户端通过 8443 公网入口验证，上面的中文请求返回“第一张图是红色，第二张图是蓝色。”另一次英文双图请求交换图片顺序后，回答从 `Red, Blue` 变成 `Blue, Red`。把输出限制为 1 时仅返回 `Blue`，结束原因为 `length`。

双图长文请求输入 80,915 个位置，输出 7 个 token，编号和两张图的信息均正确。HTTP 200，耗时 290.49 秒，18 次保活后收到一个 `[DONE]`。未携带密钥的请求返回 401。满长 524,288 输入和 16,384 输出在推理服务直连测试中完成，公网这次验证到 80,915 个输入位置。
