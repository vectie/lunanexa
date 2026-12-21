# DeepSeek 1214 图文对话

使用已获此模型授权的企业密钥。从 [模型列表](https://suanli.kechuangfuwu.com:8443/user/v1/models) 查看 `deepseek-v4.1-flash-1214` 的 `input_modalities`、`max_input_tokens` 和 `max_output_tokens`。查询和对话都要带同一把密钥。客户端只需要配置 [OpenAI Base URL](https://suanli.kechuangfuwu.com:8443/user/v1)。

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

## 输入与输出

- 用户消息可以交错放置文字、PNG、JPEG 和静态 WebP。请传内嵌图片数据，远程网址和本地文件路径不会被读取。
- 输入上限 524,288 个位置，含模板、历史消息和图片。每张图最多占 1,024 个位置，所有图片共用 4,096 个位置和 16,777,216 个解码像素。包括 Base64 的请求体请控制在 8 MiB 内。
- 输出上限 16,384 tokens。设置 `max_completion_tokens` 或 `max_tokens`，两者同时给出时值须一致。省略时该部署默认 128。
- 长文请使用 `"stream": true`，按 SSE 读取。忽略以冒号开头的保活行，保留末尾的 `usage` 和 `finish_reason`，核对 `[DONE]`。网关允许连续读写之间空闲 240 秒。客户端也要给预填充和生成留出时间。
- 服务同一时间处理一条序列。遇到 503 时稍后重试。收到部分输出后若连接中断，先检查是否收到完整结束标记。

## 验收记录

在已授权的客户端通过 8443 公网入口验证，上面的中文请求返回“第一张图是红色，第二张图是蓝色。”另一次英文双图请求交换图片顺序后，回答从 `Red, Blue` 变成 `Blue, Red`。把输出限制为 1 时仅返回 `Blue`，结束原因为 `length`。

双图长文请求输入 80,915 个位置，输出 7 个 token，编号和两张图的信息均正确。HTTP 200，耗时 290.49 秒，18 次保活后收到一个 `[DONE]`。未携带密钥的请求返回 401。满长 524,288 输入和 16,384 输出在推理服务直连测试中完成，公网这次验证到 80,915 个输入位置。
