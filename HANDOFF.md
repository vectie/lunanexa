# Product simplification - 2026-11-04

## 2026-12-27 · 企业应用启动与模型恢复

从正式应用卡片计时到主按钮可用，分开记录模型变化导致的实例重建。
不要把并行资源耗时相加，也不要用部署更新成功代替模型就绪。
工作区已运行时，MoonDesk、MoonTown、MoonRobo 两轮平均分别由
4.95 / 4.82 / 3.82 秒降到 0.78 / 2.99 / 2.03 秒。

凭据兑换与心跳过去会重写包含全部推理回执的控制快照。v8 按审计序号和节点做增量提交，
读取恢复态须合并三个增量表，直接读控制快照会看到旧心跳。旧版降级须停写后先合并。
模型恢复会改变应用默认模型。切回旧模板时曾发生目标 1、实际 0 的停滞，
不能把历史 Failed Pod 当作仍在写入的工作区。保留单写者约束并按版本触发一次协调。
[分段实测和异常样本](docs/PORTAL_SIMPLIFICATION.md) · [发布与回退](docs/PRODUCTION_SOURCE.md)

## 2026-12-26 · 企业工作区版本与数据

更新门户或网关不会替换正在运行的应用。网关的下一次启动配置、运行中的工作区、
暂停工作区保留的启动镜像三处都要核对。此次发现两个停用桌面还引用十月版本，
已只更新镜像并保持停机。升级前备份原卷，升级后从正式卡片进入，再核对原卷、
文件摘要、运行程序及浏览器资源。不要用镜像就绪代替登录态检查。
见[应用版本与回退](docs/PRODUCTION_SOURCE.md)和[逐项验收](docs/PORTAL_SIMPLIFICATION.md)。

## 2026-12-26 · 应用图标随门户及工作区一起验收

企业门户曾更新了页面和脚本，实际仍从旧基础镜像读取应用图标。新旧页面都要带上各自的
SVG 版本，即使 JS 相同也要校验。不要用文件是否存在来判定企业开通了哪些应用。
发布后从正式入口进入工作区并核对应用实际返回的 SVG，门户图标更新不会自动替换工作区内部文件。
MoonTown 的静态资源变更还要更新资源清单，保留原有完整镜像和子路径适配。
见[版本和回退](docs/PRODUCTION_SOURCE.md)与[登录态记录](docs/PORTAL_SIMPLIFICATION.md)。

## 2026-12-26 · 两端登录态交接与按需读取

运行服务和用户页曾分别等待折叠区的模型池、活动副本探测。列表先读持久化记录，
展开后再采样，保留独立的加载、失败与重试状态。放置页面先列机器标识，名称异步填充。
历史部署行必须复核当前预留归属和同机运行状态。企业启停回读中，过期过渡状态不能证明请求已被受理。
从待办进入告警时带上范围并清除旧分页。节点证据应在 Rabbita 完成渲染后聚焦，
单独在消息处理时安排动画帧会早于 DOM 更新。返回待办立即重读队列，节点轮询不再覆盖队列。
操作及测试边界见[逐页台账](docs/PORTAL_SIMPLIFICATION.md)和[正式源码](docs/PRODUCTION_SOURCE.md)。

## 2026-12-26 · 入口性能与实际应用验收

目录每次重探下架媒体和无关模型曾令登录平均等待十余秒。先按发布与授权缩小候选，
每个监听器按路由合并后台探测。10 秒后按需更新，30 秒后旧样本不能宣告就绪。
不得缓存成员权限、组织目录或签发结果。实际启动重新核对，每次只使用本次授权的模型。
检查尚未完成时，“全部已授权模型”不能退化为最先响应的一个。明确单选走独立路径。

工作区启动失败要分别检查 Kubernetes API 的实际地址、声明式镜像与当前字段归属、
入口和工作区镜像内的可执行文件，以及已登录的子路径。此次修正两处网络策略中陈旧的
6443 目标，保留独立的存储端口。工作区原数据卷保留。容器就绪不能证明浏览器身份已就绪，
预览页退出后还应检查网关是否重启。控制器就绪同样不能代替模型路由和公网推理验收。

[正式登录态和性能台账](docs/PORTAL_SIMPLIFICATION.md) · [组件版本与回滚](docs/PRODUCTION_SOURCE.md)

## 2026-12-26 · 门户静态资源与网关断连

正式站在更新前已出现网关退出码 139。客户端在普通响应传输中断开时，
网关不能在已写出的响应后追加 503。用回环测试让客户端读完首字节即关闭，
同时保留发送响应头之前的上游故障处理。原生和 JS 验收结果见[发布记录](docs/PRODUCTION_SOURCE.md)。

发布时先预载脚本，核对旧、新版本哈希后再切换 HTML。
首次检查紧跟滚动更新，两个服务尚未读到新脚本，已退回旧配置。
等待服务端点更新并限次重试后，两代脚本均校验通过。保留企业端原有下架列表。

## 2026-12-26 · 流式计量修复与完整原生验收

Qwen 4 同题普通请求为 43 输入、4 输出，修复前 SSE 为 0、0，但运行时两次合计为 86、8。
托管 Chat Completions 请求需由控制器主动设置 `stream_options.include_usage=true`。
遇到 `finish_reason` 后仍需读取 `choices=[]` 的独立用量事件，再处理 `[DONE]`。
普通请求和外部供应商请求保持原格式。复测 SSE 与普通请求的用量一致，回执和运行时对账见[发布记录](docs/PRODUCTION_SOURCE.md)。

MoonLeaf 文本恢复和 pdflite 严格解码都曾引用旧 flate。按[工作区说明](docs/development/PDF_READER.md)
固定两处依赖。仅升级注册表中的 PDF 解析器会让 q/Q 字体恢复回归。镜像构建另需
MoonLeaf 的 csv、jsontable、xls 和 pdflite 的 core、crypt_core 源码。

生产标签原有的 API 测试驱动在单个事件循环里并发运行 10 例，5 秒取消回调实测延迟到
18.26 秒。调低原生构建 jobs 或切换临时目录都未消除该超时。同步主线 `api/moon.pkg`
的 `max_concurrent_tests = 2` 后全套通过，用例内部并发、超时和生产推理参数不变。

## 2026-12-26 · 公共与企业模型追踪验收

主线 `ab0e8a9` 已应用到[生产控制器](docs/PRODUCTION_SOURCE.md)，源码标签
`production/control-b0c8bdf4`。两款模型的普通和流式推理均返回 200，四次
追踪头完全匹配。两个 SSE 的首段内容分别在 550 ms 和 263 ms 到达，两者
均正常结束。Qwen 4 的 SSE 有正文，末帧用量却报告 `completion_tokens=0`，
需另行核对计量口径。控制器就绪 29 秒，公共模型路由就绪 166 秒，两者需单独验收。

## 2026-12-25 · 公网双模型追踪验收

用同一把企业密钥各发一条 JSON 和 SSE。Qwen 4 与 DeepSeek 1214 均返回
200，算术答案、模型 ID、`finish_reason=stop` 均正确，两条流均有 `[DONE]`。
只有 DeepSeek 的两条响应原样回传了 `X-Moon-Trace-ID`。
在 `production/control-23605a63` 中，私有聊天在 `api/private_chat_grant.mbt`
设置响应头。公共路径在 `api/server.mbt` 分别写普通和流式响应，两处均未设置该头。
身份网关仅转发匹配的回传值。今后应分别核对两条路径的响应头和内容。

## 2026-12-25 · 私有推理追踪上线

正式站身份网关会过滤双向请求头。只改控制器无法让客户端收到
`X-Moon-Trace-ID`。网关只转发合法的聊天请求标识，并校验上游回传值。
生产配置沿用原模型池，构建请用[生产源码索引](docs/PRODUCTION_SOURCE.md)中的
`production/control-23605a63`。控制器就绪后还要等公共 Qwen 重新加载并确认路由。
本次控制器用时 29 秒，公共路由在切换开始后 167 秒就绪。通知投递在切换前已降级。

## 2026-12-25 · 私有推理按会话借用空槽

同一把已授权密钥的独立会话可以用满引擎声明的槽位。2,048 个未缓存
token 的分界只影响排队次序。相同会话、待发布的共享前缀、KV 容量
和授权检查继续生效。生产验证使用[原生控制器基线及调度补丁](docs/PRODUCTION_SOURCE.md)。
控制器单副本重建会短暂影响入口，切换前确认空闲，等待所有容器就绪。

## 2026-12-24 · opt26 双机测量

[LunaFlux 四组计时、补丁和配置](https://github.com/vectie/lunaflux/blob/44bcb327e2e682db80247ee3931082096257b9a3/docs/DEEPSEEK_1214_OPT26_20261224.md)。
同一计数题、各冷加载一次。opt26 默认 110.63 token/s，直接前版 110.34，
5 位变换与路由混合版 109.95，关闭两项融合 109.85。四组均通过流式计数和
非流式结构化输出校验。GPU 活动空档的变化大于整步净收益，单轮结果不足以
判定生产吞吐提升。保留原发布清单和 KV 目录，未将实验程序标记为线上版本。

16:37 管理端回到 ready。两端程序及模块摘要分别为 `a788c00e`、`111d3299`，
8 槽、524,288 输入、共享 KV，自动重启为零。关闭 CUPTI 后，同题回环流式
首字 208.297 ms、解码 111.33 token/s，非流式 JSON 题 990 ms。两题输出摘要
均与四组实验一致。该回环数据不含公网链路，采集开销不同，单独记录。

## 2026-12-24 · 线上版本的源码定位

[检出指令与校验范围](docs/PRODUCTION_SOURCE.md)。控制器、发布进程及身份网关有独立的构建目录。
只看最近一次提交会遗漏仍在服的旧分支。按组件核对源码和部署文件，两个门户的 JS 均与重建结果一致。
控制器等三个原生服务用独立标签保留，后续改动留在 main。这里只同步源码，不切换服务。

## 2026-12-24 · opt25 远端版与企业在服版对照

[三版单轮七阶段对照](../lunaflux/docs/DEEPSEEK_1214_OPT25_20261224.md)。
正式程序与远端父提交不同。保留本地改动，在独立工作区拉取 `b2f5d3057`。
带 CUPTI 的同题速度为前版 87.43、opt25 87.03、在服 108.26 token/s。
远端仍是 LFV8、最高输出 16K，不要直接覆盖 LFV9。15:09 确认双机恢复
`a788c00e`，8 路、512K、共享 KV、最高输出 128K，管理端就绪，
公网普通和流式响应均正确。仅切换 .178/.179 的诊断进程，未调整 .177。

## 2026-12-24 · DeepSeek 双机控制通道按步复用，正式上线

[发布、回滚与公网验收](docs/DEEPSEEK_1214_OUTPUT_20261224.md)。
14:38 管理端显示 .178/.179 在服 `a788c00e`，可回滚 `133ed3e0`。未动 .177。
保留 8 路、512K、共享 KV。LFV9 要求成组升级。每次神经草稿和验证成对完成，
会话写回 HTTP 时释放双机通道。不同会话实测 8 路同时解码，取消一路后补位首字
600 ms，其余 7 路均完整正确。同会话两条顺序输出。长流期间短问答与工具请求先完成。
单流计数题从 99.91 升至 112.56 token/s。四位数起点与重复占位文本算术题
出现答案偏差，记录已单列，不作为正确性通过。仅凭连接数或排队归零不能判断并发成功。

## 2026-12-24 · DeepSeek 权重解码、系数融合与 KV 分块

[双机单轮记录与源码对照](../lunaflux/docs/DEEPSEEK_1214_NOP_20261224.md)。
同一通信位置，融合后混合系数 4.286 → 2.272 ms，整步 52.818 → 51.339 ms。
最快 115.10 token/s，距 TensorFold 历史同题 7.382 ms/步。系数内核剩余差额
大多与通信重叠，不能当作等额的端到端潜力。Gate/Up 改动只省 0.014 ms，
KV 分块含归并省 0.598 ms。三项全开未胜出。7 组输出一致，实验未转正式。
.178/.179 已恢复原程序，状态 HTTP 200、8 槽、512K 和共享 KV。未动 .177。

## 2026-12-24 · DeepSeek 四路 K 分块、通信重叠及草稿缩减

[LunaFlux 单轮对照及两卡计时](../lunaflux/docs/DEEPSEEK_1214_KLM_20261224.md)。
本轮最快为 M 单开，112.43 token/s，距 TensorFold 历史同题 8.599 ms/步。
K 的 Gate/Up 省 0.494 ms，但累加结果有变化。L 挤掉已有的算术重叠，
通信和残差合计增加 1.137 ms。M 选词省 0.103 ms。候选宽度可改变验证步形状，
五行验证不能误计为草稿。合并没有刷新上轮最快纪录。未发布，.178/.179
已恢复原版，状态 200。未调整 .177。

## 2026-12-24 · DeepSeek 双机通信、Gate/Up、草稿

[LunaFlux 逐项实测及 TensorFold 对照](../lunaflux/docs/DEEPSEEK_1214_TRI_20261224.md)。
在 .178/.179 同一隔离进程内各跑同题一轮。合并从 59.580 降至 52.454 ms/步，
距 TensorFold 历史同题还差 8.496 ms/步。短指令改走 RoCE 后，独立通信合计省
2.845 ms/步。Gate/Up 省 0.402，合并草稿候选交换却使选词多花 0.210。
整轮差值还包括主卡活动空档，不能累加单项收益。单请求控制协议不能直接接入
多槽服务。原版 8 槽、512K 和共享 KV 已恢复，状态 200。未改 .177 或公网配置。

## 2026-12-24 · DeepSeek 解码剩余四项逐一验证

[LunaFlux 同题实测、实现与恢复记录](../lunaflux/docs/DEEPSEEK_1214_FOUR_20261224.md)。
同一进程六种配置各一轮。合并从 58.961 降到 55.950 ms/步，距 TensorFold 历史同题仍差
11.992 ms/步。主卡通信改动的目标阶段慢 0.402 ms，不能把整轮缩短算作通信收益。
草稿候选筛选会改变置信度。实验版未上线，双机已恢复原 8 槽、512K、共享 KV 服务，
状态接口 200，公共 Qwen 未调整。

## 2026-12-24 · DeepSeek 双机解码三项实测

[分项结果、代码与恢复记录](../lunaflux/docs/DEEPSEEK_1214_ABC_20261224.md)。
同题各一轮，基线 62.447 ms/步，合并 57.095，距历史 TensorFold 同题仍差 13.137。
预取与计算重叠仍会拖慢注意力和残差混合，不能直接相加各项省时。
诊断版仅限隔离测试。双机已恢复原版本，健康检查 200，8 槽、512K、共享 KV 保留。
公共 Qwen 未调整。103.50 token/s 是诊断版单请求结果，不能作为线上吞吐承诺。

## 2026-12-24 · DeepSeek 六行解码的主要差异

[LunaFlux 源码、编译产物和逐层对照](../lunaflux/docs/DEEPSEEK_1214_MAJOR_FACTORS_20261224.md)
单独看主卡路由 Gate/Up 仍比对方整段慢 1.971 ms。区分跨阶段权重预取和内核内部预取。
预取时长大部分已被其他工作覆盖，不能与可节约的等待时间相加。仅在构建机分析归档数据，未更改服务。

## 2026-12-24 · DeepSeek 双机新实验与恢复

[21 项实验记录](../lunaflux/docs/DEEPSEEK_1214_NEW_PROBES_20261224.md) 在同一条请求中交替改变两卡提交时刻。
副卡延迟约 0.81 ms 时，主卡首次目标发布多等 0.77 ms。诊断通信时需把先到等待和报文本身分开。
同层最后一次原版计算也会因缓存升温变快，Q-B 重排的首次对照差值不能直接当作服务收益。

维护仅涉及企业双机，主卡记录 10:57:39 停止、11:04:25 原版就绪。
两端原程序及内核配置已核对，状态 HTTP 200，8 槽、512K。已清理临时进程、监听、恢复定时器和节点诊断目录。
公共 Qwen、平台路由、模型配方均未调整。只测了诊断端口的一条推理，未发第二条公网请求。

## 2026-12-24 · DeepSeek decode analysis

The LunaFlux [seven-stage analysis](../lunaflux/docs/DEEPSEEK_1214_SEVEN_STAGES_20261224.md)
maps each stage to three hypotheses and source locations. A long first
publisher on the leader can include time waiting for the other rank to
start. Compare both ranks and separate this from the remaining 79 sites.
The report uses existing traces only. No service or model changes.

## 2026-12-24 · DeepSeek single-round trace and restoration

Idle check passed. The enterprise service was offline from 02:51:38 to
about 03:02:44 China time for a private TensorFold then LunaFlux comparison.
The historical TensorFold rank handshake file had expired. Use an ephemeral
pair for the private test and remove it with the trace units. The initial
startup exited before loading. Each engine received one timed request.
See LunaFlux `docs/DEEPSEEK_1214_STEP_ACCOUNT_20261224.md` for the
17.308 ms/step result. Verify the production hash on both ranks after
stopping the temporary units. The original 133ed3e0 release resumed with
8 lanes, 524288 context and shared KV. Public streaming returned 200, one
valid token and a complete end frame. Public Qwen remained untouched.

## 2026-12-24 · Expert interval follow-up

LunaFlux's `docs/DEEPSEEK_1214_MOE_20261224.md` compares the two original
TensorFold x3ld_epi kernels and three isolated changes on the same GB10.
Only one timed pair per shape. The 0.85 ms warp-K saving applies to a
controlled six-row, 26-expert example. It is not a measured production
gain. Neither the enterprise release nor public Qwen was changed.

## 2026-12-24 · Enterprise DeepSeek paired diagnostics

The [operator record](docs/DEEPSEEK_1214_OUTPUT_20261224.md) covers the
temporary 025739af diagnostic and verified return to 133ed3e0. Check
each archived manifest from its own directory because the role config
paths are relative. Both original manifests and the 276139a2 rollback
option were restored. The public stream passed and both long controls
matched after restore. Keep five neural drafts and 16-way projection
splitting. The post-arrival portion of 80 exchanges is about 1.35 ms on
the repeat. The largest interval includes the expert block.

## 2026-12-24 · DeepSeek projection validation

The LunaFlux study in `docs/DEEPSEEK_1214_DENSE_DECODE_20261224.md`
produced offline candidate 3d6dca24 with module e8042913. No release
change. Continuous projection tests imply 0.24–0.40 ms savings over 40
layers at six rows. Do not apply kernel percentages to published token
rates. The previous public API figures remain the serving baseline.

## 2026-12-24 · DeepSeek 1214 decode

The [serving record](docs/DEEPSEEK_1214_OUTPUT_20261224.md) now covers
Dense 133ed3e0 on .178/.179 and the matched 276139a2 rollback. Keep each
host paired with its device module. Both versions expose 512K input, eight
lanes and shared KV. The new release used an empty cache store. It passed
two public eight-session rounds and reused 4,608 tokens on a repeat.
Median public code decode improved from 48.00 to 50.92 tokens/s. A synthetic
36-expert sweep overstates live gains when verified rows share experts.
The 196-token counting control keeps draft acceptance fixed at 162/162.
Use that case to time target verification separately from speculation.

## 2026-12-24 · DeepSeek 1214 output limits

Use the [release evidence](docs/DEEPSEEK_1214_OUTPUT_20261224.md) for the
earlier pair (Dense 70aac838, previous 30b037ca). An omitted private-chat
budget used to become an explicit 128 tokens before reaching the runtime.
Carry separate input, default output and maximum output through discovery,
grant selection, release metadata and client settings. A rollback to the
16K binary must also lower advertised limits. Explicit client budgets still
win. Do not use a 128K request with a short reply as evidence of 128K decoding.

The previous worker scanned the whole prompt at every BPE rank. Processing
within existing separator boundaries cut the two ledger tokenizations from
79/206 ms to 1/3 ms, with identical token IDs. 70aac838 measured 2,321
cold input tokens/s locally on the pair and 2,176 via public HTTPS.
Mixed and coding decode remained about 54 and 47 tokens/s. Keep the next
optimization focused on verification step time and accepted draft depth.
Eight real lanes and a 4,608-token prefix hit were verified separately.

## 2026-12-23 · Single-stream DeepSeek performance

Compare like timing boundaries in the [paired speed record](docs/DEEPSEEK_1214_SPEED_20261223.md).
Dense 666d9e49 delivered 2,162 cold input tokens/s over loopback and
1,895 over public HTTPS. Saving a reusable prefix requires a separate
measurement. Counting reached 94.5 decode tokens/s with every draft
accepted, versus 54.1 mixed and 48.0 coding. Check verification time per
step as well as tokens advanced per step. TensorFold used an isolated
32K pool in prior tests. The active 512K pair was never switched.

## 2026-12-23 · Greeting after an interrupted tool turn

Check the last completed assistant turn before attributing unexpected tool
calls to cross-session reuse. In a two-conversation incident the earlier
turn ended with HTTP 503. No assistant reply separated that task from a
later greeting. The first inference included ten messages and reused zero
positions. Its tool call preceded the other greeting. All twenty calls
across nine steps matched streamed call IDs and tool results in the same
client conversation. Step ten reached the 16,384 output limit with no
visible content. A length finish and a usage count do not prove that
the client received usable text. Incomplete tool markup must stay inert.

In an eight-request synthetic control, an unanswered task followed by
a greeting triggered a model tool proposal even with caching disabled.
A clean conversation reused 1,024 positions and greeted normally.
A terminal assistant boundary or explicit cancellation also prevented
the proposal. No tools were executed in the control. Preserve failed
turn boundaries in the calling client. The provider sees consecutive
user messages, which can also be legitimate multipart input. Do not
silently drop user messages or disable the prefix cache to compensate.

## 2026-12-23 · Paired release and cache compatibility

[Deployment, rollback, limits and timings](docs/PAIRED_RUNTIME_RELEASE.md).
Use the operator overview to switch the pre-verified pair when the private
queue is idle. The archived baseline and the active dense release have
different KV formats and independent roots. Never copy files between them.
The two runtime executables run with the same device image and provider.
Check both program digests and the actual prefill plan. A device image
alone cannot establish that the optimized path is active.

A 32K single-lane trial was not sufficient release evidence. With the
eight-lane paged plan 666d9e49, the same two cold prompts measured 2,153
input tokens/s on the leader, 1,947 via the test Mac and 1,865 via the
local public route. The separate 31,395-position repeated synthetic prompt
exceeded 2,600 on each public path without reuse. Keep the decayed time
and work totals together so the one-row tail cannot dominate the estimate.
Session, template and private scope rules still apply.
Controller recreation can briefly reload the public worker. A routine
pair rollout uses the separate supervisor and leaves the public route up.

## 2026-12-23 · Scoped KV reuse and measured latency

See the [P0–P4 measurements](docs/LUNACAKE_KV_REUSE_PLAN.md) and
[wire and registry contract](docs/INFERENCE_CAPACITY_V1.md). The initial
controller rollout used only reviewed synthetic templates. Do not infer
that arbitrary harness prefixes can cross an authorization boundary.
Keep cache owners distinct from sessions. Do not forward a client's
template header or echo the engine's coordination reference.

In the eight-session test the leading 30,720 positions required one
prefill and one root per tensor-parallel rank. Estimate again at publication
so a saved boundary is not priced as cold. Queue waiting overlaps the
publisher's compute. Only add durations from the same request. Profile
client first content separately from first SSE data and runtime first_ms.
A zero active KV count can coexist with substantial retained storage.

A controller recreation reloads the public Qwen worker. Wait for the
runtime and route and test inference, even after the controller is ready.
For the private pair, coordinate both systemd units. An orphaned follower
can hit its start limit while the leader is down. Check the unit and
reset its failed state before starting the pair. Keep the old and new
archive directories separate for rollback.

## 2026-12-23 · Private inference fairness and capacity v1

See the [wire contract](docs/INFERENCE_CAPACITY_V1.md), [admission
rules](docs/ARCHITECTURE.md#private-inference-admission) and
[two-client evidence](docs/INFERENCE_ACCEPTANCE.md). The private chat
route bypasses the general scheduler. The operator overview adds its
waiting count to the existing metric. Only a fresh measured prefill
estimate appears. The operator endpoint exposes no keys or session IDs.

- The gateway forwards only the external conversation hint on the chat
  path. The controller scopes it and owns waiting. Do not infer a session
  from credentials. Shared prompt cache keys are unsuitable as a global
  fallback. Leave the opt-in disabled unless there is a per-session guarantee.
- The engine returns explicit null for a missing rate. MoonBit derived
  optional fields decode absence, so normalize this one field before
  decoding. A fresh worker otherwise looks unavailable until a measurement.
  The operator report omits unknown times and uses decimal Int64 strings.
- Preserve the previous controller baseline while building the scoped
  release. The controller is a singleton. Drain first and verify public
  model discovery and real replies after epoch reconciliation. Public
  Qwen returned 503 during reload and recovered automatically.
- When publishing a hashed browser bundle, change the host file, container
  mount and versioned index together. Preserve the earlier script while
  caches turn over. The first update changed only the host paths and the
  script returned 404. Fetch the public script and check its digest in
  addition to the HTML and deployment readiness checks.
- Native check and 2,176 native tests passed. The 307 JS tests for the
  console and UI passed, as did the release scans and eight focused tests
  on the controller build host. The transitive flate deprecation remains.
  The operator browser was signed out, so the live signed-in layout remains
  unverified. The two-key measurements used the public endpoint directly.
  Automatic research remains paused by request. No MoonGate change.

## 2026-12-23 · Private chat in My models

The old private chat grant extended one credential. Its owner could discover
an additional alias at the OpenAI endpoint, but the portal only read managed
deployments and shared offers. Reissuing an unrelated key could never reproduce
that access. In the affected company the signed-in portal showed a stopped
GLM and a ready public Qwen, with no DeepSeek entry.

The optional `subjects` list on `LUNANEXA_PRIVATE_CHAT_GRANT` authorizes
private workspace members in the configured tenant and organization. Treat
the original key ID and entitlement as a compatibility pair. Do not replace
the ID each time a client connects. New credentials name the private alias
explicitly alongside any independently authorized shared alias. A private
service is read-only in the customer list. Reading the list checks the
upstream model ID with a bounded metadata request and allocates no GPU slot.
Do not add an invented deployment record or publish the worker origin.

Check the signed-in list, issue a key, verify public model discovery and a
real response for each alias. Check both ordinary and streaming requests.
An editor can retain its old credential in memory after a file change. Verify
the key actually used by the caller before attributing requests to a device.

### Production verification, December 23 (China time)

- Released the grant and discovery changes on the serving controller baseline
  separately from other workspace development. Kept its existing grant and
  upstream secret reference. Only the selected member was added. Current
  workspace builds also check the company/shared source pin on new keys.
- The single controller became ready at 19:05:58. Public Qwen reloaded under
  its new epoch. During recovery the old static Qwen 3.8 label appeared in
  the customer list and Qwen 4 returned 503. The runtime was ready at 19:08:10.
  A public Qwen 4 stream then returned the correct answer in 1.90 seconds.
  Pending improvement: preserve the current managed model label while it
  reloads. Do not interpret the fallback label as a working deployment.
- Refreshed the signed-in portal and opened DeepSeek 1214. It showed running,
  512K, no stop or switch actions and both newly issued 365-day keys. The
  portal's ordinary and streaming tests passed for each. The portal did not
  attest the service revision. Each public key listed exactly DeepSeek 1214
  and Qwen 4. Four independent calls returned 527 for 31 × 17, mixing JSON
  and SSE across keys. The old key retained discovery. GLM stayed stopped.
- The local research gateway read the dedicated local credential on restart.
  Its loopback chat endpoint returned 527 on DeepSeek. The test Mac's
  WorkBuddy, Harness and Kimi configuration read back the other credential.
  All three installed runners returned 527 on both models. Harness used the
  desktop provider settings and a temporary headless credentials overlay.
  Kimi prints a prefix before the numeric reply. Existing desktop processes
  may cache the previous key. TRAE still has no verified custom models.
- Native checks, all 2,167 tests, release checks and both serving-baseline
  disconnect tests passed. The transitive flate deprecation still prints.

## 2026-12-23 · Conversation scheduling in private chat

A message count is a history length, not a count of simultaneous inferences.
On the test Mac the old conversation ended with a 400 before slot acquisition.
A new conversation reached the worker with 14,019 input tokens, including 992
in the final user segment. It waited 212.694 s and used 20.857 s for prefill.
A distinct 125-message request processed 202,163 input tokens and completed
284 output tokens. A later burst admitted six two-message requests within one
second. The client then received six consecutive busy responses in a single
turn. No request identifier ties the burst to one client or conversation.

At 18:37:43 local time the eight slots held histories of 337, 38, 63, 9,
2, 10, 4 and 2 messages. Seven requests were waiting for GPU prefill
after the body had arrived. The worker had 234,779 prefill tokens left.
At 18:38:41 this fell to 204,640, with six waiting and one decoding.
Existing logs cannot reconstruct the session count. On the new worker,
report `identified_sessions` separately from `unidentified_lanes`. Never
treat a client retry, a shared prefix, or an open editor as a session count.

For attribution, compare live connections on the client and ingress while
the same requests are outstanding. At 18:39:33 and 18:40:43 the test Mac
had zero direct connections to the platform. Seven of the original eight
requests were still present. Its last desktop Harness turn ended at
18:15:59, before the earliest original admission at 18:20:09. Traefik saw
the cluster bridge as its peer. Do not attribute the workload to the Mac
or to an individual using the key, and do not infer a source for the
request that had already finished before the socket checks.

For private chat with scoped prefix reuse, accept an external
`X-Conversation-ID` on chat completions only. Bind the hint to the verified
credential and model and send one opaque `X-LunaFlux-Session` to the worker.
The cache namespace, authorization and accounting do not change. Never
accept a client-supplied worker header. If a deployment specifically uses
one cache key per conversation, `LUNANEXA_PRIVATE_CHAT_SESSION_HINT=prompt_cache_key`
enables a fallback for clients without the header. Leave this off for
shared cache keys. Anonymous turns stay independent. A scheduling hint
cannot enforce a per-user quota or identify a human.

On the test Mac with isolated profiles and a synthetic local responder,
Kimi Code CLI 2.2.0 used the same prompt cache key on continuation and
a different key on a new conversation. The CLI included with WorkBuddy
5.13.2 did the same using the conversation header. Its request and message
IDs changed on each turn. DeepSeek Harness 0.3.0-rc.4's installed OpenAI
request builder omitted the key by default. Setting the existing model's
`compat.promptCacheKeyMode` to `enabled` produced the same, same, different
pattern with synthetic session IDs. TRAE CN has no verified equivalent.
Do not infer conversation identity from an API key, IP or prompt similarity.

This is a source and isolated-test record. No desktop settings changed.
All 2,167 native tests and release checks passed. The existing transitive
flate deprecation notice remains.
The web gateway, controller and two-rank engine must all be upgraded and
validated together after traffic drains. Check overlapping requests in
one conversation, parallel conversations, cancellation and a bulk burst.
Do not mark the production path verified from offline client tests.

## 2026-12-23 · Private chat disconnects

After authenticating the request and consuming its body, race the private
relay against peer EOF. A client can leave before any upstream response
headers exist. Cancel the blocked POST or stream reader and close the
per-request worker connection. Keep the I/O deadline for stalled peers.
Do not treat SSE comments as user-visible text or as a substitute for
detecting cancellation. The worker finishes any in-flight paired operation
before releasing the lane.

Verify the whole path with a non-streaming active prefill and a queued
stream. Check the worker's authenticated loopback `/status` before and after
each client abort. Counts must return to the original baseline without
waiting for a reply, an idle timeout or a second retry. Only compare cold
work with cold work, using the same input and reporting the reused tokens.

The public entry has two HTTP relays. Fixing only the controller left
a non-streaming 29,428-token request running for 24.24 seconds despite
a client abort after 3.41 seconds. With both relays observing EOF, the
same size input was admitted at 17:56:35 and released by 17:56:42 without
a completion. End-to-end time includes dispatch and the current device
chunk. A queued stream must not depend on the next upstream heartbeat.

Ensure the binary mount directory itself is traversable by the gateway's
container user. An executable inside a group-only directory failed at
startup. Rolling replicas kept the previous entry available during the fix.

On the same synthetic 1,250-row file, the installed headless client on
the test Mac returned the exact hidden value in 28.277 s vs 79.399 s
to first visible text. Each tool result required 24,370 new tokens and
reused 5,120. A follow-up reused 29,184 and answered in 2.406 s. A fresh
four-line read retained the common prefix and answered in 6.336 s. These
are matched single observations, not concurrent-load percentiles. After
both rollouts, aborting a queued SSE call and an active JSON call produced
two worker disconnect events without stopping unrelated traffic.

## 2026-12-23 · Harness idle retry and stale work

Measure time to the first nonempty assistant text from the original user
action. The first tool call is a separate event. A read-only client test
invoked a tool in 8.4 s but the file result grew the next input to 29,514
tokens with 5,120 reused. With six requests active, the original prefill
reported 74.269 s work and 347.606 s wait. The client logged an idle timeout
at 300 s and retried after 0.49 s. The old attempt was still computing and
hit a broken pipe at the end of prefill. Stopped the isolated client after
584.4 s without text, before a second retry. Reading four lines from the
same synthetic file required only 693 uncached tokens on the tool return,
and answered correctly in 28.96 s under a different concurrent load.

Check for duplicate attempts and stale workers before extending timeouts.
Verify client disconnect propagation through the relay, including while a
prefill ticket is waiting, and separate work time from waits. A completed
request histogram alone misses callers that already timed out.

## 2026-12-23 · Verify tool execution separately from transport

A client can exit successfully and return a plausible file value without
ever reading the file. Use a different random value on each attempt. Require
the expected tool event, a completed result and the exact final answer.
Repeat with the same wording, then change one instruction at a time.

On the client Mac, Qwen with DeepSeek Harness read the file on one of three
initial attempts and on all three attempts with an explicit failure path.
With only a single read function in a separate API probe, automatic selection
sometimes produced a worker HTTP 200 followed by an invalid response at the
gateway. The streaming variant stopped with no content and no tool call.
Explicit function selection produced a valid call and final value. Check
payloads for usable output in addition to HTTP and SSE completion markers.
The reduced probe and the full harness have different tool and system inputs.

Check for exclusive benchmark jobs on both ranks before diagnosing a private
route. A successful model list can outlive the running chat process. Wait
for real completions after both workers return, then retest clients.

## 2026-12-22 · Public text recovery across controller restarts

The public assignment and the operation have separate lifetimes. A controller
restart advances the leadership epoch even if the original executable plan,
deployment generation, devices and lease remain unchanged. Reauthorize only
an exact match to that plan, the signed assignment, the current public service
claim and registry approval, under the resource and audit locks. A stale
signature, changed deployment, expired lease or stopped service must stay
closed. Recover through the normal five-second model service pass. Polling
the route must never itself publish or extend an assignment.

The Kubernetes runtime name includes the controller epoch. Expect a cold load
on recovery with this node build. Require a new matching heartbeat, endpoint
and real completion before counting recovery. Keep the previous native bundle
intact, check the live deployment revision before switching, and drain the
private chat relay too. Restarting the common controller closes its streams.

### Production acceptance · 2026-12-22 · China time

- Rolled the controller at 18:28:43, using the serving source baseline plus
  the recovery change. That baseline still accepts the deployed public
  adapter and predates the workspace's additional LunaFlux placement gate.
  Keep that gate in the workspace. Recheck adapter policy before upgrading
  the whole bundle. The public Qwen vision worker was ready by 18:31:28.
  The controller, assignment and heartbeat agreed at epoch 1262, generation
  103. The planned lease end was unchanged. No manual assignment replay or
  database edit was needed. Recovery still incurred about 165 s of cold load.
- Deployed DeepSeek after Qwen passed real completions. Retained the latest
  KV24 configuration on both ranks. Check the matching LunaFlux handoff for
  prefill contention, cache evidence and the native suite baseline.
- From the client Mac, the enterprise model list, JSON, complete SSE,
  adjacent user turns and tool round trips passed on both models. Test
  single images on Qwen. Its current recipe allows one image per prompt.
  Two images returned 502. The DeepSeek two-image check passed.
- WorkBuddy, DeepSeek Harness and Kimi Code passed arithmetic and random
  read-only file checks on both models through their installed runners.
  Used the same providers as the persisted desktop profiles and removed
  disposable profiles after comparing them. No client-side message merge.
  TRAE CN still needs both models added and tested from its desktop.
  Concurrent probes can hit the existing 429 limit. Run each acceptance
  path serially before the separate concurrency exercise.
- LunaNexa native checks and 2,162 tests passed. The isolated production
  build also passed the restart test. The dependency deprecation notice
  and pre-existing api/server.mbt formatting drift remain separate.

## Automatic KV reuse on the private route

Only the relay derives `X-LunaFlux-Cache-Scope` from the verified tenant,
organization, project, subject, credential ID and model. Construct fresh
upstream headers and keep both live grant checks. Upgrade the workers before
the relay. A legacy worker ignores the namespace and still expects a ticket.
Use the cached token count to distinguish a real hit from a successful call.

## 2026-12-22 · Separating public routing from harness compatibility

Model discovery, worker readiness and serving a completion are independent
checks. A shared Qwen worker passed health checks while the enterprise API
returned `503 SharedTrialModelUnavailable`. The assignment belonged to an
earlier controller epoch. Check the signed assignment against the current
controller before changing a client or key. Preserve the routing guard.

DeepSeek 1214 passed direct JSON, SSE and a two-request tool round trip.
DeepSeek Harness and Kimi Code sent adjacent user messages and received
the same generic 400 as an oversized input. Splitting a short text into
two or three user messages reproduced the error without tools. One user
message passed. In a disposable profile, combining only adjacent user text
also let the installed DeepSeek Harness runner answer with its tools intact.
Kimi Code reached the 330-second diagnostic deadline without an answer.
Keep this comparison separate from native client acceptance. Preserve tool
boundaries and part ordering in any future adapter fix.

Record client deadlines and prefill timing separately. A one-token WorkBuddy
answer took about 192 seconds in a shortened-prompt retest under load.
The runtime reported 176 seconds in the wait bucket, which includes shared
prefill work. Check the tool result and the final answer independently.
WorkBuddy first produced an incorrect file path. Given the absolute path
to an isolated test file, Read and the final random value both matched in
about 322 seconds, including about 271 seconds across two wait buckets.

## 2026-12-22 · Retiring a legacy route or hosted application

Treat the public path, NodePort, internal Service and managed runtime as
separate resources. Check both static Endpoints and their mirrored slices,
Traefik metrics, controller sidecars, trial configuration and current
connections. The old Qwen 4 direct route and NodePort shared a dead target.
The active managed model uses the standard API. The Qwen 3 trial proxy still
references internal DNS, so keep its ClusterIP when unpublishing the port.
The GLM registration is intentionally retained while its workers are stopped.

ComfyUI has separate personal, trial and image-generation components. Check
the gateway client ID and workspace container before scaling. The legacy
gateway selector also matches other WebIDE gateways. Remove only the old
workspace fallback from the shared listener and keep its API rule. Preserve
the workspace volumes. MoonTown still uses the isolated image adapter and
its private runtime. Do not retire the NVIDIA sharing profile with the app.

Remove the app from the launch catalog and trial offerings together. The
controller reads both at startup. To avoid interrupting inference, the
enterprise site can omit exact comma-separated IDs in the
`lunanexa-unpublished-clients` meta tag during a staged withdrawal. Keep
`comfyui` there on subsequent portal releases until the controller has
reloaded the catalog and the client list has been verified. This only
filters the UI. Withdraw the actual route and gateways independently.
Preload the versioned bundle before publishing the HTML. Keep the previous
bundle reachable and replace the temporary read-only site mounts together
when the next enterprise image includes the change.

## 2026-12-22 · Device-plugin clusters and DRA retirement

Check Helm release ownership separately from chart labels. A rendered chart
can leave a driver DaemonSet, independent DeviceClasses, admission policies
and a compute-domain binding even when there is no release to uninstall.
Check live claims, scheduled workload templates and agent allocation settings
before touching a driver. Keep the regular NVIDIA device plugin, the NVIDIA
RuntimeClass and the shared CDI configuration in place.

The Spark profile uses the NVIDIA extended resource. The parser still expects
`device_class_name`, but device-plugin workloads never issue a claim.
Render the node role from the same setting as the runtime, and rerun the
config phase before applying RBAC. Validate both allocation modes when
changing the renderer. Remove obsolete driver exemptions from the reservation
ConfigMap without rolling an active serving controller. Environment-based
configuration reloads at its next start. Verify warning events by object,
separately from GPU plugin readiness and model process continuity.

## 2026-12-22 · Keep ingress off enterprise compute nodes

Pool labels alone do not prevent the default scheduler from placing ingress
or its Helm installer on enterprise workers. Pin the packaged Traefik
Deployment with a matching HelmChartConfig and a management host selector.
Keep the old endpoint until the new one passes direct HTTPS checks, including
SNI, and existing requests drain. Confirm the installer image is available
on a management host before the rollout.

Apply the documented GPU NoSchedule taint to dedicated workers. An exclusive
workspace must tolerate both the GPU role and its exact reservation, while
keeping the controller-selected hostname. Shared workspaces get neither
exception. Existing ServiceLB pods can remain after tainting. Retire only
the affected pods after verifying the surviving ingress path. If the last
address lingers in Service status, a temporary metadata annotation on a
surviving ServiceLB pod prompts K3s to recalculate it. Verify actual pods,
both Service address lists and EndpointSlices separately. Recheck taints
when replacing a Node object. Keep public HTTP checks distinct from runtime
generation evidence during concurrent model updates.

## 2026-12-22 · K3s agents on hosts with multiple interfaces

A stale Wi-Fi InternalIP can survive a change to the wired address. Match
the host to the existing Node before acting. Pin `node-ip` and
`flannel-iface` in a K3s config drop-in and wait for the wired address
before agent startup. Check the service's KillMode and Delegate settings
and provide a second ready ingress path before restarting a singleton's
host agent. During migration, updated annotations can coexist with a stale
Node status that prevents network policy startup. If that happens, verify
the UID, new annotations and old InternalIP before correcting only that
status entry. Recheck host IPs, pod identities, model process start times
and ingress responses before draining the temporary path.

## 2026-12-21 · Deployment references and guide readiness

The image build passes a quoted environment reference before a command.
The layout helper binds a generated result before continuing its method
chain on the next line. Check these forms only in shell and MoonBit script
sources respectively. A literal, nonempty fallback or extra assignment
must still fail without printing its value.

The coursebook retains a reviewed evidence timestamp. Test readiness with
the Node test clock set relative to that timestamp. The default seven-day
boundary is inclusive and the next millisecond must return 503. Keep the
published evidence date and production policy independent of test runs.
Regenerate the checked-in test with `moon run docs-site/build.mbtx`.

## 2026-12-21 · Coursebook isolation checks

The coursebook test compares public client labels and route IDs in both
languages. Keep only its `docs-site/src/coursebook_tests/main.mbt` in the
client profile scan. Imports, `using` declarations and public response fields
still require checks. The package manifest and sibling sources stay under
the strict dependency rule. Use one directory separator after the scan root
so an explicit trailing slash preserves the Kubernetes adapter rules too.

## 2026-12-21 · GPU observations and PDF reader

Keep GPU observations separate from signed heartbeats and customer payloads.
The management portal ranks compute services by reported memory. Active
allocations can persist at zero utilization. Missing identity or stale data
must never be interpreted as idle. A container replacement can change the
full cgroup identity and needs a fresh policy review. Keep the event at
operator warning severity with an in-app delivery test. The critical severity
also selects a webhook. Use the GPU revision on the existing node poll to
avoid repeatedly reading the entire alert inbox. See
[GPU monitoring](docs/GPU_MONITORING.md) for the operating procedure.

The top-level workspace overrides MoonLeaf's nested workspace. Omitting
`../pdflite` silently selected the registry decoder and broke PDF font
restoration after `q` and `Q`. Keep the sibling source and the
[reader compatibility patch](docs/development/PDF_READER.md) together.
Both font regression cases passed in the outer workspace and with a freshly
patched reader source tree.

## 2026-12-21 · Private prefix cache

Keep `capabilities.prompt_cache` optional on the deployment grant. Only enable it with a paired worker that supports authenticated prefix paging. The relay still checks the live enterprise authorization on every request, including cache hits. Generic runtime flags do not opt a request into this path. Usage and SSE frames are streamed through unchanged. Never copy a handle into reports or observability. Verify both a changed suffix and a changed first message, since timing alone cannot demonstrate reuse.

Use the live controller source base when rolling the isolated API changes forward. Verify the old executable relinks byte-for-byte using the production runtime and native libraries. Keep the previous host directory for rollback. See [the client contract](docs/DEEPSEEK_1214_API.md).

## 2026-12-21 · GPU workload incident evidence

Capture the running executable, process tree, cgroup, network observations and
rotating proxy logs before cleanup when containment permits. Keep the original
bytes and digests in restricted evidence storage outside Git. A release label
or a matching installer cannot identify a missing executable.

Treat restored media and job directories as untrusted. An image suffix can
hide a serialized program, and the first object can end before executable
content in a later stream. Inspect statically. Keep writable job storage off
the interpreter search path. Verify every route into the runtime before
reopening access. An idle GPU and an unready proxy can coexist with ongoing
external requests.

Trace file-serving fallbacks to their backing volumes even after the primary
workload stops. Preserve exact filenames in a NUL-delimited inventory and
verify archive members against the source hashes. Classify suspicious media
by structure. A signature inside compressed image data alone is inconclusive.

Match the output path and line number in a recovered error to the exact
payload revision. An empty output file can result from redirection before a
child finishes. Check the historical volume, route and runtime identity before
attributing execution to a host. Separate repeated probes from evidence of
successful persistence or a shared operator.

When investigating GPU use, keep process memory, device utilization and
per-process utilization separate. An idle accelerator can still have large
allocations. Treat unavailable process metrics as unknown. Match the host
PID and start time to the running unit or pod and container IDs before
classifying an interpreter or worker process.

For host audits, verify the effective SSH policy and compare key fingerprints
with successful authentication events. Keep journal, rotated logs and login
databases separate when counting events. Verify a deleted process image
against the installed files or kernel module before attributing it to malware.

Record the audit start time on each endpoint. PowerShell script block logs
can contain the indicators passed to the collector, and a failed connection
through a jump host can put the target address in that host's SSH log.
Check the event type and time before attributing either to an intrusion.
Track unreachable hosts and unreadable privileged files separately.

For an unattributed authorized key, match the historical host key across
address changes and check the deployment log for the public key source,
target account and successful installation. File times apply to the entire
authorization file. A key comment alone cannot identify the person who
installed it.

Check the edge proxy and any direct service publishing separately after
stopping a workload. An unready host-network proxy can still receive
external requests. Keep historical port references separate from confirmed
traffic, and preserve trusted client identity in the edge audit trail.

Before disabling a secondary interface, check which link supplies DNS and
which address Kubernetes advertises. Verify both after the change even when
the wired default route stays up. Test host and forwarded traffic in an
isolated network namespace and use a timed rollback until a fresh management
session and workload health checks pass. An established socket can be idle.
Compare transfer timestamps, the running image and the owning service before
attributing traffic to a process.

Check host DNS, cluster service discovery and external DNS through CoreDNS
separately before and after restricting egress. K3s can select fallback
resolvers that differ from the host's upstream servers. A ready CoreDNS pod
can answer service names while public lookups fail.
On multihomed hosts, inspect DNS routing and active uplinks as well as the
main interface. A secondary link can advertise a resolver over IPv6 even
when DHCPv4 DNS is disabled. Validate generated network changes in isolation
before changing the management host.

## 2026-12-21 · Private chat function calls

- Tool definitions disappeared in the private payload builder and the relay rejected tool requests. Keep discovery and forwarding tied to the same optional grant capability. Omission leaves function calling off.
- Roll out the runtime first. Enable `capabilities.tool_calls` together with the controller after a direct call succeeds. Preserve the existing key, organization, tenant, image and budget settings. Roll back the capability with the runtime.
- Test both JSON and SSE with two different client-side results. Match the returned IDs, check the final text and reject incomplete calls. The gateway never executes a function.

## 2026-12-21 · Image input and private chat limits

- The private path forwards ordered JSON messages directly. The text runtime adapter's image flag is independent. Check the live controller binary as well as the source. The old deployment had a 240-second total timeout despite the idle-timeout fix on main.
- Normalize the two completion-limit spellings before validation. Ignoring `max_completion_tokens` previously turned a 16,384-token request into 128 tokens. An optional `capabilities` object on the existing deployment grant carries `image_input`, `max_input_tokens` and `max_output_tokens`. Update or remove it together with the served engine during rollout or rollback. Do not enumerate runtime models with another tenant's key.
- A long prefill can delay even a metadata request to a single-sequence engine. Keep discovery local to the authorized gateway. Verify the public URL with two images in both orders and a stream lasting longer than the old timeout, including usage and the final marker.

## 2026-12-20 · Private enterprise chat deployment

The deployed control binary predates the model-source review refactor. Deploy
against its matching sources. On the management host the control image uses
glibc 2.31. Relink the compiled application object with the image's matching
native dependencies before changing the hostPath. Preserve the last hostPath
and check active admissions first. The controller uses Recreate.

`LUNANEXA_PRIVATE_CHAT_GRANT` is a deployment overlay on one existing
enterprise credential. Its fields are `key_id`, `organization_id`, `tenant_ref`,
`entitlement`, `model` and `origin`. Put the separate service credential in
`LUNANEXA_PRIVATE_CHAT_TOKEN` via a secret reference. Only the authorized
client receives the additional model on GET /user/v1/models. The original
stored allowlist and the original client secret remain unchanged. Removing
the overlay removes the extra chat path. Do not reuse this for hosted,
trial or metered model service.

For long prefills use streaming and flush upstream SSE comments. Apply the
240-second timeout to each stalled read or write. A total request deadline
also cuts off an active stream. Nonstreaming clients still need a complete
response within the upstream wait. The public body budget is independent
of engine token limits. Test through the actual gateway after rollout.

Check the first and second key of the same account, then check revocation.
A successful backend call checks reachability only. Completing the acceptance
test requires a client response from the selected owner through /user/v1.

## 2026-12-20 · Checksum and download overlap

The adapter waited for a full disk read after every file. On the shared HDD,
a 5.22 GB shard held up its writer for about 55 seconds. Each import now
continues writing while completed paths wait for the shared checksum reader.
The provider's `Sha256` is the checksum. Length and Content-Range suffice for
resumption, but same-size corruption must still prevent publication.

Only a successful return from `download_tree` permits the manifest and rename.
Verified file counts restart with a new process. Byte counts include staging,
and the final verification state can legitimately have all bytes present.
Use the blocked-reader test and observe both files growing during an active
checksum on the host. Never run a second queue owner to achieve overlap.

Live cutover kept all 58 staged files on their original inodes without
shrinking any. Over a 46-second sample the reader processed 90.34 MiB/s
of an older Engram file while both writers advanced (12.05 and 11.57 MiB/s).
These were simultaneous rates, not a completed-import timing.

## 2026-12-19 · Parallel ModelScope imports

One worker used to drain an entire import before picking up the next one.
Keep a single queue owner and use two in-process workers. A second pod
would race on the same state file. Resume at the staged file length and
check Content-Range. Hash only complete files against the provider digest.
An interrupted request and a 503 in the loopback test requested offsets
2, 4, 4. File counts track this attempt's verified files, while byte counts
include staged data. A restart need not read every old shard before resuming.

The route rule follows the pod IP asynchronously. On this multi-interface
site keep the [read-only route check](deploy/cluster/README.md#公网下载)
and the management node selector in every rollout. A new pod must wait for
its own receipt even when an older one is still fresh. The live replacement
resumed both imports. Over 56 seconds, weights and Engram grew at 12.05 and
12.17 MiB/s with 25.18 MiB/s on ingress and 0.07 MiB/s on control.

## 2026-12-19 · DeepSeek Engram reuse

Match source revision and digests before reusing external tables. The older
V4 Flash DSpark index contains no Engram tensors. For V4.1 Flash, shards
47/48 have identical names and sizes across 1017 and 1214 but different
LFS SHA-256s. The [1214 launcher](https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks/blob/main/scripts/config.sh)
pins revision `1589ebaad349c28fa53ee02584ff0b48c1728522` (shard digest
prefixes `d2f2b00b`, `56f2a0e3`). Verify full digests in the source manifest.
Verified raw shards may be repacked locally. For prepacked tables match
the source, pack format, layer IDs, TP width and rank. A successful file
existence check alone does not establish any of these.

## 2026-12-19 · Separate model ingress from control and distribution

One management host has three interfaces. Keep control on the default
interface. A rule matching the host's download address misses ModelScope
traffic because the first route lookup still sees a Pod address. The
[host routing procedure](deploy/cluster/README.md#模型流量分离) selects the
existing download table before Flannel masquerades HTTPS. The site timer
is active. Confirmed inbound CDN packets on the download interface, with
19.85 MiB/s of import growth and 0.06 MiB/s of control RX over 62 seconds.
These figures predate the parallel worker rollout. Keep partial data on retry.

Both target machines received 32 MiB test streams from the distribution
interface. This only verifies the network. Production agents still use a
shared loopback control proxy. The new optional `modelDistribution` setting
requires a dedicated internal HTTPS artifact endpoint and scoped policy
before rolling selected agents. Never point node credentials at a public
portal or infer a model transfer from a ping.

## 2026-12-15 · Public site certificate renewal

Portal and application ingress routes use separate namespace-local TLS
Secrets for the same host. Check the key match, hostname and certificate
chain before renewing both copies. Traefik picked up the renewal without an
application rollout. Both ingress listeners served the same certificate.
The portal and documentation routes returned 200 under normal TLS checks.
Keep renewal material and rollback copies outside the repository.

## 2026-12-14 · Enterprise GLM recovery

Check both reserved GPUs for other workloads immediately before startup.
The compute page reports personal machine access separately from the
organization's reserved model. Use the existing service in My models
under the correct enterprise. Its Start action launched both ranks and
the UI advanced to Running automatically. Verify a real client response
as well as the browser test. The controller still omits the release
receipt. See the [recovery checks](docs/UX_REDESIGN_PLAN.md).

## 2026-12-13 · Browser bundles and VS Code

Run `moon run scripts/build-static-ui.mbtx` when editing the desktop startup,
operator origin, public homepage, lead display or authenticated workspace
bridge. Append `-- --check` to compare every packaged file with its compiler
output. The embedded scripts in the native desktop and WebIDE packages are
generated strings. Only the two explicitly checked JSON string placeholders
may be substituted by their host. WebIDE reads its CSRF nonce through the
current script element and clears the handoff fragment before sending.

Run `moon run scripts/check-static-ui.mbtx -- CHROMIUM ABSOLUTE_NEW_DIRECTORY`
for the local browser fixtures. The portal packages share Rabbita helpers
under `ui/web_api`. Test fixtures are imported only from test sections.
The development VS Code extension uses `npm run build`, `npm run check` and
`npm test` in `extensions/vscode`. Refresh `extension.cjs` from MoonBit before
packaging. Keep host exceptions private and release generated documents
when closing their source preview.

## 2026-12-13 · MoonBit deployment utilities

Run `moon run scripts/test-deployment-tools.mbtx` from the repository root.
The offline fixture suite needs neither cluster credentials nor a model.
The cluster templates repeat placeholders. Replace every occurrence and
validate both sides of every fabric pair before selecting individual nodes.
The shared image builder takes control, gateway or web as its first argument.
`--base-archive` disables containerd and accepts an exported local OCI image.
`--library-report` is valid only in this offline mode. Live builders inspect
the host dependency closure with ldd. Web packaging keeps private fonts and
previews unless the operator explicitly requests pruning.

Model registry fixtures always produce plans. Live adoption creates only
candidate records. Onboarding is a separate authority-bearing operation.
Keep existing licence citations and managed revision verification intact.

## 2026-12-13 · ComfyUI workspace

The host, acceptance manifests and ARM64 package now disable custom nodes
without an exception. The workspace seeds a local video load/save graph.
The proxy remains independent. Do not assume this graph generates H3 video.
An existing starter is user data and cannot be overwritten at bootstrap.
Keep the no-replace and symlink tests when changing the graph. Previously
published images require separate rebuild and rollout review.

## 2026-12-12 · Default signed LunaFlux Chat

An empty protocol now selects signed LunaFlux Chat. Generic endpoint variables
alone cannot start the controller. The management-foundation overlay inherits
the same requirement. Local file-backed simulations use a loopback-only
whitebox test entry, excluded from production builds. Signed Chat and signed
Responses are the only production text options. Legacy pool mutation is disabled.
The whitebox driver can exit zero after reporting a startup error. Require the
specific stale-epoch diagnostic in the recovery test. A concurrent heartbeat
can observe a planned deployment during assignment publication. Re-read the
operation while holding the resource lock through its durable transition.
Otherwise the second publisher can calculate a different lease for the same
generation and remove the first publisher's valid signed assignment.
Keep the verifier and policy separate from the candidate publisher. See
[the deployment inputs](docs/LUNAFLUX_NODE_ROUTE.md) before rotating a route.

Registry lookups used to sort runtime names alphabetically even when the
configured image was pinned. Select by that digest and provider first.
Preserve structured conversation roles and the approved launch template.
LunaFlux requires the exact UTF-8 Content-Length and a terminal stop-prefix
tail appended once. Preserve mixed CRLF and LF endings in the three HTTP
fixtures. Those captures use an echo worker and grant no deployment authority.

## 2026-12-13 · Portal rollout and mixed controller versions

The older company test endpoint ignores the selected alias and probes both
models on a two-model key. Check for a service revision before calling it.
Without a revision, use the saved key on the same-origin inference routes
without session cookies. Test only the chosen alias. Require a valid answer,
a matching stream, a stop and the end marker. Clear unversioned evidence
when keys refresh. Never infer a client call or a serving revision from it.

A model can remain discoverable while its runtime is stopped. In this case
the desktop runner waited until the test deadline, while an ordinary request
returned HTTP 503 almost immediately. Check the actual serving process and
the public route alongside the key grants. Record them separately in the
[verification ledger](docs/UX_REDESIGN_PLAN.md). A static release can be
rolled independently of the single-replica control plane.

## 2026-12-13 · Member connection and operator handoff

The [UX plan and verification ledger](docs/UX_REDESIGN_PLAN.md) tracks the
three portal entries, model setup, deployment ownership and remaining live
checks. Route preferences are scoped to the signed-in membership. Never
resolve a same-name service from its display label alone. A fresh organization
or service revision invalidates the previous selection and verification.

Opening a QR picker does not consume a call or erase the current test.
A full connection test can use two requests. Retry only the failed stream
while the key and release still match. A platform probe cannot confirm a
client setup. The optional recent-call time requires matching audit and usage
evidence in a bounded window. No matching record means unknown. Preserve
the receipt filter on return from a service incident.

Enterprise lease decisions live on Agreements under CommerceReads. Leases
shows workspace leases under AccessReads. Direct the review task to
Agreements. When the optional portal snapshot fails, preserve the other
commerce pages and allow a retry without offering stale lease decisions.

In the trial key repair fixture the valid key was issued 10 ms ahead of the
test clock. A fast run could return 401 before repair. Issue it at the trial
start and keep both rejection and success assertions. Do not loosen the real
credential clock check. The release checks use MoonLeaf 0.1.53 as declared
in moon.mod. The adjacent unreleased PDF tests also require the pdflite
workspace from MoonLeaf's own checkout.

## 2026-12-12 · Budget and timeout regression checks

The workspace denial must still identify the active workspace lease. Include
the requested and effective byte or token counts without echoing the payload.
The PostgreSQL suite and the file-backed suite check the same response.

Keep receipt size and timeout tests independent. Sending thousands of
one-byte writes could hit the adapter deadline before reaching its size
limit. Exercise the boundary with 4,096 bytes plus one, and keep the
250 ms deadline on the deliberately slow response. Use the browser
fixture's deadline for a 5 MiB video replay after a disconnect. Neither
test changes a production timeout.

## 2026-12-12 · Same-name models and releases

Two temporary native white-box checks on `3a3fc1b` reproduced the
[documented edge cases](docs/SERVICE_CONTINUITY.md#下一轮产品优先级).
An old restore request accepted a newer assignment with the same alias.
Adding a shared offering with a reserved model's alias changed workbench
eligibility and both admission modes returned `SharedTrialPlacementMismatch`
in the synthetic setup. No inference, production operation or ledger write
was performed. Both cases now have permanent regression coverage in the
[fourth delivery ledger](docs/SERVICE_CONTINUITY.md#第四轮交付台账).

## 2026-12-12 · Service choice, return evidence and paired deployment

An alias can identify several offers and survive several releases. Bind
credentials to the authorized source and destructive restore to the exact
reviewed release. An order or delivery keeps its own authority. A shared
catalog entry alone cannot commandeer a private route. Recheck live access
before invoking. Never materialize secrets to fill a workbench list.

Recovery compares the preceding seven days with the first day of the new
release. Missing release or metering evidence cannot prove a return.
Preserve the signed output-free receipt and keep tests out of that count.
Restore starts the original binding only after the entire retiring group
has stopped. The CX7 planner and Kubernetes renderer now agree on private
and benchmark fabric addresses. API and controller routing remain separate.

Do not treat a successful two-rank fixture as a live fabric or throughput
test. Check an authorized pair under actual load before claiming production
performance. Neither a release push nor a healthy node proves inference.

## 2026-12-12 · Continuity across a change of model

The [six-stage ledger](docs/SERVICE_CONTINUITY.md) links implementation,
regression cases and the outstanding live pilot. A visible alias and a
successful answer alone do not identify the serving release. Capture the
revision during dispatch for each request, including the terminal SSE event.
Never stamp a replay from the current route. An administrator's key cannot
represent the team. A reused machine can serve other models in the same week,
so join successful calls for the current alias to scoped usage by workload ID
before grouping by project and member.

Keep reviewed recipe evidence in the controller manifest when deploying
custom overlays. Image and tool support are independent. A first connection
is a customer acknowledgement on one lease generation. Late hosted charges
stay in the admission month and corrections enter their own posting month.
Test pitfalls included identical fixture digests for two supposedly different
artifacts and a session issued one millisecond in the future. Use distinct
fixture values and the actual issue time. Keep the production clock checks.

## 2026-12-12 · Customer and operator workflow review

The [workflow review](docs/WORKFLOW_REVIEW.md) records the original gaps and
the eight implementation phases. Keep the model selected for the test separate
from the size of the key scope. A successful HTTP status can still carry an
incomplete stream. Audit acceptance can record a failed inference. Do not
count a portal probe, replay or missing usage receipt as a new adoption.

Customer and operator reads now share a short-lived, versioned observation.
Only the owner administrator prepares, verifies or promotes a company model.
Changing the candidate invalidates a pending action. An occupied machine
requires an explicit stop with interruption visible to the administrator.
Readiness of a new serving revision and a successful public client request
are separate checkpoints.

The [follow-up delivery ledger](docs/WORKFLOW_REVIEW.md#第二轮交付台账)
tracks the six phases after 91573fa. Candidate and public checks use one
expected answer and a normal finish. Wrong answers and truncated streams
have regression tests. A failed stream can be retried separately. Never
translate a stream-only receipt into a successful full check.

An empty rollout sends `candidate: null`. The typed portal decoder needs to
normalize that form before opening a first switch. Placement tests must use
the signed template returned by the store. The unsigned registration input
correctly fails the planner. A projected fit after stopping the service must
never enable preparation while the machine is occupied.

A runtime image alone cannot attest image support. Match the verified
artifact and recipe version as well. Hosted settlement estimates compare
like-for-like totals, using the original posted charges before adjustments.
The supplier total stays in the operator form and is cleared on refresh.

Busy builds exposed timing dependencies in the integration fixtures.
The API package now runs at most two independent async cases on the same
event loop. Within-scenario concurrency and production limits are unchanged.
Cancellation waits for the upstream to receive the request. Each fixture
request gets its own deadline and active simulated nodes renew heartbeats.
Check waiver validity at the recorded issuance time. On PostgreSQL, verify
exclusivity before closing the current leader, then wait for the server
to release the advisory lock. The local close can return first.

Opening the keys page no longer starts issuance for the last rental. Keep
the selected order ID, project and model bound through submission. An active
order can still lack a current SSH handoff. A cached Ready delivery can expire
before its next reconciliation.

The scanner previously treated a retained copy of the Kubernetes journal as
a public response. Retained LunaNexa modules under output now receive the same
private adapter check while all files and public fields stay in the scan.
This pass used local fixtures and public assets. Live replacement, paid calls
and a full seven-day customer cohort remain separate release evidence.

## 2026-12-10 · Repair local build cleanup before manual disk recovery

Repeated `ShellError.CommandFailed` failures were caused by the global `/private/tmp` find descending into the unrelated, unreadable `todesk-installer-staging-gWjB6J` directory. The worker now prunes unrelated top-level directories before descent, preserving the same Moon/Luna candidate scope, depth, LunaChip exclusion and deletion guards. The scan uses one find process rather than one per temporary test directory. Command failures now include the executable, arguments, exit status and stderr. Regression coverage includes an unreadable unrelated directory, nested Luna targets and excluded LunaChip targets; maintenance lock/retention/provenance/process tests and standalone deny-warn checking pass.

The first repaired clean removed 2,968,344 KiB of obsolete installed payloads and 10,287,436 KiB of generated caches, then safely deferred additional deletion when a real Cargo compilation started. Its final exit 1 was the below-20-GiB alert, not the former traversal failure. Evidence: `~/Library/Logs/MoonSuite/build-retention/{moonfish-versions-20261210T105449Z-clean,20261210T105458Z-clean}.json`. Current and two complete rollback versions, primary native outputs, models, results, user data and other working changes remain protected. No remote, VM or .191 operation was performed.

Manual follow-up auditing of the December 1 MoonOS task archive is under `output/disk-cleanup-20261210/`: only Rust compiler-marker-backed `release|debug/build` and `incremental` directories are eligible, excluding any referenced/recent task roots and rechecking before removal. Final binaries/images, sources, keys, reports and experiment evidence are retained. Large November 29 mobile SDKs are not disposable compiler output and were left intact. This manual archive audit does not expand scheduled deletion roots.

Completed manual pass removed 6,661,664 KiB of eligible Cargo intermediates. Available space increased from 3,396,256 to 22,304,092 KiB (net 18.03 GiB; 21.27 GiB free). Final normal maintenance exited 0 and correctly deferred further cache deletion when Cargo compilation appeared. Summary: `output/disk-cleanup-20261210/summary.json`; exact per-path records remain in the maintenance and Cargo manifests. No service or compilation was stopped and no protected data, final image, VM or remote system was removed or reconfigured.

Follow-up: `automation-2` was updated through the Codex automation API and its persisted configuration verified ACTIVE, once per 24 hours, with failure-only notifications. It explicitly runs the current fixed absolute-path maintenance entry and worker, never historical copies; retains all existing safety rules and reports concrete command diagnostics or free space below 20 GiB. The one-off Cargo archive worker remains outside the schedule. The absolute-path maintenance self-test passed again after the scheduling check. Codex must be running on this Mac for this existing heartbeat schedule to execute.

## 2026-12-07 · Identity TLS and node overlay recovery

For browser identity-provider errors, verify both internal TLS hops using
the live gateway trust bundle. Ready pods and healthy static pages do not
prove that Keycloak discovery or password exchange works. Renew leaf
certificates under the existing CA when it remains valid, then check the
rolled services and a real browser session. After a multi-homed node changes
addresses, check its Flannel endpoint and the controller's signed heartbeat
as well as the Kubernetes node address. A Ready kubelet can coexist with a
stale overlay endpoint.

## 2026-12-05 · Spark memory pressure and inference health

Treat a renewed node lease, working SSH, and ready model inference as
independent observations. A static EndpointSlice can remain ready when its
backend refuses connections. When unified memory is exhausted, record system
OOM victims separately from the workload that owns the allocation. Use the
process cgroup and runtime metadata to identify that workload. An RSS ranking
alone misses shared and GPU memory. Capture evidence before restarting the
affected workload and verify inference before changing the enterprise route.
On `spark-57f5`, turning off Wi-Fi restored the advertised wired address.
The Qwen 4 Docker container still exhausted unified memory afterward.
Verify network health and host memory separately before restoring runtime
autostart. The incident record has the container policy and the measured
recovery.

## 2026-12-03 · Controller-owned node observations

Use the controller's configured heartbeat timeout and clock for nodes, the
machine picker and signed assignment observations. Keep the original signed
heartbeats available through their existing endpoint. Reuse the cluster poll
and mark cached states unconfirmed after a failed observation. A missing live
node observation does not prove deployment preparation or stoppage.

## 2026-12-03 · Joining a second company

Show the invitation form on the account page even when the organization
selector is hidden for a single membership. Keep the selected company while
the invitation is rejected or unconfirmed. Bound the original POST through
its response body. Only switch on a matching invitation and membership
acknowledgement, with the current session and form request still in scope.

## 2026-12-03 · Workbench key quota recovery

Apply the canonical company Workbench's HTTP 429 `QuotaExceeded` only to
the matching connection, request, company and key. Keep the lease and other
project keys available. Require an explicit choice of replacement key and
reuse the same-company MaaS link when no usable key remains.

## 2026-12-03 · Organization approval acknowledgements

Bound the approval request and wait for the complete organization response.
Only a matching active organization with an operator verification reference
confirms approval. On a missing or mismatched receipt, reuse the current
pending review read and only permit another submission if the company remains
in that list.

## 2026-12-03 · Independent OpenAI requests

OpenAI JSON and streaming arrivals without an explicit idempotency key need
distinct identities even when they have the same body and millisecond. Use
the native system entropy helper and preserve the existing explicit-key
replay scope. Check both independent paid requests and keyed replay through
the same disposable HTTPS supplier and finalized bill.

## 2026-12-03 · SSH issuer evidence renewal

The controller reloads the mounted SSH issuer evidence every 30 seconds when
configured. Keep document reads and signature checks outside request handling.
Use only the current proof for readiness and redemption. Retain older signed
intervals for outstanding dispatch receipts within their original lease expiry,
without covering gaps between intervals. A different issuer or HTTPS origin
requires an explicit controller restart with its deployment-owned evidence.

## 2026-12-03 · Refund adapter correlation

The refund reference identifies a refund attempt, while the original checkout
reference identifies the settled provider transaction. Expose the original
reference only through the authenticated provider outbox after checking the
durable payment event, provider, environment, amount, organization, and order.

## 2026-12-03 · Payment after cancellation

Closing checkout cannot undo a provider payment in flight. Stop dispatching
new checkout work and hide the action link when the order leaves AwaitingPayment.
Retain the original provider evidence. A verified late settlement for an
unpaid cancellation queues the full refund after the exact provider settlement
is durable. It does not directly activate capacity or mark the refund complete.

## 2026-12-03 · Bare-machine checkout admission

Check SSH issuer readiness on new bare-machine quotes and new checkout
dispatches. A retained order does not prove a payment session exists. Read the
exact provider record and receipt under the commercial lock, using one
timestamp when deciding whether to renew its expired action. Keep existing
provider sessions, signed settlement, and cleanup available during outages.

## 2026-12-03 · SSH handoff status

Keep active lease status separate from SSH availability. A pending handoff can
mean missing issuer configuration or evidence, an unsubmitted operator
request, or an unexpired request queued for the exact lease generation. Read
the queue and handoff under the same store lock so dispatch cannot introduce
a misleading intermediate state. Continue to check signed issuer readiness
and current lease authority when issuing or redeeming.
Recheck the exact HTTPS origin against current evidence when projecting the
customer's handoff actions and before returning the issuer URL. A surviving
handoff can belong to an issuer from before a controller restart. Restoring
verified evidence for its original origin permits the same bounded recovery.

## 2026-12-03 · Company, delivery and deployment acknowledgements

Company creation retains the original normalized intent on an unknown reply.
Read the selected account's companies once and match the existing v1 durable
identity, membership and submitted profile. A 401 recovers the current session.
Keep browser deadlines through response-body reads and preserve the HTTP status
when refusal headers have arrived. Ancillary launch-option failure must not
stop progress updates from a current delivery list. A quick deployment HTTP
202 can carry a durable Blocked record. Display the verified operation state,
and recover an unknown response by the same deployment ID before another write.

## 2026-12-03 · Company Workbench handoff

Keep the selected company in the Workbench launch and MaaS recovery links.
The browser gets a fresh same-origin session for each operation. A workspace
grant and lease are tenant scoped, so enforce the selected company membership
and key project separately, including when two companies share a tenant.
Bind canonical replay to that company, member and key. The bootstrap model
metadata covers direct external tenant routes as well as registry aliases.
Only project key names and model metadata, including when recovering access.
Do not reuse the personal trial route for company inference.

## 2026-12-03 · Runtime control deadline

Apply adapter deadlines on the shared start/stop path as well as on adoption
and reconciliation. Process group HTTP requests can stay open when a host
stops responding. Without a controller deadline, they hold the resource lock
and delay changes on other nodes. Preserve the service generation and claim
when a timed-out dispatch may have reached the adapter.

## 2026-12-03 · Browser request deadlines

Session restore and password exchange both set a gateway cookie. Wait for the
bounded restore to settle before an operator submits credentials. Keep HTTP
refusals and transport timeouts distinct. A registration timeout may follow a
successful account create.

Workbench read and send deadlines include the response body. The browser uses
the existing workload deadline plus a short reply window. A send timeout leaves
the outcome unknown, retains the draft and releases the UI. Keep the current
scope fences and avoid replaying the workload automatically.

Match second-review receipts to the exact approval and invalidate ContractReads
even when the operator left the review page. Drop pre-decision prefetches for
the contract snapshot. Preserve the selected packet and same-revision edits on
reentry, and refresh contract records only when a linked page is current.

## 2026-12-02 · Workflow and lifecycle review

See [portal review ledger](docs/PORTAL_SIMPLIFICATION.md#2026-12-02-全面复审).
Clear the workbench's lease and model choices when a connection refresh starts.
A temporary settings failure used to leave the previous lease runnable.
Use the workspace authorization projection for this action. The additional
effective-settings request only populated a display note.

The workbench serves a separate Deployment under `/user/workbench/`. Match the
static portals' readiness overlap and pre-stop sleep when rolling it. An
immediate ingress read can still see the endpoint transition without overlap.

Validate approval before reserving a node, and serialize review decisions on
the shared resource lock. A failed portal review write can leave a durable
reservation. Require the exact persisted approval before node delivery or
credential dispatch. Cancel an unissued reservation only with matching durable
rejection or expiry evidence. Keep cleanup reachable for legacy deliveries.
The review console only accepts the receipt for the selected request and
expected decision. If the reply is lost or the revision is stale, read the
current request and keep repeat decisions unavailable until it is verified.
Use observed assignments and lease ownership for machine eligibility. Put
empty-state labels in the rendered output so they do not become occupancy.
Lease helper simulations resolve the MoonBit native binaries beneath the
module-qualified build directory. Use the current output paths for both the
helper and the fixture authorizer. The four-node simulation and evidence
exporter also resolve binaries beneath `_build/native/debug/build/vectie/lunanexa/cmd`.
The four-node fixture supplies the required trust-root reference and waits
for its one-click deployment to report `Stopped` after rollback before it
reassigns the GPU. Exercise the ownership conflict while the service holds it.
Browser bundles validate the pinned OFL font before compiling. On a clean
checkout, use the MoonBit font installer with FontTools 4.60.2 to reproduce it.
MoonLeaf preserves explicit DOCX line breaks in contract scenes. Regenerate
the checked preview from the authoritative fillable DOCX and retain the byte
comparison when that scene serialization changes.

Use the existing machine clock to expire signed quotes and payment links.
On a lost order receipt, look up the exact signed order in the issuing company
before offering the next action. Reuse the original identity for an explicit
checkout retry only after a checkout-persistence error and a fresh read that
confirms the payment record is missing.

Recover a missing cancellation or termination receipt by reading the exact
order from the current purchaser's company list. Hide the previous payment
link and closeout action while that result is unknown. An explicit retry
after an unchanged read reuses the same order, action and generation intent.

The finalized-billing payment action carries the exact selected period ID.
Historical records are read-only. A late or missing checkout reply must be
matched against the issuing company, period digest and immutable money fields.
An unchanged expired provider link does not confirm renewal. Include current
payment-link deadlines in the existing machine clock and rearm it when provider
records change.

Use the same disposable HTTPS supplier requests to verify project rating and
the period close. The PostgreSQL snapshot should reopen with the exact statement.
A public draft and the real supply-chain connection can be checked independently.

The third-party API catalog POST response can be valid JSON without confirming
the selected offer. Match the original offer and its requested state, including
the visible price and version. If confirmation is missing, bypass prefetch
and read the current inventory once. Disable the publish/pause actions during
both calls. Catalog-only refresh and re-entry should not reload cluster state.
The displayed terms also belong in the state-change request. A version alone
can survive a configuration replacement with a different price. Compare the
offer under the commercial lock before any state write, including on a replay.

The customer key dialog pins the complete published hosted offer displayed at
opening. The optional key-issue expectation protects that price and scope even
when an alias is removed from the hosted catalog. A changed or revoked offer
requires a fresh catalog read. After an ambiguous first POST, check the exact
key before treating a later rejection as proof of failure. The first-call
sample uses the output limit from the pinned offer.

An API-key revocation must start from the matching confirmation. Only a
matching receipt with a persisted timestamp, or a scoped list read showing
that timestamp, proves success. Keep an unresolved key on the main list and
block secret and QR actions until the read-only check succeeds. An older list
response cannot turn a confirmed revoked key back into an active one.

The operator grant form must recheck the current list row against its visible
confirmation. A successful revoke response includes the specific grant and
its audit receipt. When that response cannot confirm revocation, use the
bounded read-only grant search and require the exact matching record. Keep
other pages usable while checking and never re-enable a revoked row from an
older page response.

Account actions send the reviewed public account view. Check it under the
account mutation lock before dependent key revocation. A lost reply requires
one exact account read, without repeating the write. A paged response can
arrive later with an older account revision. The exact read has a dedicated
`/view` segment, since existing named account collections can also be valid
account IDs.
The account and key stores persist independently. If account persistence
fails after successful key revocation, the keys remain revoked and the
account/session changes roll back. Use the exact account read for recovery.
Account mutations can hold the account store while revoking API keys. Personal
trial-key admission can hold the access store while consuming shared trial
quota. Order those two operations before taking either store lock. Preserve
the exact trial and bound key selected during authorization when consuming
quota. If that binding or the account role changed, deny the request before
charging quota or dispatching it.

Filter enterprise lease history by tenant and organization before applying
the member's role. A revoked membership remains historical ownership
evidence for restoring its lease requests. Live portal authority still
requires an active membership. An older controller cannot restore a snapshot
with this previously unsupported history after revocation.
On the customer portal, only denial from the selected company's authority read
starts organization recovery. Clear its projections before the account-level
list request and invalidate late replies. A sole remaining company still
requires an explicit choice in this recovery flow.

Confirm member revocation from the exact person and company row. The membership
can be active when its WebIDE readiness is false. Treat an ambiguous write as
requiring an exact membership read. A company revoke does not remove the account
or another company's permission. Keys and handoffs store the issuing membership
and check it before use or disclosure. A later invitation creates a different
record. Legacy credentials require exact company scope with no revoked member
history. Keep the historical rows for this check. An older controller can drop
the new binding fields on writes. Recovery after bound credentials are issued
requires a controller with the same membership checks.
Key creation uses the open form's membership as a precondition. An explicit
membership conflict closes the form, clears company data and refreshes the same
company. Outdated replies and revealed secrets must not follow a rejoin.

Pending invitations are unique for the exact company, tenant and normalized
recipient. Use those same fields when deriving the invitation ID and matching
its receipt. Two companies can invite the same account independently. A
duplicate must stay beside the email field and must not reset another workflow.

The minimal controller image has no `sha256sum`. After a host-binary rollout,
verify the ready Deployment's hostPath and hash that mounted source on the
management host. Check pod readiness and compare live service observations
separately.

For macOS-to-Linux browser release archives, use `COPYFILE_DISABLE=1` and
`tar --no-xattrs`. Linux otherwise extracts companion files beside the two
digest-named bundles and the OCI packer rejects the extra files. Use the
existing `model-catalog-ui-` tag prefix for the browser registry publisher.
Detached browser builds need the pinned OFL Noto Sans SC asset from
`install-open-contract-fonts.mbtx`. The bundle copier verifies its SHA-256.
Check the management node's DiskPressure condition before a rollout. OCI tar
exports are disposable once the matching layout, blobs and registry digest
are available. Staging accumulated enough duplicate exports to prevent
replacement pods from scheduling. Remove the redundant exports after use and
wait for the node condition to clear before resuming.
If both identity pods stall on a remote pull after disk pressure, check the
saved OCI archive against the deployment's pinned digest. The 2026-12-02
recovery restored that exact image to the management node and switched the
live StatefulSet to `IfNotPresent`. Both replicas then became ready.

The company approval poll must reconcile lost membership through the same
scope reset as manual organization loading. An empty organization list does
not confirm approval. Starting a manual refresh invalidates older approval
poll responses, and continuing the rental requires a fresh active company.
An ambiguous operator company-approval reply invalidates the access read
group. A fresh pending-registration list must arrive before approval is offered
again. A failed refresh leaves the normal page retry available.

During the r21 browser rollout, the enterprise HTML briefly referenced the
new query version while the script response contained the previous bundle.
The r22 portal images resolve the query digest to verified bytes. Future
releases preload both scripts without changing the HTML, verify them on all
replicas, and then publish the new HTML. Rollback targets the preload image so
both versions stay available. Check bytes during rollout as well as status.

Mixing either actual previous coursebook dataset with the current language
pair prevented the reader from starting. The r23 coursebook serves related
files from the digest directory that supplied the page scripts. Preload that
directory, verify it on all replicas, then switch the two entry pages. Keep
legacy root files during migration for open or cached pages. The readiness
probe alone does not prove that the referenced files are present.

The public docs ingress uses the static profile. Keep the question button
hidden and render the diagnosis-unavailable state on direct visits. Reserve
the API namespace with a JSON 404. The old SPA fallback returned the homepage
as 200 text/html for unavailable APIs. The separately configured Node adapter
sets the optional capabilities from its existing configuration on the HTML
response. Avoid probing its dependencies during page startup.

Keep the enterprise inbox and delivery preferences outside the common access
load. A failed inbox read used to appear as empty, and a failed preference
read could prevent entry to other pages. Only read them on the Notifications
page and retry the affected panel. Pending writes block that panel's buttons.
After a lost reply, read the same company's current data before offering the
action again. An email toggle preserves the other channels and severity.

Company-wide notification reads use a member receipt. Keep it in a separate
PostgreSQL snapshot domain or the file store's `.reads` companion so an older
controller can still write its main snapshot safely during rollback. Bind each
receipt to the member and original event, and use the selected server-owned
membership creation time for the legacy shared-read cutoff. Persist the
receipt before exposing the updated inbox generation.

An in-place browser rebuild must allow the digest directory to exist before
refreshing its script and pruning superseded files. Release staging still
requires a fresh directory, and the two-phase live rollout retains both
referenced script versions.

Keep the API-key issue request ID and payload when the browser loses the
reply. Read the exact saved key in its originating company, then recover its
secret using the existing owner-only endpoint. An unresolved retry with the
same settings reuses the original ID. Keep trial metadata bound to the
controller's recorded trial-to-key association.

PaaS launch eligibility uses all observed company model services. The model
selected in MaaS controls its card only. Keep the user's explicit selection
visible during a stop, and restore its launch action after readiness returns.

An already-active workspace lease may outlive a failed onboarding checkpoint.
Repair that checkpoint from the exact scoped lease and the current account
and membership. A prepared record with a requested lease still waits for the
operator. Limit the maintenance pass and resume after the last examined
operation ID so completed records can leave the scan without shifting it.

Resolve alert self-assignment from the authenticated operator. The alert list
projects ownership relative to that operator. Acknowledge, assign, silence
and resolve all verify the returned generation and state before merging the
row. After an uncertain write, read only the current alert rows. Bypass the
page prefetch because it may predate the mutation, and retain outbox evidence.
Keep controls unavailable until the new read completes. A core refresh must
preserve the incident rows and read identity while that result is pending.

Validate model selection, verified cache and adopted Deployment shape before
recording switch intent. Scope keeps the selected replicas' prior intent and
drains only excluded replicas. Rollback follows each saved replica count.
Retain a downscale claim until the new generation is observed stopped, even
when the previous service observation also happened to be Stopped. A partial
external write retains authorized intents. Retry skips already-applied specs.

Separate a failed delivery read from a verified empty list. Keep cached rows
for context, and require a fresh snapshot before starting or acting on a
delivery. An open stop confirmation belongs to the operation and generation
shown when it opened. A stale ComfyUI delivery card remains visible with its
own refresh action. Published shared ComfyUI retains its own access path.

The alert incident and outbox reads can fail independently. Keep the incidents
visible when only the outbox fails. Retry just the outbox using the page read
identity, and let an HTTP 401 follow the usual session recovery.
Fixed model service bindings remain visible on fresh console entry after stop.
Released reservation-scoped and separately listed assignment records keep the
existing filtering.

Customer async requests previously read an ambient organization at each fetch.
Capture it from the initiating model instead, including file pickers and
download grants, and fence results after organization or session changes.
Reset scoped rental state when switching companies. Preserve retries for the
same normalized company, terms and quote intent.

The undertaking allocation endpoint returns `ActivatingAccess` before it can
reserve nodes. Read the exact order's status during that interval. Submit the
captured node selection again only once the same order is `ReadyForNodes`.
After a failed resource read, refresh before allowing allocation from the
cached panel. A customer machine link must still match a fulfilled order in
the selected company when the click is processed.

Entering a rental order prefers a current packet. Keep the selected historical
packet during ordinary refresh, and offer the recorded successor only when it
is visible in the same tenant and company. The successor can belong to a renewal
order. A selection without a preview must still invalidate in-flight preview
requests. Check packet, revision, and form before displaying a completed preview.

Treat a normally expired commerce proof the same before and after controller
restart. Authenticate the document and its original validity window before
passing expiry to the commerce gate. Distinguish missing proof from expired
proof and keep terminal callbacks reachable for work already issued.

Existing model assignments remain observable while draining. New assignments
still go through admission. Compare a heartbeat's observation time with its
own freshness window. Confirm Kubernetes stop only after the current scale
generation is acknowledged and matching nonterminal pods exit. Both adoption
and refresh bound each status probe to five seconds. The console reads service
state after an ambiguous write before offering another mutation.

Choose the MaaS QR entrance from the selected inference key's authority. A
model alias can be shared by a company service and a personal trial. Update the
browser's trial binding from the matching `trial_id` in the issue response.
Replay OpenAI streams using normalized deltas, one terminal usage summary and
the recorded outcome. Commit the receipt before publishing the replay cache.
Keep the stream payload budget bounded across cache entries and return 409
when only a successful receipt remains. An in-process idempotency claim keeps
duplicates from reaching the runtime while a receipt write is pending.

Reserve paid-order API key bindings only after checking the unused key ID under
the access-store lock. The valid order is a distinct authority from a personal
trial. A foreign or already bound trial must leave the paid key untouched.
Exclude paid bindings from trial-key repair at startup. If an old record has
both bindings, use the paid order's quota and enforce its current lifecycle.

The registry TLS certificate expired 2026-11-28 and was renewed with its existing
CA on 2026-12-02. Its current validity ends 2027-03-01 19:41 UTC. Cache-import
maintenance can release verified immutable images to the pinned node `ubuntu`
for `IfNotPresent` deployments. Require the active base, verify every candidate
blob, and check the exact repository digest in containerd before patching.
The importer mounts the reviewed archive, k3s executable and containerd socket,
uses no service-account token, and is removed after import. After a registry TLS
recovery, verify the live Deployment digests in the registry. A cache-imported
image can be running while its manifest or blobs are absent from the registry.
Recheck the cache immediately before applying the portal patch if a controller
build separated staging from rollout. An imported image can be unavailable to
the scheduler later. If it falls back to the expired registry, import the same
verified digest again and let the already-patched Deployment reconcile.

Keep the model-service write request in flight when a core refresh completes
on Deployments or its shared Catalog route. Resource reads and ambiguous
reservation outcomes invalidate the cached action, while definite reservation
rejections allow the same attempt to retry. A matching recorded reservation
consumes the node selection and confirmation, keeping the chosen authorization.

Kubernetes can acknowledge the Deployment generation while only the previous
replica is ready. Require current updated, ready and available replica counts
for both managed lifecycle and model-pool configuration. `Partial` confirms
neither readiness nor stop. Company status and handoff copy should reflect that.

For a lost company model mutation reply, reconcile the exact service before
offering another write. The in-flight command owns the MaaS result across route
changes. If it settles on IaaS or PaaS, keep that route's delivery draft and read
in flight. Bind a confirmation to its service and current company authority.

After the r11 portal releases, the management image had 126 layers at 420.9 MB
compressed and the customer image had 114 at 403.0 MB. The seven previous layers
sampled per image each contained only the HTML and JS already replaced by the
newest same-site layer. Account for shadowed assets when reviewing image size.
The layer packager now trims only a verified trailing run of single-site regular
browser assets. Match manifest layers, DiffIDs and history. For transport, apply
compression on the exact two public bundle paths through the existing gateway,
and include Vary on both compressed and identity responses.

Keep model-pool routing, runtime tuning and MTP settings out of service start
intent. Compare the adopted replica template, even at scale zero or while
rolling. Update only managed arguments and retain the existing scale. An
interrupted settings save retries only the remaining mismatches. Explicit
switch still owns deployment. A Kubernetes replica event alone does not
identify its writer. The Qwen service stayed at generation 1 while observed
replicas changed, so the retained service ledger shows no corresponding intent.

Run release scans from a clean source snapshot when ignored
`output/glm-tools-release-20261125/prior-source` contains a preserved source tree.
Keep scan coverage and rollback evidence separate. Preserve nested `moon.mod`
files in controller source archives. Dropping the desktop module boundary lets
the planner treat its separate Lepusa wrapper as a controller package.

The coursebook's optional presentation previously shared its bootstrap error
with the article. Render reading and search from the coursebook first. Validate
the slide deck before caching it and leave the article readable when presentation
loading fails. Release evidence and the healthy presentation check are in the
portal ledger.

The coursebook brand mark receives up to three characters from the localized
project name. Check the text's line box against the fixed mark at mobile and
desktop widths. Update the stylesheet URL when serving an updated stylesheet.

Static portal rollouts previously replaced the old endpoint as soon as the
new replica became ready. The production overlay waits five seconds before
counting the replacement available, then gives the terminating container five
seconds to serve stale routes. Sample public HTML and asset paths during the
rollout as well as checking their final bytes. Kubernetes rollout completion
alone does not prove that public ingress served throughout the transition.

The separate PostgreSQL integration gate stopped after upgrading v1 because
its shell assertion still expected schema v5. Assert the installed version
against `schema_version` in the database contract suite. Copy the migrated
fixture for control, registry, pool, and database contract tests. The shared
leadership advisory lock caused cross-suite interference, and overlapping
startup DDL blocked active fixture transactions. Serialize executables that
use the same database and lock shared fixtures within each async test
executable. Parallel queries within pool tests still exercise concurrent workers.

Controller startup diagnostics distinguish database opening from leadership
acquisition. Consecutive releases saw `connection_refused` on the first open
and recovered after a container restart. Retry recognized transient open
failures with four bounded backoff intervals before exiting. Report a fixed
failure reason. Authentication, TLS, and migration errors still fail on the
first attempt.

An already-billed hosted response may still be draining to the client. Keep its
workload identity until deferred cleanup. Mark its reservation billed while
holding the commercial lock, after the database commit, so the ledger is the
only amount counted by admission and bill finalization. Failed writes keep the
reservation until cleanup transfers it to the durable receipt recovery queue.

Capture the hosted offer's output limit when issuing its key. The first-call
dialog and copy button use the public OpenAI route even if the catalog refreshes
before the issue response. An early finance finalization can strand a successful
hosted receipt. Use server time to gate finalization and reject calls inside a
previously closed interval before charging quota or contacting the provider.

Record adopted model-service progress only after runtime adapter acceptance.
`Partial` also covers degraded or terminating deployments, and a reconcile
timestamp does not record when startup began. Scope progress to service
generation and check provider readiness before clearing a startup receipt.
Keep the signed service ledger schema stable and stop automatic reads at the
observation deadline.

A redeemed trial and an accepted invitation can return a target company ID
before the browser has its membership. Clear the old scope and fence its
responses before querying the organization list. A requested ID that is absent
from the current list must never inherit the previous company's request header.
On lookup failure, retry only the read. A browser login response can also
expire between validation and the UI update. Release the pending form and drop
its password. Fence refusals as well as successful session responses.

Machine-order status alone does not prove payment: cancelling from
AwaitingPayment reaches Cancelled without a settlement. Render payment from
the recorded provider payment and event references. Retain the refresh action
beside the checkout link, and advance the selected order when a refresh
observes its new state. The order refresh must set the order's busy state,
which also fences queued cancellation and termination clicks.

Keep the latest cached cluster topology visible on a failed read, with a
last-known label and an explicit retry. Its relative heartbeat labels were
computed with that snapshot and must not appear current. A non-auth cluster
read failure must still trigger the independent model status read for an
active transition on the current Deployments page.

Hosted text offers use the scoped company MaaS entrance, an operator versioned
publish action, and a project grant. Their TLS destination and credential
reference live in a deployment mount. Do not put a vendor bearer in the
catalog, workspace, managed node, environment plaintext or production logs.
Allow only the approved egress destination before activation. Hosted workload
receipts capture fixed request pricing and project attribution in the durable
internal result. They have no GPU node or accelerator charge. Existing GPU
receipt replay also rates the original response workload ID instead of the
new request's synthetic ID. Keep an in-flight budget reservation through
rating, and wait for in-flight completions before finalizing their bill period.
On a rating failure, retain the durable success as a budget reservation after
the request exits. Rebuild outstanding reservations before accepting traffic
after restart, even if the original offer is disabled. Retain the opaque
billing subject on new receipts so the reconciler can post the original charge
without a client retry. Old receipts without a recorded subject still accept
an authorized replay. Never guess a billing subject from a current offer.

The hosted publication snapshot stores the reviewed public offer. Applying a
published override by alias, offer ID and version alone can activate revised
draft prices after a controller restart. Restoring publication for a configured
draft needs an upstream binding and matching reviewed terms. Keep a saved
pause on same-version changes. Old snapshots carry only identity and state,
so change the version when updating their terms.

## 2026-11-27 · MoonBit 1.0 RC on Mac and all five cluster machines

- Installed the official November 26 release candidate: `moonc v1.0.0-rc1+3c0520448`, `moon` / `moonrun 0.1.20261126 (ccd306a)`. This is 1.0 RC1, not the final 1.0 release. Official announcement: https://www.moonbitlang.com/blog/moonbit-1-0-rc.
- Scope: Mac `kq`, management `.173` / `HwHiAiUser` (amd64), and Spark `.176`–`.179` / `wlc001s`–`wlc004s` (arm64). The Sparks did not previously have usable operator-account SDK executables. Updated management's existing `~/.moon-new` target in place and aligned `~/.moon/{bin,lib,include,share}` with it. Other installations use `~/.moon`. Cluster login profiles now select that SDK consistently.
- User explicitly declined new backups/rollback copies. None were created. All official platform archive hashes and 19 executable hashes per platform were checked. Transfer hashes were checked again on each host. Temporary SDK staging directories and download archives were removed after installation, preserving the small manifests and private verification logs. Existing registry/account state was retained.
- Verified normal login-shell version resolution and fresh **2/2 Native + 2/2 Wasm-GC tests on each of all six machines**, including after staging removal. Checks cover arithmetic, derived JSON decoding and Unicode. The older management distribution still requires the documented `-pthread -ldl` native link flags. The verification package declares them. This is SDK acceptance, not a claim that every application/dependency has been migrated to 1.0.
- Compared every previously running pod in the LunaNexa namespace: UIDs, readiness and restart counts are unchanged, as are all deployment specifications in that namespace and both GLM rank PIDs/start timestamps. No model-service restart, application deployment, model/permission/concurrency change, build VM or `.191` access was performed. Private evidence: `output/moonbit-1-rc-20261127/{completed,finished}.json` and `services-unchanged.txt`.
- RC1 makes unfenced `.mbtx` imports a hard error. Migrated the daily cleanup entry point, its two child workers and the related extra-artifact helper to `----` import frontmatter, and replaced three deprecated `Set.add` calls with `Set.insert`. Retention rules, deletion scope and service/build protections are unchanged. All four scripts pass RC1 deny-warn checking and formatting.`maintain-local-builds.mbtx self-test` passes overlap-lock, retention, filesystem/provenance/pointer/repeat-run, compiler/runtime and isolated-archive protection checks. Other legacy scripts may require the same import migration when next used.

## 2026-11-25 · Latest stable MoonBit SDK and GLM tool-call qualification

- Updated the Mac SDK (`~/.moon`) and the management build SDK (`~/.moon-new`) to official stable `moon 0.1.20261119` / `moonc v0.10.22+124d61d05`. Retained the previous SDKs and independent rollback copies. Mac binary checksums and the Linux SDK archive checksum were verified against the official manifests. Management SDK now points to `/home/HwHiAiUser/glm-tools-20261125/toolchain`. GPU nodes, the build VM and `.191` were not changed.
- Keep upstream `#derive` syntax: the previous Mac compiler did not support it. Latest `moon fmt` migrates suffix derives and a file argument can format its whole containing package. Use an isolated staging tree for release normalization instead of mechanically rewriting unrelated working changes. New `.mbtx` scripts should fence imports in `----` frontmatter.
- Strengthened tool regressions for developer messages, assistant tool-call history with null content, tool-result IDs and text arrays, `parallel_tool_calls: false`, split streamed argument fragments, and explicit empty answers. Focused native API/runtime suites pass **292/292 on both macOS and Linux**.
- Scoped `moon info api runtimes --target native` passes on Linux. Generated interface differences reflect the latest SDK's `#derive`, canonical `Int32` / qualified JSON names, and `FromJson` decoding context. No new application API was introduced by the transport patch. Generated metadata is retained in the isolated release tree instead of replacing unrelated workspace interfaces.
- The full native workspace gates were run with the latest compiler but are not clean: pinned Rabbita 0.14.0 calls the now-unpromoted `to_repr` trait method. Native CLI fixture builds also fail `--deny-warn` on existing numeric-conversion/radix deprecations and unused JSON imports. Diagnostics are retained privately under `output/glm-tools-release-20261125/` and the matching management release directory. Do not describe this as a full native-suite pass.
- Before deployment, the real user API key successfully authenticated but a GLM tool-bearing request returned HTTP 502 `RuntimeUnavailable`, reproducing the adapter failure. The key is never committed or included in reports. The clean release source is commit `a6d7d1c3ec071ab6cd558a0f9b5a6ede5be36800` plus the two focused regression-test files. Existing unrelated local cleanup/recovery work remains outside that source bundle.
- Direct authenticated native GLM acceptance passed before controller publication: non-streamed `multiply(17,23)` tool call, matching tool-result history returning `391`, and streamed function-name/argument fragments all returned HTTP 200 (0.929s / 0.539s / 0.841s). This isolates the live public-API 502 to the platform adapter instead of absent model tool support.
- Published the reviewed native controller through a guarded change of only the `native-glm-control` hostPath from `/home/HwHiAiUser/portal-acceptance-control-r2-20261109/control` to `/home/HwHiAiUser/glm-tools-20261125/control`. New executable SHA-256: `430595755aa92e62422f01664ae070aee5291cc902e71f72a41df0dc7a7512d8`. Previous directory and companion binaries remain intact. Rollout completed. Pod `lunanexa-control-665669664c-5jhkn` is 10/10 Ready. Its first startup hit `DatabaseError.ConnectionUnavailable`. Kubernetes retried once, then readiness and all acceptance calls passed without further restarts.
- Real public `/user/v1/chat/completions` acceptance using the existing scoped user key passed: tool call HTTP 200 / 1.737s, matching tool-result follow-up HTTP 200 / 1.149s, streamed argument fragments and `[DONE]` HTTP 200 / 1.810s, ordinary text HTTP 200 / 1.814s, and a deliberately one-token answer HTTP 200 / 0.711s with `finish_reason: length` and **empty visible content**, not serialized internal metadata. Temporary local credential material was removed after acceptance.
- Final comparison verified all other deployment specs unchanged, both GLM rank units still active with the same PIDs/start timestamps, and every other previously running pod retaining its UID, readiness and restart counts. No inference settings, context, model, concurrency limits, permissions, GPU services, `.191` or build VM were changed. The tools fix resolves tool-bearing API failures. It is not a decoding-speed optimization.

## 2026-11-25 · OpenAI `tools` support in `text_chat` transport & empty `output_text` fix

- Updated `runtimes/text_chat.mbt` so routes using `text_chat_completions: true` (such as `glm-5.3.flash`) forward OpenAI `tools`, `tool_choice`, `parallel_tool_calls`, `role: "tool"` messages, and `assistant.tool_calls` instead of raising `UnsupportedCapability` (which `api/server.mbt` flattened into `502 RuntimeUnavailable`), and decode both non-streaming `message.tool_calls` and streaming `delta.tool_calls` into the existing runtime `function_call` / `tool_call_delta` contract.
- Fixed `openai_chat_message_from_runtime` in `api/access_http.mbt` so an empty `output_text: ""` (e.g. `finish_reason: "length"`) returns `""` instead of stringifying the raw internal `{ "output_text": "", "finish_reason": ... }` object as assistant prose.
- Validation: `moon test --target native -p vectie/lunanexa/runtimes -p vectie/lunanexa/api`: **291/291 passed** (including new `text Chat transport forwards OpenAI tools and tool call responses` test). Live `suanli.kechuangfuwu.com:8443` requires redeploying the updated controller image to pick up this fix.

## 2026-11-09 · Alternative registration contact and acquisition

- The unified gateway accepts exactly one email or mainland China phone. Phone usernames normalize to +86, have no fabricated email, and retain phone_number_verified=false. Minimum password length is six with no character classes. Provider hashing, lockout and five-password history remain enabled.
- The existing signed X-LunaNexa-Identity-Email / Account.email slot carries the real contact identifier for compatibility. It is not proof of verified email or SMS ownership. Phone acceptance remains behind the same provider identity and HMAC assertion. Do not prefill billing email from a phone contact (onboarding regression covered).
- Optional acquisition source/campaign/entry are bounded ASCII marketing metadata stored in admin-managed provider attributes. They never assign roles. The private report/export helper writes mode-0600 records. Do not commit exports, tokens or realm backups.
- Release evidence and backups: /home/HwHiAiUser/coffee-contact-20261109/. Controller c24f8af1e808dc990f0f54268acbb03a244ccaba21ab065743b0f9f7397e0e53. External gateway 20af766bffbd7ce85926d09b7c8ae69e0b16c936e75e1508b005d9512efffb69. Existing glm-control helper hash unchanged. Final user UI digest 1ce0dcd1c119ea5e475f0a187fb9abadf0edc2a64a1b246b007ef3df45c108bf.
- Full native 1972/1972, gateway 46/46, portal JS 73/73, isolation heuristic and native deny-warn checks passed. Canonical generated public interfaces unchanged. Live email and phone registration and provider attributes were checked. Phone uses a deliberately non-routable QA number, no SMS was sent.
- DiskPressure evicted platform, registry and identity dependencies. Kubelet 5% hard threshold +10% minimum reclaim requires ~15% free and a five-minute transition. Reviewed inactive OCI export caches were removed. Models, PVC/account/activity state, executable/venv dependencies and retained rollback archives were preserved. Never lower thresholds or force-clear taints to hide pressure.
- Registry 2.8.3 was restored from the retained original 46faa9a1 OCI archive. Keycloak retained original ff4257d0 index and amd64 child. The original index bytes were verified before cached import. Temporary importer pods dropped capabilities, mounted only k3s/socket and the public image archive, had no service-account token, and were deleted on exit. Only a terminating, never-started, exact-UID identity Pod was force-removed.
- Main PostgreSQL's unreachable mutable external alias was replaced with the already-qualified private 4fae780d metadata-only recovery image. Its original bb3e1a57 index, exact filesystem/config preservation and shared main/identity provenance are recorded in EVENT_TRIAL_REHEARSAL_20261022 and UNDERTAKING_TWO_SIDED_RECONCILIATION_20260922. StatefulSet/PVC/config/credentials retained. Database and control recovered Ready.
- Check .mbtx scripts before upload. Source overlays need COPYFILE_DISABLE=1 and --no-xattrs. The Linux build's moonleaf sibling must contain CSV. Controller native release took about fifteen minutes and 6.6GB peak GCC RSS. Avoid redundant rebuilds. The browser/portal is JS-only, so its tests must use --target js.

Read this before continuing UI work, together with AGENTS.md.

## Current scope

Simplify the whole LunaNexa product: public site, user portal, operator console,
workbench, documentation and the two Qingchuang business applications. Preserve
working capabilities, organization permissions, saved work and model quality.
Use the current UI/UX Pro Max guidance with the established visual identity.
Default screens should show the task and its next action. Put occasional settings
and diagnostic evidence behind disclosure. Explain failures where action is needed.

## Constraints and pitfalls

- HTTPS 443 and 8443 remain in simultaneous use. Keep navigation on the current
  origin and preserve shared-session support. Never force an external port in links.
- Model connection is application plumbing, not an extra user decision. Acquire or
  renew existing scoped credentials when an analysis is submitted. Do not replay a
  submitted job automatically on authentication errors.
- Do not introduce concurrency limits, change model inference settings or restart
  GPU services for UI work. 176 is video, 177 Qwen, 178/179 GLM.
- Existing repository changes predate this task. Do not revert or bundle them blindly.
- Public API key and QR publishing was explicitly authorized by the owner. Preserve
  the deployed values without printing them in logs or committing them to source.
- The browser tool currently lists tabs but cannot attach (`browser.user is
  unavailable`). This is not proof of an expired login. Report visual acceptance
  separately from build, unit and HTTP checks. Do not repeatedly request login.
- HostPath executable directories require explicit chmod 755: the host umask is 027.
- App release directories share venv/native symlinks with older releases. Do not
  delete those dependencies when cleaning builds.

## Baseline

The 2026-11-04 shared-session release is under
`/home/HwHiAiUser/business-login-shared-20261104` on the management host. User
portal, identity gateway and Qingchuang apps were released there. 443/8443 HTTP
checks passed. Authenticated browser acceptance remains outstanding. Native full
checks have pre-existing deprecated-to_json warnings. Document scoped checks.

## Acceptance

- Every route stays reachable. Secondary navigation opens around the selected page.
- Home screens prioritize existing services and useful actions, not setup mechanics.
- Business users upload, review and run. Model credentials renew without a manual
  connection step. Existing reports remain downloadable.
- No periodic DOM replacement while idle, no duplicate submissions, no new assets
  or animations that increase first-load cost.
- Verify builds, relevant behavior tests, live assets and service health. Record
  any verification gaps honestly.

## Released result

Global simplification is published under
`/home/HwHiAiUser/product-simple-20261104` on the management host.

- User navigation: five daily destinations. Orders/contracts and usage/messages
  expand as needed and automatically reveal the active route. Home prioritizes
  authorized apps and existing services. Unconfigured app placeholders are gone.
- Operator navigation: six daily destinations. Service configuration, commerce
  and diagnostics remain accessible in expandable groups.
- Public homepage: direct platform/FDE actions, concise service descriptions.
  existing approved API key, QR and brand assets retained verbatim.
- BP/procurement: automatic scoped model connection on analysis submission.
  explicit next-step names, no idle task-list replacement, resume polling on return.
- Workbench: external clients and usage are secondary details. Blocked access has
  a direct account action. Documentation expands the current chapter only.

Published frontend image digests:

| Surface | SHA-256 |
| --- | --- |
| User | `3c208481e5ffb729667cae4eb747988d128224ad407bb64806a46fe7eb30f9b4` |
| Operator | `0183acabe528e4cb98eaccb413d43544241879bab79c83f559e8e8d82ecb9439` |
| Workbench | `a48f2c805e4781e7fb532ee4bf6538d9de8fe29e23b1131aa8016f49b14dadcd` |
| Docs | `701e21dfb3f760cf1b9d31d9d839f563ff449144bef40bf647a0f837354c610b` |

Homepage ConfigMap: `nexai-public-landing-simple-20261104`. Per-surface
`*-before.json` files and `business-service.before` retain rollback settings.
Do not print the homepage ConfigMap: it intentionally contains the public key.

Validation: 252 MoonBit UI tests, 52 documentation tests, 18 business tests and
3 portal-session tests pass. One opt-in live GLM test was skipped. JS builds,
`moon info` and `moon fmt` pass. Full native `--deny-warn` checking still fails
on 53 existing deprecation errors. The native test harness stops on 45 such
errors in its prerequisite CLI build. Scoped UI changes add no new warning class.

Both public 8443 (from the development machine) and internal 443 (from the
management host, resolving the domain to its ingress IP) serve the released bytes:
9 assets and 7 HTML entry points checked on each. Anonymous business API requests
still return 401. The business service is active and all 6 completed jobs remain.
The canonical workbench path is `/user/workbench/`, not `/workbench/` on this host.
The development machine currently has no direct route to internal 443. Use the
management host for that network check, not a login reset.

Browser attachment remains unavailable in the tool, including its documented
alternative interface. Screenshots, responsive visual review and authenticated
click-through acceptance have NOT been completed. Do not report HTTP byte checks
as browser acceptance. No new inference or GPU load test was run for this UI release.

## Second simplification pass - 2026-11-04

Current user/app release: `/home/HwHiAiUser/product-simple-r2-20261104`.
User image: `sha256:f54d77f4e94e5e8c30ef75b274e62638a7cad66ff199bca3431ede3101732ec1`.
The first-pass console, docs, workbench and homepage remain the current versions.

- Trial home has a primary workbench action. API configuration, QR, examples and
  key actions are grouped under API access. Technical model IDs leave the summary.
- Organization permissions are expandable. Billing checkout opens when a quote or
  payment needs attention. Payment history opens when it has records.
- Procurement results show labeled business fields. Raw JSON remains available in
  a disclosure. HTML in uploaded content stays escaped. Pending submissions have
  an explicit label and connection failures point to retrying the operation.
- Polling pitfall fixed: if a later task fetch fails, progress already fetched for
  another task must still render in `finally`. Idle/hidden pages make no progress
  requests or list replacements. Regression tests cover both behaviors.

Validation: 98 scoped UI tests, 7 frontend behavior tests and 18 business tests
pass (1 opt-in GLM test skipped). JS build, info, fmt and scoped diff check pass.
Native gates retain the same 53/45 existing deprecation failures. Internal 443
and external 8443 each match all 10 release assets and serve the 7 HTML entries.
anonymous business API access remains 401. Browser attachment is still unavailable.
Rollback is the previous release recorded above. Per-release backups are retained.

## Management workflow simplification - 2026-11-04

Current console release: `/home/HwHiAiUser/admin-simple-r2-20261104`.
Image: `sha256:f9b0acb8a9973745c6fed778d7cfd6a45a01e06c36263ff9e60aabfc7877bdc1`.
Console JS SHA-256: `71d72625d31f96d60a647e0b3850872a152e6f947d34556bb11a8f5c9afc33bc`.

- Service names are optional. The existing random identifier helper generates a
  name before submission, and the console retains it for subsequent retries in
  that session. Explicit names are preserved. The existing deployment intent,
  idempotency key, preflight and placement authority are unchanged.
- Model adoption fills model ID, revision and license ID from the selected verified
  import. Invalid/missing identifiers remain empty for correction. Architecture and
  minimum memory still require real information. No hardware requirements or legal
  acceptance are invented. The existing import eligibility check remains mandatory.
- Template model/runtime selectors already fill artifact/image metadata. Valid
  sections now collapse. Invalid forms expand configuration, including cross-field
  failures. Do not collapse sections using individual format checks alone: a valid
  architecture string may still be incompatible with the runtime's architecture list.
- Normal template fields omit repetitive help. Missing/invalid fields retain it.
  Static import/deployment instructions are disclosures. Placement remains visible
  above the deployment action.

Validation: 209 UI/controller-browser tests pass, covering generated-name retry
stability, explicit overrides, adoption metadata, hardware fields left unspecified,
and cross-field error disclosure. Release JS build, info, fmt and scoped diff
checks pass. The full native gates retain 53/45 pre-existing deprecation failures.
443 and 8443 each match all 10 current release assets and serve all 7 entry pages.
anonymous business API access remains 401. Console rollout is ready. This pass adds
no background requests: metadata comes from loaded state and deployment uses the
existing single request. No live GPU deployment was initiated for verification.
Browser attachment still fails. Authenticated clicking and visual acceptance remain
unverified. Retain `console-before.json` in this and the preceding admin release
for rollback, instead of deleting either baseline.

## Registered-user onboarding simplification - released 2026-11-04

Request: select known people/organizations/machines, carry existing information,
combine preparation and enablement when eligible, retain necessary approvals.

Backend adds an operator-only options read and a registered-account form of the
existing package POST. It reads identity and tenant from authoritative stores,
uses the existing durable saga, and enables only when its existing gates pass.
No production account has been granted access as part of testing. UI keeps the
manual verified-identity path under disclosure. Registered people need only name/
email selection, approved organization and duration. Node approval uses a picker.
Selector context survives core refresh. Switching identities clears stale manual
identity verification. Permissions, scope and remaining milestones stay visible.

211 UI/browser-controller tests and 4 native onboarding tests pass. 52 docs tests
pass. Tests cover unknown/suspended accounts, operator authority, unapproved orgs,
forged client metadata, idempotency, expiry and reopening the durable journal.
The build machine had outdated test fixtures missing fields already added to its
runtime types. Only the six corresponding test files were synchronized. Their
old copies are backed up, and they are excluded from production executable code.
Source comparison of the previous onboarding implementation showed only this
task's changes.

Current releases:
- Backend script: `scripts/release-access-onboarding.mbtx`, remote root
  `/home/HwHiAiUser/access-onboarding-20261104`. The controller mounts its `control`
  directory. Binary SHA-256:
  `bb378f0d3f799e069ef88b5affe60e96f8d18c035db5e78ee05ed76cd6a753d9`.
  Previous native binaries remain in `/home/HwHiAiUser/glm-tensorfold-20261104/platform`.
- Final UI root: `/home/HwHiAiUser/access-onboarding-ui-r4-20261104`.
  Image: `sha256:13a0c6141b1feffb13d6711d00ba7c9863033765b5b2d357d15b389017160912`.
  JS: `ed1caa0e4980140b10d86b0aff52bb73f17c60f0773a7df55ad7b7171783d68c`.
  Earlier staging roots are not the current release. The final refresh logic
  preserves an undecided organization for a selected person. A global commercial
  default must not silently fill an ambiguous organization choice.
- Docs root: `/home/HwHiAiUser/access-onboarding-ui-20261104`.
  Image: `sha256:c855ac6e29131adf9a1d76f1d84fbb3007b7aca98a0c14735bae7f6f9c4b8146`.
  The product contract and source digest were updated together.
- Controller, console and docs rollouts completed. Internal 443 and external 8443
  each match all 10 current assets and serve all 7 entry pages. The new operator
  options endpoint rejects anonymous requests with 401 on both ports. These are
  HTTP checks, not authenticated UI acceptance.

Performance: one additional options read only in the existing Users/Leases read
group. Selecting a person makes no request. The ordinary approval is one POST,
with preparation and gated enablement on the server. Selected-person records
filter in memory, and unrelated trial/event management is disclosed on demand.
No trial/model concurrency configuration was changed. The native release build
took several minutes of CPU compilation, not model execution or GPU work.

Implementation pitfalls: decode a request as its concrete struct, not as
`Request?` via FromJson (the latter interprets the JSON as an Option and rejects
ordinary objects). The native HTTP regression test covers the real body shape.
Changing a selected person or a manual provider identity clears stale manual
identity-verification state. Keep core-refresh tests for selected person, loaded
organization choices and intentionally empty organization selections.

Keep `controller-before.json` and per-site `*-before.json` for rollback. Controller
deployment snapshots may contain credentials. Do not print or commit them. The
tests used isolated temporary stores and did not grant access to production users.

Native full gates remain blocked by the same 53/45 deprecation failures.
isolation heuristic still flags the existing shared-trial fixture. Browser
attachment remains unavailable. Do not confuse it with an expired login.

## User onboarding journey - 2026-11-04, released and accepted with ceshi

User requested registration/application/approval/application launch with known
information carried forward, no repeated login or copying identifiers. They
subsequently chose the existing `ceshi` account instead of a new registration.
Do not ask them to create another account. Their user and operator logins have
both been observed successfully in new browser tabs.

User portal changes: account metadata loads before organization setup and is
reused by the full account read, so contact name/email populate even without an
organization. Only blank drafts are filled. Legal identity is not guessed.
Display name follows the legal name until explicitly customized, with its
override disclosed. The approved default project carries into the order form,
and the machine request uses a model selector plus an advanced multi-model
override. A valid editable Unix username derives from the existing account.

Pending company/machine approval checks use the existing read endpoints every
10 seconds while the relevant page is visible, with context fencing and no
timeout that forces another sign-in. New membership, including upgrade from an
expired trial, is picked up from the authoritative organization list. A single
new customer organization is selected. Ambiguous choices remain explicit. Old
organization/session responses cannot replace current onboarding/order data.
The shared-service flow has no purchase/quote/payment stepper, gives an expired
trial a company-access action, defaults that action to joining a company, and
offers direct application entry when approved applications are ready. Necessary
legal, billing and permission checks remain. Initial authenticated loading no
longer flashes an empty catalog/new-service order screen. Infrastructure 5xx
failures retain the session and give a recovery message instead of raw errors.

Actual browser findings: `cua.getTab()` for old user-owned tabs still fails with
`browser.user is unavailable`, but `cua.createBrowserTab('2', URL, ...)` works.
The persistent bindings are `journeyFreshTab` (tab 9, user) and `journeyAdminTab`
(tab 10, operator), with `journeyBrowser` for browser 2. Tab 9 is the final
deliverable. The temporary operator tab 10 was closed after acceptance. The
user signed in as guojiaan first, then switched the user
tab to ceshi on request. guojiaan opened procurement and BP directly from the
portal, without another password. Procurement refresh retained its draft and
three completed tasks. No new business inference job was submitted.

ceshi's original trial expired 2026-10-31 23:47:15 Beijing time. Do not extend it
as a test shortcut. Its contact fields were visibly prefilled. The operator
form was prepared with ceshi, Energy Valley Qingchuang organization, and the
existing one-hour test Developer template (text generation, 2 concurrent,
100/hour). The user explicitly approved that one-hour access, and it was
submitted through the UI. Exactly one new grant appeared (844 → 845), and the
new company access package shows Ready. Do not repeat the approval or extend it.
No exclusive machine, SSH, operator role or model configuration is part of it.

The actual operator UI exposed another root cause: access-package readiness
called `serving_client_model_aliases` without the membership tenant/org. Ready
external GLM was therefore reported as ModelRequired. Both projection and
enablement now pass the authoritative membership context and require a serving
approved model in that context. Four native onboarding tests passed, including
a real loopback model-list server proving wrong tenant/offline model are
blocked and the right ready tenant can enable. Existing contract, suspension,
idempotency, expiry and durable reopen checks remain. The controller release
finished successfully (about ten minutes of GCC compilation) and was published.
Actual operator UI now shows guojiaan as Ready / application access ready,
where it previously showed ModelRequired. This check made no grant changes.

Current final portal release:
- Root `/home/HwHiAiUser/user-journey-r9-20261104`.
- Image `sha256:e7a032b8c061283a8d4b4390fe935ac4ac803565a9dc9284c7c795d6c8ecb64d`.
- JS `94cdc0193227a10ea286ab53c402c3fb737f50b2ec23b60ce5057b75938a2fae`.
- `scripts/release-user-journey.mbtx` stages from the existing local
  `tmp/user-journey-20261104/browser-dist/enterprise` folder. Prior r3/r5/r6/r8
  portals were briefly live. R4/r7 were prepared but not published. R9 is live.
- 443 internal and 8443 external each match the compiled bundle. The manager
  does not listen on its private address at 8443. Verify internal 443 there and
  external 8443 from the development machine. A private-IP 8443 refusal is a
  verifier-address error, not a login or ingress regression.
- Backend target `/home/HwHiAiUser/access-onboarding-r2-20261104`, using
  `scripts/release-access-onboarding.mbtx`. Only the onboarding handler and its
  regression test were copied into the existing remote build checkout. Its
  `control` directory is now mounted by the controller deployment. Binary SHA:
  `ae2916350301201328c3012a71a70187ac349d83ce489727db2c73e9aed12615`.
  All helper executables were preserved. The rollout completed. Rollback remains
  in the preceding `/home/HwHiAiUser/access-onboarding-20261104/control` directory.
  Deployment rollback snapshots
  are mode 600 and may contain credentials. Never print or commit them.

Release incident: staging crossed the management machine's disk threshold and
Kubernetes evicted controller, registry and several frontends. The first live
procurement launch returned 503. It recovered after disk cleanup. The space
check happened too late. Do not compensate by changing eviction thresholds,
removing taints or changing node permissions. Kubelet uses 5% eviction hard
thresholds, 10% minimum reclaim and a 5-minute pressure transition period.
Just clearing the hard threshold was insufficient while reclaim was active.

Cleanup removed 102 redundant OCI/base/layer tar exports (33,021,184,000 bytes)
only where corresponding extracted OCI manifests/blobs remained, plus unused
old Comfy image assembly layers and rebuildable native/debug/build caches with
no deployment/process reference. Root-owned caches were skipped (one attempted
cleanup returned permission errors). No sudo/permission expansion was used.
The cleanup scripts are `scripts/clean-redundant-image-exports.mbtx` and
`scripts/recover-user-journey-disk.mbtx`. Inventory is retained remotely in
`user-journey-20261104/cleaned-exports.txt`. Model weights, PVC data, user files,
mounted native binaries and registry image contents were retained. Node
DiskPressure is now false. Controller, registry, identity, postgres and portal
deployments recovered. Free space was about 59 GiB during the controller build.

The real ceshi journey discovered a second-stage refresh race: membership was
visible before the workspace lease became active. The page automatically
selected Energy Valley without a password or ID, but still showed its previous
application snapshot. A manual status refresh confirmed that authority was
already Ready. R9 adds a lightweight application-catalog check after membership
approval, continuing until applications are actually ready, then reloading the
full projection once. Its regression covers the empty/pending then ready
sequence and stops checking after readiness. No additional grant or extension
was used to test this repair. ceshi then entered its own empty BP workspace
through the normal application card without another sign-in. After the R9
release, returning to the portal retained ceshi and the selected company, and
the procurement card opened ceshi's own empty procurement workspace directly.
The user application tab is marked as the final deliverable. The original
guojiaan documents/tasks were absent from ceshi's workspace as expected.

Validation: 171 UI/browser-controller tests and four native onboarding tests
pass. Native API check (without deny-warn), `moon info`, `moon fmt`, and scoped
diff checks pass. Full native deny-warn and native-runner gates still fail on
the pre-existing 53/45 deprecations. Isolation still flags the pre-existing
shared-trial fixture. These are not successful full-workspace gates. The real
account acceptance used the existing ceshi registration at the user's request.
do not claim that a new account was registered in this run. The activation race
was found live, then fixed and regression-tested, instead of manufacturing a
second grant or changing the approved one-hour lifetime for another replay.

## Models grouped by family - 2026-11-07

Models now browse family → generation → variant. Known families are Qwen,
DeepSeek, Kimi, GLM, StepFun and MiniMax. Empty families are omitted and unknown
identities remain in Other. Generations derive from model identity, never the
artifact revision (`modelscope-master` is not a model generation), and sort by
numeric components newest first. Family/generation counts both count unique
model IDs. Qualification artifacts remain available inside each variant.

Import is a separate disclosure, automatically open for an empty registry,
search results, pending imports or a registration draft. Normal-state runbook
copy and duplicate identifiers are removed. Metadata/API names live in Details.
each row promotes its next action and keeps the other existing commands in More.
No command, approval authority, licence acceptance or backend verification was
removed. No model/GPU setting, grant, concurrency limit or runtime was changed.

Live acceptance found legacy `Accepted` versus `accepted` casing: normalize only
for UI action choice so approved models do not request licence acceptance again.
The controller remains authoritative. Regression tests cover this, numeric
version order, family detection and preservation of variants/qualifications.

Final console release: `/home/HwHiAiUser/models-simple-r2-20261107`, image
`sha256:f16e5ead7b441a3318ef7eba05bdd793c7fddd747ac3d3525f2a76080bb64a26`.
Release helpers are private task files under `/tmp/models-simple-20261107`.
remote `console-before.json` retains rollback and must not be printed/committed.
The earlier `models-simple-20261107` release is superseded. Browser reload can
briefly show the login form while its existing gateway session restores. Wait
for restored navigation before treating it as an expired login.

215 UI/controller-browser tests pass. JS release build, info, fmt and scoped
check/diff checks pass (scoped check excludes existing deprecated diagnostics).
The complete native gates still fail on the existing deprecated JSON calls.
the full native test runner stops in its CLI prerequisite build. Do not call
these full-workspace passes. The first deployed bundle matched external 8443
bytes exactly. Final bundle/health checks are recorded with task evidence.
Authenticated live browsing verified family → Qwen 3.8 → six variants, corrected
3.8/3.6/3 ordering, and More exposing the original commands. No live approval,
licence acceptance, alias promotion or rollback was submitted.

Performance: all grouping uses the already-loaded registry and native details.
no additional polling, requests, dependencies, assets or GPU inference load.
Management disk space was checked before staging (about 45 GiB free). Preserve
other dirty workspace changes and existing image/rollback references.
Final JS SHA-256: `f8c5a569f106cccc7e25e4a8033a1f11a093dc161f7c025513e788e28f6ffc8a`.
external 8443 matches the local release bytes. At 390px the document width is
390px. The existing table container owns horizontal scrolling. Viewport reset
and the live Models page retained. Screenshot: private task evidence at
`/tmp/models-simple-20261107/evidence/models-family.jpg` (not committed).

## Deployment page and authority clarification - 2026-11-07

User requested the same family/generation grouping as Models, with default
running status/common operations and tuning/benchmarks in Advanced. They also
asked whether customer and operator deployment could collide on one machine.

The operator page now distinguishes the fixed shared model pool from ordinary
managed assignments. Pool summary shows current generation, participating nodes
and observed readiness (an enabled route is not proof that the runtime is ready).
Node/model changes are under a separate disclosure. Speculative/cache tuning and
benchmarks remain in Advanced. Available model options are grouped by family /
generation without inventing unsupported aliases. Managed assignments group by
registry artifact identity, not arbitrary deployment display names. Their rows
show observed state, actual node and platform/company ownership. Desired state,
assignment receipt and placement evidence are secondary details. Unknown artifact
mappings remain explicitly unidentified. The UI read payload now carries digest,
node ID and reservation tenant from existing assignment data. No new API/read.

Authority findings (do not overstate these as one unified control plane):
- Ordinary management preflight excludes scheduler-reserved/exclusive nodes.
  Assignment publication repeats reservation owner/service checks under the
  resource mutex (`api/deployment_http.mbt`).
- Customer delivery plans within its reservation. Service claims account for
  per-node memory/GPU/concurrency budgets (`scheduler/node_reservations.mbt`).
  ReservationHost refuses unrelated running/terminating workloads and checks
  ownership before/after applying the reservation taint.
- The fixed model pool changes saved Kubernetes deployments directly. Preparation
  checks reservations, but do NOT claim that every pool mutation repeats the
  ordinary assignment ownership checks. The UI distinction is not a backend fix.
- The user's existing GLM service is an explicitly configured external text
  backend (`api/external_text.mbt` + `cmd/control/main.mbt` callback), not an
  ordinary managed assignment. Its start/stop does not mean choosing an arbitrary
  free node. An empty managed assignment table does not prove GLM is absent.
  These fixed-service paths are not fully unified in the managed deployment
  ledger. A future resource-authority integration must preserve live services.

No backend authority, inference configuration, concurrency, grant, route or GPU
runtime was changed/restarted for this UI work. Do not add cosmetic disabled
buttons or claim perfect cross-path conflict isolation without resolving that
actual integration. No production deployment/stop was submitted as a test.

217 UI/controller-browser tests and 18 native scheduler/reservation-host tests
pass. JS build, info, fmt and scoped checks pass with existing deprecated
warnings excluded from the scoped check. Full native deny-warn still fails on
53 existing deprecations. The full runner stops in prerequisite CLI compilation.
No new background requests or assets. JS grew about 16 KiB uncompressed (~0.21%).
Management disk free space was checked before staging (~43 GiB).

Release root: `/home/HwHiAiUser/deployments-simple-20261107`.
Console image: `sha256:17ae31af8dc145c762e48e9f2ee711fe34201d79f3bb0815b295be1d32889f39`.
The private release helper is `/tmp/deployments-simple-20261107/release.mbtx`.
remote `console-before.json` retains rollback. Never print/commit deployment
snapshots. Prior Models release and its runtime/identity services were retained.
Final console JS SHA-256:
`d086b4a3e85bb42f5bec7b06db498c273a67bbbba74e9b1c9bc3eeb8347a7c16`.
external 8443 matches local release bytes. Authenticated browser acceptance
verified the shared-pool summary, model-generation option grouping, expandable
node/model controls and all three tuning/benchmark sections under Advanced.
They were restored closed without submitting an action. At 390px viewport the
page width remains 390px. Viewport reset after inspection. Managed assignment
family/ownership grouping was regression-tested. The live managed list is empty,
so no production row was invented for a screenshot. The currently observed pool
reports route enabled but runtime not ready. This is displayed truthfully and
was not treated as a request to restart/change its model. Screenshot is private
at `/tmp/deployments-simple-20261107/evidence/deployments.jpg`.
# Unified model-service authority - 2026-11-07

The current task supersedes the authority gaps described in the earlier
“Deployment page and authority clarification” entry below. Both portals now
submit lifecycle intent through the durable model-service ledger and the same
reservation, node-lease, company ownership and overlap admission checks. Ordinary
signed assignment publication, customer delivery, fixed pool mutations and
adopted process groups register/check this authority before runtime writes.
Direct assignment PUT delegates to the same publisher. Client-supplied reservation
ownership is not trusted. The legacy external-service API delegates to the common
dispatcher, preserving published URLs instead of retaining a second authority.

Runtime differences are data/configuration: node assignment, Kubernetes binding
or management-host process group. No controller selects GLM or Qwen by name.
Approved artifact/architecture runtime profiles retain existing parser/MTP and
process order settings. The active user-level GLM TensorFold control daemon was
replaced by `lunanexa-runtime-control.service`. Its host config retains exact
targets, image identity, start/stop order and memory settings. The new controller
uses the generic private endpoint and a host/deployment secret reference. No
MoonSuite application or product credential was placed on a managed node.

Production adoption is metadata-only: six bindings registered, five Kubernetes
GPU deployment UIDs and complete specs unchanged. Qwen and MiniMax remain
running. GLM was already stopped before migration and remains stopped. No GPU
runtime start/stop, model switch or real GLM inference was issued during this
task. Ten service deployments, four assignments, the existing reservation and
all membership rows were retained. Fixed company nodes remain allocated despite
the stopped service and the historical released reservation. No expired grant
was reactivated. API aliases, client secrets, files and billing history were not
rotated or deleted.

Operator Deployments now groups all services by family/version, showing status,
resources and common actions. Idle platform pool bindings and tuning remain in
Advanced. The customer projection is company scoped, hides physical node/binding
details and excludes personal delivery replicas. Multiple shared models get a
selector while a single model needs no extra step. Both official portal bundles
are published. Authenticated live `/mana/` confirms Qwen, GLM and MiniMax with
aligned columns and Advanced closed. Screenshot is private task evidence at
`/tmp/unified-services-20261107/evidence/mana-deployments.png`. The inspectable
`/user/` session belongs to an unrelated acceptance account. A company-member
browser check was requested and remains pending. Do not claim it was performed
or reset/impersonate a member to manufacture evidence.

Acceptance: API native 228/228, UI/browser 389/389, contract/controller/scheduler
35/35, Linux store/model-pool/runtime-control 23/23 pass. Additional portal privacy
fixtures (2) and final alignment/grouping fixtures (7) pass. Isolation and response
leak checks pass. `moon info` and `moon fmt` ran. Full native deny-warn still fails
on 53 existing deprecated JSON warnings. The full native runner stops in CLI
prerequisite compilation on 45 existing warnings. No full-native-pass claim.
No inference hop or per-token persistence was added. Runtime observations run
outside the global resource mutex with bounded timeouts and stale-generation
rejection. Kubernetes capacity is retained until matching pods terminate.

Production release roots (private snapshots/credentials must not be committed):
`/home/HwHiAiUser/unified-services-20261107` (controller/adoption),
`/home/HwHiAiUser/unified-services-ui-final-20261107` (customer portal), and
`/home/HwHiAiUser/unified-services-align-20261107` (final operator alignment).
Active control binary SHA-256:
`40dc698cedf92740dd6cc0035f3322e06673b9612ccf84331802464bc9eb254c`.
Public operator JS SHA-256:
`ce694abda401fb5c414f6e8b1d79730fd7d263e496eebb5202c8ac285dbf2a3f`.
customer JS: `d995428e153441d6f7e979f9cdce109e50f4f7af4b17abd86cd0bc7b56f2ff21`.
Final immutable operator image:
`sha256:50b8cd1fd97d14615fdd40e98f17ba1312f118c3588171fbc66f2effba612896`.
customer image:
`sha256:b11acf6463a17accc3b8c5f6b1289fcb4bbbfaf450c53b5e77337628602386ef`.
External 8443 bytes match. The unrelated older system-level GLM adapter is outside
the active platform path and was left untouched after its sudo credential was
rejected. The active old user-level adapter is disabled. Do not claim all legacy
daemons were deleted. Disk free space after final publication is about 32 GiB.
avoid accumulating further OCI base exports.

Pitfalls: fixed company allocations survive a stopped runtime, but stopped
reservation-scoped delivery replicas must release ended ownership. Desired
replicas=0 is not proof that GPU pods have terminated. Never observe a runtime
under the global admission mutex or apply old observations to a new generation.
Preserve the old signed v2 catalog serialization. The service ledger has its own
versioned snapshot. Restart reconciliation observes/adopts without replaying
start/stop. Family grouping is presentation only, never a resource authority.

## Strict native gate and real GLM startup - 2026-11-07

The prior 53/45 warning failures are superseded. Replacing deprecated primitive,
array/map and optional conversions with `Json(value)` exposed downstream warnings
that had not been checked while prerequisites failed. All diagnosed conversions
were migrated without changing signed/persisted JSON representations. Iterator
`length` and array-view `to_array` aliases were replaced, map-pattern rest marks
and empty JSON array types made explicit, and strict unnecessary annotations
removed. Benchmark's reserved `namespace` field is now `run_namespace` in source
with both JSON directions retaining the exact `namespace` wire key. A round-trip
fixture protects existing saved reports. No warning was disabled in the gates.

Final acceptance: `moon info`, `moon fmt`, native `moon check --deny-warn`, and
`moon run scripts/test-native.mbtx` pass. The complete native workspace suite
reports 1,956 passed, zero failed. A stale UI assertion still expected the old
“Open one-click deployment / No managed deployments” copy. It now checks the
actual Deploy model action and No model services empty state. Browser release
build passes with deny-warn. Isolation/public-response heuristics pass.

The workspace MoonLeaf dependency also needed four unnecessary enum qualifiers
removed from `pdf_text/recover_metadata.mbt`. That file was already untracked,
alongside unrelated pending dependency work. Do not stage/push that work blindly.
Only the four-line companion patch is preserved under
`docs/development/moonleaf-native-annotations.patch`, and reverse-apply checking
confirms it matches the fixed local dependency. Full-workspace evidence uses that
local MoonLeaf tree, not a claim about its older published package version.

The authenticated live `/mana/` GLM Start button was exercised once. It really
started the existing .179 worker and .178 head at 23:32:38 CST. The head exited at
23:33:19: a 1M stream needs 12.76 GiB KV pages but its CUDA budget left 12.44 GiB.
The owned-pair supervisor retired the worker. No healthy model endpoint or valid
live inference resulted. About 41 seconds is failure time, not startup latency.
Qwen/MiniMax and existing files, keys, precision, context, concurrency and reserve
were unchanged. `docs/GLM_STARTUP.md` records the result. A host audio-service
restart was requested separately for confirmation because WirePlumber holds
about 580/960 MiB on the two machines. It has not been performed. Do not lower
context/precision or assume approval from elapsed time.

Root UI fix: operator and customer readiness share the same endpoint observation.
The operator API adds a non-persisted `ready` field. Active process state alone
does not produce Ready in the console. Startup-only refresh reuses the cluster
tick, has one outstanding read, and ends when the service is ready/stopped.
The endpoint check is bounded and outside resource admission. No inference hop,
per-token work or permanent idle polling was added. Native regression fixtures
cover missing/false readiness, stopped state, scope, and refresh overlap/end.

Release staging root: `/home/HwHiAiUser/native-glm-20261107`. The console image
was assembled with immutable base blobs hardlinked and only a new asset layer.
no redundant multi-gigabyte export was retained. Production logs and deployment
snapshots remain private. No new credential or grant was issued.

Final publication succeeded for controller and management UI. Control binary
SHA-256: `05c8533479c3cd85f5f59b4ce73b8e5f3080735e216de9b15b4da264d867d171`.
Console image: `sha256:70c5b672a42496c366923ae4f6bf6e851135ebe0a3827f2e0fc9db4e0a4e5348`.
public JS: `93c93987331dfc25632440f76bfdb065308a429c94b3581dbf5a0e8cbf0abb6d`
matches the tested local build over external 8443. Authenticated live `/mana/`
shows Qwen/MiniMax ready and GLM stopped. The API now supplies endpoint readiness.
live verification asserts GLM stopped/ready=false, six retained bindings and
unchanged Kubernetes GPU specs/UIDs, deployment/assignment/reservation counts and
membership rows. The controller restart issued no additional GPU start action.
Final private screenshot: `/tmp/native-glm-20261107/evidence/mana-final.png`.
Implementation commit `3035ed4` is pushed to both GitHub and Vectie main. The
audio-service confirmation remains unanswered. Do not call GLM inference ready
or report a successful startup duration from this run.

## User-authorized GLM 512K - 2026-11-08

The user chose 512K instead of restarting host audio services. This supersedes
the previous no-context-reduction constraint and pending audio confirmation.
Do not restart/remove WirePlumber or other desktop services on that basis.
Both Ubuntu 24.04 hosts have GNOME 46, PipeWire and WirePlumber installed.
WirePlumber's vendor unit is wanted by PipeWire/PipeWire Pulse. It is host desktop
infrastructure, not a GLM/LunaNexa dependency. Its original installer was not
inferred from these package observations.

Only `--context 1048576` was changed to `--context 524288` in the two existing
TensorFold user units, while both were stopped and GPUs idle. An exact reverse
replacement matches both original unit files. All other settings, precision,
reasoning, output allowance, reserve, credentials and model paths are unchanged.
Private backups and bounded acceptance evidence are under
`/home/HwHiAiUser/glm-512k-20261108` on the manager. Native automation is private
`.mbtx`. Do not commit host unit snapshots, credentials, logs or production state.

The live authenticated `/mana/` Start button was used. The service became healthy
and model discovery succeeded **41,788 ms after the head's systemd Started event**
(1.5-second readiness sampling). JSON arithmetic returned a correct result in
324 ms. SSE returned READY and a normal DONE marker in 234 ms. The page became
Ready without manual refresh. This is service-start plus small-request acceptance,
not a reboot/cold-filesystem or full-512K-prompt quality benchmark.

Both model aliases and the tokenizer declare 524,288 tokens. The runtime reports
eight execution lanes and 528,384 shared KV tokens (1,032 existing 512-token
pages). Eight lanes do not mean eight simultaneous full-context histories. The
live allocation ConfigMap now reflects these observed values. Its stale 1M KV
byte estimate was removed, with the old metadata retained privately. No controller
restart, new image, model-specific backend path, key, grant or audio-service
mutation was needed. GLM is left running. Qwen/MiniMax remain running.

No native source changed, so the previous strict native check and 1,956-test gate
were not repeated for this configuration/documentation change. Actual runtime,
JSON/SSE, effective unit arguments and the official portal are the acceptance.

## Concurrent browser identity reads - 2026-11-08

Account authorization still checks the current session, expiry, revocation,
account state and required role on every call. Session activity is approximate
telemetry: touch it in memory and checkpoint globally once per 30 seconds, not
once per request or once per user. Security mutations retain immediate durable
persistence. Preserve `activity_checkpoint_ms` in both store constructors and
its failure rollback. The field is intentionally absent from saved snapshots.

Browser session storage now uses the existing four-worker asynchronous PgPool.
Every lookup remains a live database read. A refresh cannot move last-used time
backwards when requests finish out of order. Deleted sessions cannot reappear.
The dedicated *_test database regression locks one session row while another
session remains readable. Do not point the database test at production, and use
the verified service IP when a management host cannot resolve cluster DNS.

GET `/v1/auth/self` sends a freshly authorized response before recording its
ordinary operational event in the same request task. Its metric can be lost if
the process crashes immediately after the response. Mutation audit ordering is
unchanged. A broken metrics store never grants a revoked session: the real HTTP
test returns 200 while valid and 401 after revocation. No completed authority
cache, timeout increase or TLS/origin bypass was added.

A later controller source snapshot had dropped the earlier activity-checkpoint
patch. Do not deploy just one layer of this fix. The final build receipt pins
both account/API source hashes and the resulting executable. Controller SHA256
is `7bef5632a0cabb04ed42020e9a5651bf3a2c2f105b416bcd823141671027b463`.
browser gateway SHA256 is
`2c973649c7d9c6d585289beb7f3d88cab01f9ea327a9b72815ccb5d4a26f7f9f`.
Current model configuration and runtime processes were preserved.

Twenty real identities completed sixty profile checks: gateway profile P95
57ms, session P95 42ms, direct controller profile P95 6ms. A sustained 1,000-read
twenty-client run returned 1,000 HTTP200. Strict native check passes. The complete
native workspace suite reports **1,959 passed, zero failed**. Native gateway
tests also passed **44/44** against the dedicated test database, and the deployed
source account package passed **16/16**. These identity measurements do not
constitute a model-serving or whole-cluster qualification.

## Progressive portal disclosure and responsibility audit - 2026-11-08

The per-page ledger is `docs/PORTAL_SIMPLIFICATION.md`. Keep code completion,
official-site acceptance, previously simplified pages, and remaining exceptional
scenarios separate. Do not infer that every route/state has been accepted from
one existing company account. Default surfaces show status and the next action.
technical details/history/settings use named native disclosures. Required
decisions, scope, payment, destructive confirmations and actual failures remain.

The official Users page rendered hundreds of full access-package milestone
cards at once. A separate `access_record_account` selector now constructs cards
only for the inspected person. It is transient UI state, retained across refresh,
and does not modify the grant form or authority. Organization labels replace raw
tenant pairs on cards. Original identifiers/state remain in technical evidence.
Missing account/membership readiness must not direct operators to deploy a model.
Workspace/grant tables and role editing are progressively disclosed. No records
were deleted or reclassified to make the page look simpler.

Resource allocation forms open for explicit order/person handoffs. The resource
summary stays visible. Order actions precede secondary details. Fulfillment
requirements are labeled and collapsed instead of displayed as completed checks.
Customer invitations, agreement hashes and payment history no longer dominate
the default page. Delivery failures still open the operator outbox. No backend
policy, model limit, runtime argument, resource allocation or inference hop changed.

Native info/format/deny-warn checks and the full native suite passed: 1,961/1,961.
The related JS suite passed 452/452, native UI tests 124/124, strict JS check and
both release bundles passed. JS-only compilation exposed deprecated JSON aliases
and test callback/state-type issues. These were corrected. The test that invokes
Rabbita's intentionally experimental server renderer uses the same local
`alert_unstable` annotation as existing rendering tests, without relaxing
production compiler warnings. No new polling, request or dependency was added.

Private browser release material is under
`/home/HwHiAiUser/progressive-portals-20261108`. Immutable base blobs are hardlinked
instead of re-exported. Keep production deployment snapshots and logs private.
Before publication, both official portals were read while authenticated. The
browser transport subsequently closed. Final visual acceptance must be recorded
separately from deployed-byte and Kubernetes rollout verification.

Both portal rollouts succeeded. External 8443 JS matches the tested bundles:
console `b5d4bcdb107e9df92d6b4ebc02ae2961c358e05eb9d87915d68b223f06660477`,
enterprise `452682814c92ec9690fa8dff307e7cece8a1f0cf42a75286618c79041180eda9`.
Images are `sha256:0458f1ad453db22064875a471f32610f47ee5c58f55e33f8901f7dd3b63f8e90`
and `sha256:a7c4b4431c03cfedce14e5f20f2ab1ccc432acd17367836608c70fc5864b3a7e`.
The first image-push attempt used a tag outside the existing browser release
prefix. The retry used the supported prefix without weakening the uploader.
No backend or GPU runtime deployment was modified. Browser transport failure is
an outstanding acceptance limitation, not proof of sign-out or a reason to reset
someone's credentials. Existing unrelated tracked/untracked work remains unstaged.

## Pagination, exception handoffs and company scope - 2026-11-08

Continue from `docs/PORTAL_SIMPLIFICATION.md` second-round ledger. Six operator
lists now build only a 25-row/card window: accounts, selected-person company
access, workspace profiles, grants, audit and request receipts. Search resets
its page and lists retain independent UI state across refresh. A shrinking
result clamps its visible page. The existing API still returns snapshots: do
not claim server cursor pagination or reduced network bytes. Latest audit and
request records come first. The extra 50-receipt truncation/front-removal loop
was removed. Receipt expansion and copying retain the full value.

Delivery readiness timeouts offer same-operation retry. File/template/unknown
failures name the platform operator, expose a bounded failure reference copy,
and retain same-operation retry behind repair disclosure. No server-side
authorization or retry rule changed. Operator delivery failure links to
deployments. Quarantined lease guidance points to node cleanup verification.
Rejected workspace requests explain the company-admin requirements handoff.

Company switching must clear the old organization's keys, contracts, costs,
machines, services, applications and payment projections before asynchronous
replacement. Same-company refresh retains order/draft state. Creation and join
advance session/poll generations. Invitation acceptance now retains the returned
organization ID, selects it for the bootstrap read and clears the invitation
draft. A missing explicit preferred organization must not silently select
another company. Existing companies are chosen before expanding creation/join.
rejected/suspended/closed companies are not labeled as pending verification.
Pending companies poll company status before application readiness, and old
scoped outcomes cannot repopulate the new view.

Final strict native and JS checks, release bundles, info/format pass. Native
workspace tests pass 1,963/1,963. Related JS tests pass 460/460. The existing
native self-service HTTP test verifies multi-company isolation, approval and
invitation roles in independent temporary storage. No production identity,
membership, credential, order, grant or GPU service was mutated for acceptance.

Pitfall: two native suite invocations overlapped after a failed format-related
check and collided in two test packages' timestamp-based /tmp filenames.
`commercial/offline/store` and `notifications/store` now use independently
allocated temporary directories with deferred cleanup. The final full suite ran
serially and passed. Do not run another native matrix concurrently with a
still-running prior invocation, and do not continue the runner after a failed
prerequisite merely because shell commands used semicolons.

Private browser release root: `/home/HwHiAiUser/portal-pages-r2-20261108`.
Official-site visual acceptance is separate: management explicitly reported
session expiry, and the customer tab returned to login after session restore.
Sign-in was requested. Do not claim new-company production UI-to-UI acceptance
from a single existing company account or infer permission to create test grants.

The final scope follow-up additionally preserves the machine/UI clock while
clearing organization projections, and uses the cleared self-service state when
no company remains. Otherwise the command layer restored the old order/quote.
The enterprise UI/command suite passes 177/177 after those assertions. Final
customer image staging is under `/home/HwHiAiUser/portal-pages-r3-20261108`.

Both official portal rollouts succeeded. Final console image:
`sha256:e16ce392e21345b8fa9e21ea76bffcab0d8a5513cb717f50ce8a085a285d6588`.
customer image:
`sha256:ce1b6c19add59443052524dd04f85700a1ca94fd32c51233b5c3157d796b4e21`.
External HTTPS 8443 JS hashes match final tested assets: console
`af6b006243ea987b735d5ed9e463bd9c7748feef91434b2831f48eb9ddcf48fa`,
enterprise `ec7df985f19ea25e20ea86044bd5d500b8586917ff46aee8f9213375a3e245ce`.
No controller, node agent or GPU runtime rollout was required. Login-dependent
interactive acceptance remains pending. The user has not yet replied to the
current sign-in request. Do not repeatedly request passwords or reset accounts.

## Portal remaining implementation - 2026-11-08

The remaining implementation rows in `docs/PORTAL_SIMPLIFICATION.md` are closed:
six operator lists now read server windows of at most 25 records, with minimal
personnel choices kept separately. Model/catalog search and empty publishing,
company ownership labels, service handoff references, app refresh and mobile
cards, keyboard table scrolling and shared dialog interactions are implemented.
Contract revision and multi-organization behavior reuse the existing authority
and native HTTP regressions. No second set of resource/permission rules was added.

Pagination pitfalls:

- Read-only POSTs must bypass mutation/reconciliation fences while retaining
  route-specific operator/audit authorization. Exclude them from operator
  mutation-audit writes, or reading audit pages immediately invalidates cursors.
- Audit traffic is append-only: pin the highest sequence during traversal so
  new inference requests cannot keep returning the operator to page one.
- Keep choice metadata separate from the visible account page. Replacing the
  entire personnel chooser with the current 25 accounts loses off-page users.
- No selected person intentionally returns no access milestones. Do not use
  that empty array to infer an empty platform or auto-open authorization forms.
- Requests are generation/query/person/session-bound. A stale response or an
  abort from an earlier search must not clear or replace the current result.
- Stores still scan in-memory snapshots. Do not claim indexed database cursors.
  The savings are bounded projection, serialization, network transfer and DOM.

Dialog mechanics live in JS-only `ui/browser_interactions`, shared by both
portals. Cancel IDs are explicit. Escape/backdrop never activate confirmation.
Modal focus is trapped, nonmodal panels leave background navigation usable,
and closing restores the triggering control. Tables remain native HTML.

Automation pitfall: MoonBit `String::replace` replaces only the first occurrence.
Use `replace_all` for intentional repeated source edits, then verify the complete
match count. Linux native controller compilation can spend 10–15 minutes in
`cc1`. Keep optimization flags and avoid overlapping native suites.

Production build baseline is the identity-checkpoint/profile-response controller
under `coffee-auth-queue-20261107/profile-final-control`, SHA-256
`7bef5632a0cabb04ed42020e9a5651bf3a2c2f105b416bcd823141671027b463`.
Do not rebuild from the older `native-glm-20261107/control` binary/source alone.
The reviewed source preserves both identity fixes. The account source differs
from that production baseline only in formatting. Release preparation is under
`/home/HwHiAiUser/portal-finish-20261108` and portal assets under
`/home/HwHiAiUser/portal-finish-shipped-ui-20261108`. Snapshots remain private on the
host. No production identities, orders, permissions, keys or GPU runtime settings
were changed for this acceptance.

Current browser limitation: the official `/user/` tab can be inventoried but
both documented tab-binding APIs return `browser.user is unavailable`. This is
not evidence of an expired account. Do not ask for repeated sign-ins or use a
demo as a replacement. Preserve the separate production visual/interaction gate.

Release completed: strict native and JS checks pass, full native 1,970/1,970,
related JS 444/444, final native UI 189/189. Controller and both portals rolled
out successfully. All six list endpoints and their available next cursors pass
live read checks. Selected-company-person access is scoped correctly. Original
business identity references remain present, service owner/node/runtime bindings
and states agree with the private baseline, and all five GPU workload deployment
UIDs/specifications remain unchanged. Audit-only checks must use the audit-token
reference, not a static operator token. Browser platform-operator sessions retain
their existing role implication. No authentication policy was widened.

Current controller SHA-256:
`98725a6c27d9f26762a9c21e643120de1ef496f5e873587fa229d293f068e1f7`.
Public JS hashes: console
`f0823d9977470c7ef59cdc8e3ad0d646b88fc59726227a002e2432c18b636fc3`,
enterprise `52aa7e7413f878f06d2e293b3c5372bb19d6c80cfa3fff3a7ee541f8a0f5e23f`.
All three supported public sites return HTTP 200. Official browser interaction
and production business/failure drills remain distinct, unclaimed gates.

## GLM pair paused through the operator UI - 2026-11-09

The user explicitly requested pausing .178/.179 using the UI. In the official
`/mana/` deployment page, stopped `glm-5.3.flash` / `service:service-company-text`
once and accepted its existing stop confirmation. The operation completed with
an explicit stopped receipt. The service row now shows stopped and Start.
Both named resources remain spark-57f5-98a504ed (.178) and spark-368c-0f2ee8b2
(.179). Their fresh UI node telemetry shows 112.1/112.7 GiB available memory
respectively (previously 4.0/4.5 GiB), and 0% GPU utilization. This was UI-only
acceptance, not a shell/process-list inspection. No node power-off or scheduling
cordon was requested or performed. Qwen on .177 remains ready. MiniMax on .176
was already stopped before this action and was not changed.

Screenshot: `output/cluster-status-20261109/glm-178-179-stopped.jpg`. The official
management tab is retained as the deliverable. Do not restart the pair without
a subsequent user request.

## Official portal state/button acceptance - 2026-11-09

Fresh official tabs restored browser control. An old tab-binding failure does
not imply session expiry. After a reload, allow the existing session restore
to finish before requesting another sign-in. Both guojiaan and operator were
verified through the real portals. Detailed pass/blocker matrix is in
`docs/PORTAL_SIMPLIFICATION.md`, fourth round.

Pitfalls fixed: a failed console commerce operation cleared global loading but
left its nested commerce view busy. Terminal orders still offered evidence
review and a rejection could revive a cancelled order. Shared trial status
compared a newly read heartbeat against an older request-start clock. Review
now obeys order lifecycle/deadline while preserving completed idempotent
receipts. Heartbeat checks observe time after the snapshot, keeping the same
timeout, pool and active-state rules. Live .177 telemetry additionally showed
about three seconds of positive agent clock skew: status checks must use the
same existing future replay-window bound as signed heartbeat admission, not
reject every future timestamp. Far-future timestamps remain rejected. Do not
adjust host clocks or enlarge heartbeat limits to disguise this mismatch.
Quote UI and API share capability blocker
selection. Unrelated historical diagnostics remain nonblocking.

Stopped owned services retain existing-key QR access. Default application
launches exclude models the current snapshot marks unavailable. QR selection,
outside/Escape dismissal and restored focus were exercised live. Key and URL
copy were verified by private clipboard readback. No secret or QR payload was
written to the repository. Passive access-loaded banners and credential advice
on copying public values were removed. Explicit action feedback remains.
No-pending lease approvals omit the node picker. Linked historical rental
documents show the ended order state and cannot offer machine allocation,
even if the retained packet has its own effective state. Do not conflate a
packet's document lifecycle with the parent order's resource authority.

One nonbinding rental draft was created, observed in both portals, then normally
cancelled with a receipt explicitly confirming no access was activated. The
signed commerce readiness document is not configured, and online GPU inventory
has no capacity. Full commercial conversion cannot be claimed. GLM and MiniMax
remain stopped. Do not restart them to turn a blocked acceptance gate green.
The user subsequently confirmed keeping GLM stopped and limiting this run to
stopped-state buttons, connection configuration and error handling.
Real multi-company creation/invitation/switching remains a separate production
gate. Fixture coverage is recorded separately.

The actual production controller/enterprise baseline had advanced to the
coffee-contact release. Preserve its signed phone-contact registration
compatibility (never accept unsigned browser contact headers), and build portal
layers on the active image, not the earlier image recorded in the third round.
The existing gateway and profile helpers must remain in the controller volume.

Workspace lease acceptance found 848 lease records despite only six active
leases. The local page now shows 25, searches the whole snapshot, prioritizes
requested/active work, and scopes the optional lifecycle graph to that page.
Page/search actions do not call the server cursor API. The existing full
workspace read is unchanged. Request/benchmark metric caveats are inside the
data disclosure. Default UI no longer exposes ConsoleState implementation text.

After merging upstream phone/email registration support, final strict native
checks and the complete runner pass 1,982/1,982. Related JS UI/command tests
pass 441/441. Isolation/public-response heuristics pass.
Production controller SHA-256 is
`623773f93a317a800baa1b3bd73b5c8a6e7545b5d006f3a6b0b6d755e2a41118`.
Native release root: `/home/HwHiAiUser/portal-acceptance-control-r2-20261109`.
final console root: `/home/HwHiAiUser/portal-acceptance-ui-r6-20261109`.
enterprise overlay root: `/home/HwHiAiUser/portal-acceptance-ui-r7-20261109`.
Both remotes advanced to `74c3f21` during acceptance. Merge that registration
update instead of force pushing. Its provider phone-contact implementation
agreed with the already deployed controller. The only API merge conflict was
the duplicate explanatory comment. Preserve the merged gateway and signup
behavior as well as the tested portal fixes.

The final merged-page reload exercised a real transient Unknown observation.
The desired state stayed stopped and the UI retained the service and blocked
recreation/start. Read-only checks of the configured tensorfold rank units on
.178/.179 showed loaded/inactive. Both adapter and controller recovered Stopped
without any lifecycle mutation. Adapter status took 0.65–0.83 seconds and the
controller credential reference matched. Do not disguise observation failures
as stopped, widen timeouts speculatively, or restart a model to clear this state.

## 2026-11-10 - delivery authentication and operator model handoff

Live user IaaS refresh exposed a swallowed HTTP 401: optional delivery reads
converted it into a model outage and hid setup. Full reload confirmed the real
session had expired. Preserve 401 through every optional delivery read and the
outer catch. After generation/company/poll fencing, recover the shared cookie
using the existing rejected-token bootstrap. Never replay a lifecycle mutation.
403 remains an authorization error. Stale failures must not sign out a newer
scope. Enterprise command regressions cover these distinctions.

The operator's access-package model CTA went to Catalog's new-deployment form
even for an existing stopped service. It now opens Deployments, retaining the
person/organization context and return action. Context does not claim to filter
the platform's deployment list or confer company access. Navigation does not
start, create or change a service. GLM remains stopped by the user's instruction.

Read-only production inspection found the mounted offline readiness Secret has
all ten historical entries but expired at 2026-10-23 19:28:07 Asia/Shanghai. Both
readiness env references are absent from the active controller. The old README
missing-implementation inventory predates later retained production evidence.
Do not invent fresh legal approval, dismiss existing exact-scope approvals, or
renew technical attestations by changing timestamps. Requalify current inputs
before configuring a fresh bounded signed document. PdfRenderer versus
MoonLeafPdfRendererPending is enum versus diagnostic, not a schema mismatch.

Phase checks: info/fmt, strict native/JS, native 1982/1982, related JS 443/443,
both release bundles. No backend binary, production records, credentials,
resource ownership or model lifecycle was changed. Real new-company/multi-org
UI acceptance remains distinct from passing isolated native HTTP scenarios.

Both portal layers were released from the actual R6 console / R7 enterprise
bases under `/home/HwHiAiUser/portal-session-recovery-20261110`. Public JS hashes:
console `d04aa6223dcb16a51e2f0a5f9206fbab44b76f63284d7e225eb06590973fafed`,
enterprise `7c0697fd2a1190c20becc17269f1786f0573e752aa7f0a97d6f8db42e46d1b01`.
All three supported sites returned HTTP 200. Live operator session recovered
after reload. Person→Deployments→person preserved guojiaan and showed GLM
Stopped with company-reserved nodes. Final read-only service state remains
desired=false / Stopped. User session genuinely expired and is at login.
post-release user-session browser verification awaits the requested login,
not a controller change or a claim that fixtures constitute that acceptance.
Screenshot: output/portal-acceptance-20261110/person-deployments.jpg (private,
uncommitted, no secrets). SSH/scp can transiently close at the jump host. A
bounded reconnect worked. No credential reset was needed.

Screenshot review then caught deployment buttons clipped at a 1036px desktop
viewport: the table's global 48rem minimum plus a 12% action column squeezed
the stop label. Start also reused the stop danger class. The deployment table
now has its own 36rem minimum, fixed status/action widths and nonwrapping action
buttons. Only stopped managed services get the primary Start action. Stop keeps
its danger style and existing confirmation. No lifecycle condition changed.
Final phase checks pass native 1983/1983 and related JS 444/444. The final console
overlay is `/home/HwHiAiUser/portal-deployment-actions-20261110`, JS SHA-256
`a4d35619cecbce27b92ff4701e2c7bfa46323373c6e6089dda17516ab548d2cb`.
Enterprise remains the session-recovery release above.
Final official browser screenshot at 1036px confirmed tables 728px within 730px
containers and all action buttons 80x44px without wrapping or clipping. Start
is primary, Stop is danger. No lifecycle button was clicked. Final screenshot
is output/portal-acceptance-20261110/deployment-actions.jpg. Public digest and
all three site HTTP checks passed again after the final console rollout.

## Management networking inventory / planned dual-port card - 2026-11-10

User plans to install a dual-port NIC in the current management host: existing
connection should become 192.168.2.173, new ports .174 and .175. Inventory only.
no address, route, bridge, service, node identity or switch configuration changed.
Current .175/24 is assigned to br-ngfw-in, whose physical member is eni3
(Intel I210, negotiated 1000 Mb/s), not directly to the physical interface.
Default route is via 192.168.2.1 on br-ngfw-in. eni4 (negotiated 2500 Mb/s)
belongs to a separate br-ngfw-out with 192.168.133.15/24. Preserve that network.
eni0 is a separate Intel I219-LM link, not br-ngfw-in's current member.
K3s node ubuntu InternalIP and Flannel public-IP both currently use .175.
Host services bind .175 at 5908 (GLM lifecycle), 5911 (business apps), and other
existing ports. Retaining .175 on this same host avoids gratuitous endpoint
renumbering. Do not globally replace .175 with .173 or start paused GLM.

Before applying the planned move, identify the installed card's actual port
names/MACs and switch VLANs, verify .173/.174 allocation, provide persistent
configuration and rollback, and keep a working management connection during
the .175 handover. Three independent links in the same subnet need deliberate
source routing/ARP behavior. Distinct IPs alone do not ensure distinct physical
egress paths. Do not bridge multiple switch-facing links together casually.

### Existing management link moved to .173 - completed 2026-11-10

User subsequently authorized moving the existing link now, before installing
the dual-port card, and supplied sudo authentication for this host. No credential
was stored in scripts, snapshots or this record. A temporary authenticated root
SSH shell was closed after the operation.

`/etc/netplan/01-network-dhcp.yaml` now persistently lists .173/24 first and
.175/24 second on br-ngfw-in. The existing gateway, DNS, eni3 bridge member and
separate br-ngfw-out/192.168.133.15 configuration are unchanged. .175 remains a
temporary compatibility/service alias until the new card arrives: K3s advertises
.175 and existing service binds/DNS/NAT can keep using it. This is not a complete
removal of .175. .174 has not been assigned. Do not globally renumber existing
service references or start the paused GLM pair as part of this work.

BusyBox duplicate-address ARP probes for .173 returned zero responses before
assignment. The root-only source backup is under
`/var/lib/lunanexa/management-network-20261110/netplan-before`. The only source
change was one added address line before .175. `netplan generate` passed and
`netplan try --timeout 120` applied it with timed rollback. A new SSH connection
to .173, HTTPS and all four worker pings succeeded before accepting the change.
`ip route get 192.168.2.176` now selects source 192.168.2.173. There was no reboot.

Local SSH alias `lunanexa-management` now connects to .173 and retains
`HostKeyAlias 192.168.2.175` to validate the existing pinned host key, not bypass
validation. Local config backup: `~/.ssh/config.before-network173-20261110`.
Fresh alias connection succeeds. Controller, identity, portals and Qwen remain
ready, Qwen health returns 200, internal HTTPS on .173:443 and external HTTPS
8443 return 200, and the business backend on .175:5911 reports ok. Both TensorFold
rank units remain inactive. All five intended cluster nodes remain Ready.
the pre-existing unrelated .180 stays NotReady.

NIC discovery baseline (three pre-existing physical PCI interfaces):
- eni0: MAC 00:30:18:17:83:a1, PCI 0000:00:1f.6, Intel 8086:1a1c, e1000e.
- eni3: MAC 6c:b3:11:72:9b:9d, PCI 0000:04:00.0, Intel 8086:1533, igb.
  the current 1 GbE management bridge member.
- eni4: MAC 00:30:18:17:83:a2, PCI 0000:06:00.0, Intel 8086:125c, igc_226.
  the separate 2.5 GbE outer bridge member.

Machine-readable baseline: remote
`/home/HwHiAiUser/management-network-20261110/nic-baseline-before-card.json`,
local `output/network-migration-20261110/nic-baseline-before-card.json` (0600).
It includes names, current/permanent MACs, PCI identities, drivers, MTUs, links,
bridge members, addresses, routes and policy rules, without credentials.
`scripts/management-nic-inventory.mbtx` provides read-only inventory/discover.
Its remote copy is beside the JSON. Run it with `discover BASELINE.json` after
installation, inspect new/changed PCI/MAC entries, then map and assign the two
new ports deliberately. Before the card, discovery correctly reports zero new
NICs. Native standalone check and execution pass. No product code changed.

Netplan pitfall: this host's older `netplan set --origin-hint` cannot round-trip
the existing empty Ethernet maps (`eni3: {}`, `eni4: {}`), and rejected its
temporary output because eni4 was omitted. It did not modify the source or
runtime. The exact one-line source edit and a complete diff against backup
avoided changing unrelated bridge configuration.

### Dual-port card installed and assigned - 2026-11-10

User confirmed installation, continuing the explicit .173/.174/.175 plan.
Discovery against the saved three-NIC baseline found exactly two new functions:
Intel X540-AT2 8086:1528, ixgbe, PCI 0000:01:00.0/.1. Brought their links up.
after autonegotiation both report carrier and 10000 Mb/s, MTU 1500.

Final persistent mapping:
- .173/24 remains on br-ngfw-in via existing eni3, MAC 6c:b3:11:72:9b:9d.
- .174/32 is on enp1s0f0, MAC 1a:4b:24:b4:24:83.
- .175/32 is on enp1s0f1, MAC 1a:4b:24:b4:24:84. It is no longer an alias on
  the old management bridge.
- br-ngfw-out / eni4 / 192.168.133.15 is preserved.

The /32 addresses deliberately avoid competing automatically connected main
routes for three independent NICs on the same LAN. Source rules 10174/10175
use tables 174/175, each with the LAN link route and .1 gateway. Management's
ordinary main/default path remains .173. Destination exceptions 10042, 10043,
10133 keep pod CIDR 10.42/16, service CIDR 10.43/16, and the existing outer LAN
192.168.133/24 in the main table, before source rules. Omitting these exceptions
initially sent source-.175 host-to-pod traffic toward the router. Fixed before
acceptance. Preserve them in future routing changes.

`/etc/netplan/01-network-dhcp.yaml` is root-owned 0600. MAC matching identifies
the two new functions. ARP ignore=1 / announce=2 is configured only for these
two interfaces and br-ngfw-in in `/etc/sysctl.d/70-lunanexa-multinic-arp.conf`.
existing loose reverse-path filtering and every firewall rule are unchanged.
No bonding, extra bridge between switch ports, switch/LACP change, model
parameter change or GPU runtime restart was performed.

Backup is `/var/lib/lunanexa/management-network-dualport-20261110/netplan-before`,
with prior ARP values in `arp-before.conf`. Generated configuration was checked,
then applied with a 180-second netplan try. Fresh SSH on all three IPs, correct
source routes, gateway and GPU reachability passed. Configuration was accepted.
the cluster/outer-LAN rule exceptions were subsequently persisted, generated and
reloaded. A second explicit networkctl reconfigure confirmed addresses/routes
return from persistent configuration. Reconfigure is asynchronous: immediate
`ip addr` can transiently omit an address. Wait for actual configured state.

Physical-path acceptance: .178's neighbor table maps .173 to the original MAC
and .174/.175 to their respective new MACs. Qwen health through each new source
returns 200. The business backend at .175:5911 reports ok. All four Spark nodes
and management are Ready. The host had rebooted for hardware installation
before this task. K3s now automatically advertises .173 and flannel.1 binds
local .173 on br-ngfw-in. No K3s identity/config change was needed this turn.
GLM TensorFold rank0/rank1 remain inactive. No inference test job was submitted.

The reboot also exposed existing missing normalized containerd image-name
references. Homepage/login pods were in CreateContainerError (`docker.io/library`
aliases missing although the exact image manifests existed). Restored aliases
only, using existing pinned manifests, for identity login-20261020, web
login-20261020-final, and acceptance identity reg3. No image rebuild, deployment
spec change or permission expansion. Both identity deployments recovered 2/2
and homepage 1/1. Internal 443 and external 8443 now return 200 again.

Distinct pre-existing issue found, not changed: comfyui-public-proxy cannot bind
0.0.0.0:5005 because the existing user `moonmoon-rabbita-alpha.service` owns
127.0.0.1:5005 (python3). Proxy is CrashLoopBackOff. Do not claim 5005 acceptance
or stop MoonMoon as part of NIC assignment. Core website/Qwen checks are separate.

Inventories before and after card configuration are saved remotely beside the
original baseline (`nic-after-card-before-config.json`,
`nic-after-card-configured.json`) and mirrored to local
`output/network-migration-20261110/`. Final Netplan and ARP settings are in that
local artifact directory as well. Root SSH session was closed. The supplied
sudo credential was not saved to files. Keep both baselines for future changes.

### MoonMoon removal / 5005 recovery / six 10GbE links - 2026-11-10

User explicitly requested removing MoonMoon, restoring video proxy, and checking
.174 through .179 for 10GbE. Disabled/stopped the exact user unit
`moonmoon-rabbita-alpha.service`, archived its unit file to
`/home/HwHiAiUser/management-network-20261110/removed-moonmoon/`, then reloaded
the user manager. Unit now not-found/inactive. Its default.target autostart link
is removed. Release/application data was retained. This is a reversible service
removal, not deletion of project files.

Rolled only `lunanexa/comfyui-public-proxy` to clear the prior crash backoff.
It is now 1/1 Ready and owns 0.0.0.0:5005. The root UI, system_stats and queue
endpoints return 200, including a request from .178 across the switch. These
are transport checks, not a newly completed video generation.

All six requested LAN interfaces report 10000 Mb/s, full duplex, carrier 1:
.174 enp1s0f0 and .175 enp1s0f1 on management (ixgbe). .176/.177/.178/.179 each
enP7s7 (r8127). This verifies negotiated link rates, not measured end-to-end
throughput. .173's separate management port remains 1GbE. Machine-readable
evidence: local `output/network-migration-20261110/ethernet-link-audit.json`,
also copied beside the remote NIC inventories. No switch or GPU configuration
was changed for these reads.

Generation-path finding and pending decision: `/h3/v1/models` through 5005
returns 502 because the old `minimaxh3-fl2va` Service has no endpoints. Its
vLLM-style CPU public-workspace workflows are different from the currently
running `lunanexa/comfyui-h3-native` on .176 (ComfyUI port 8188, NodePort 30188,
Service 10.43.101.131). The active native engine has a separate workspace under
`/var/lib/lunanexa/comfyui-h3-native/workspace`. Do not publicly repoint its raw
history/files by assuming it is the old anonymous public PVC. Existing personal
and public workspace separation remains a user requirement. Asked the user
whether to expose that native workspace on 5005 (would expose existing workflows
and videos without login) or keep the original public workspace separate.
No answer received at this checkpoint. Do not claim full generation acceptance
or start old GPU runtimes while that scope is unresolved.

Read-only node-schema inspection script:
`scripts/inspect-video-node-schemas.mbtx`. An initial broad name filter produced
excessive native experimental-node output. It now prints only four exact core/
legacy node schemas. Standalone native check and formatting pass. Saved node
catalogs on management contain schemas only, not workspace history/prompts.

### 5005 native H3 without login - published 2026-11-10

User answered the explicit public-workspace question: users should not log in
to use 5005. Continued the disclosed native-workspace public route. No repeated
confirmation was requested. Public proxy now targets the existing native H3
Service on .176, not the empty legacy vLLM Service. Its UI, native queue, GPU
metadata, nodes and WebSockets are anonymously available. Comfy Cloud's optional
account button is not a prerequisite. Browser showed an enabled Run control
without an account. No personal LunaNexa gateway/session policy was changed.

`scripts/route-public-comfyui-native.mbtx` updates only the proxy ConfigMap with
resource-version/value fencing, snapshots old ConfigMap/deployment privately,
and rolls only the proxy. Native GPU runtime, model/quality/concurrency settings,
old public workspace and private account workspaces are unchanged. The old
public workspace PVC is retained. `/view` and `/api/view` fall back to that
previous public service for a file absent in the native workspace. The obsolete
`/h3/v1/` block was removed. Old vLLM graphs are not native graphs. Existing UI
tabs should refresh and use native H3 workflows.

Remote snapshots/verification root:
`/home/HwHiAiUser/public-comfyui-native-20261110`. Rollback is the same script's
rollback phase. No previous data or model files were deleted.

Acceptance: public domain `http://suanli.kechuangfuwu.com:5005/` returns 200
from the development machine without cookies/authorization. Direct LAN .175
is not routed from that machine, so browser verification used a temporary
loopback SSH forward. This is not a direct-LAN browser claim. Native browser UI
and templates loaded anonymously with enabled Run and 0 active jobs. The test
tab was closed. Screenshot: `output/public-comfyui-native-20261110/anonymous-native-workspace.jpg`.
Temporary local port 15005 tunnel was terminated after acceptance.

`scripts/verify-public-native-video.mbtx` verifies anonymous CUDA GB10 runtime,
native H3 node catalog and queue, then media byte ranges and ffprobe using the
existing ffprobe inside the native runtime container (none installed on the
manager). Native in-memory history/output had no retained video for this check.
an initial history-based check correctly failed. Selected a retained MP4 on the
old public PVC instead and tested its fallback route. Both /view and /api/view
return 206. Final ffprobe plus complete ffmpeg decode via the domain URL from
the Mac and through the proxy from the native container pass without errors:
H.264, 608x352, 20.04 seconds (`LunaNexa20s_00001_.mp4`, retained old public
file). An initial arbitrary `seg1` clip gave metadata but produced partial/NAL
errors in the external HTTP probe. It is not playback acceptance. Verification
now rejects ffprobe stderr as well as failure exit codes and requires full
error-free decode. Existing media was not rewritten to hide that result.
New generation was not submitted. Do not report a fresh
native video generation success. Verification JSON is mirrored under
`output/public-comfyui-native-20261110/`. Both new standalone scripts pass
native deny-warn checks and formatting. No product contract/library changed.

## MoonBook content audit and release - 2026-11-10

Reviewed all 41 coursebook pages and complete English/Chinese projections against
50 tracked sources at d255f4f3479fc15dce693b9ac6c3dea98eed5775 plus the existing
dirty checkout. The previous September content, October evidence and README
revision disagreed. Only three old tracked sources had hash drift, but new
implementation and deployment evidence revealed many more stale claims. Hash
refresh is not semantic review. The evidence ledger now records complete
per-page/source/locale review coverage, with regression checks.

Corrected contact registration versus ownership verification, shared sessions,
16 MiB body versus 10,000,000-byte input budget and 524,288-token configured GLM
context, generic service/resource ownership, optional evaluation, multi-file
modelstore materialization, retained idle caches, personal versus public native
ComfyUI, hosted plugin boundaries, company review, storage/registry and commerce
activation. Historical UI campaigns/planning are dated. Old disconnected
screenshots and validation-process details are advanced-only. The current
reference identity and runtime-qualification guides were corrected too. See
docs/COURSEBOOK_CONTENT_AUDIT_20261110.md for all page outcomes and recipe bounds.

Only the three data JSON files were published. The deployed HTML, JS, CSS and
images were retained exactly. Baseline shell files also match local source.
Final image: moon/lunanexa-coursebook@sha256:b7081f214296856ab52f19343db140632e58ed40d6d40a43289a44378b09827d.
Remote release/rollback snapshots:
/home/HwHiAiUser/coursebook-content-20261110-r2 (preceding reviewed candidate),
and /home/HwHiAiUser/coursebook-content-20261110 (original production image
c855ac6e29131adf9a1d76f1d84fbb3007b7aca98a0c14735bae7f6f9c4b8146).
The UID/image-fenced patch changed only lunanexa-coursebook-public-gateway.
All six served assets match expected bytes over public 8443 and internal 443.
all three supported portal/doc routes serve HTML after rollout. No controller,
GPU runtime, authorization, model lifecycle or business record was changed.

Final data SHA-256:
- coursebook.json: 934890f89fafbd529405f065182f82f739e1ca00a6217ddf77761ef266eb6b08
- coursebook.zh-CN.json: f5fc19497bf1f0a1f1bd5cceb621ddc5f7d6ef6c31cebf37a1880cc36ab0c661
- coursebook-evidence.json: c2af875b775ef0508333353af3be9f014df9364c3bf3fb247fa98f45ce2e3dd1

Validation: info/fmt, strict native, native 1983/1983, documentation/diagnostic/
support-report 54/54, manifest renderer, minimal image-context tests, 15 shell
recipe syntax checks and source drift 0/50. The three data files are 324,161
bytes versus 346,045 before review (6.3% smaller). No new frontend request or
runtime cost was introduced. Unrelated AGENTS.md trailing spaces predate this
work. Scoped diff checking passes. Public interfaces remain unchanged.

Official /docs/ browser checks covered desktop Chinese/English, 390px English
registration and Chinese workspace table, menu navigation, revised-limit search,
empty search, keyboard dismissal/focus return, advanced evidence and final
standard-mode disclosure. Body width equals 390px. The 580px table scrolls inside
its 356px container. Locale and viewport were restored. Native AX represents
the technical-notes button as a checkbox. DOM correctly exposes a button.
Use DOM role button when testing it. After viewport override, tab.screenshot()
shows the correct narrow rendering. The combined native screenshot wrapper can
show a scaled stale image. Copy displayed its success toast, but the separate
clipboard reader returned empty, so exact OS clipboard bytes are unverified.
200% text zoom, print/reduced-motion, optional live-guide success and current
authenticated customer workflows were not re-certified. No inference/video job,
credential redemption, payment, signature or destructive cleanup was executed.

## AI foundations course expansion - 2026-11-10

Expanded the existing MoonBook site from 41 to 60 bilingual lessons. Nineteen
introductory lessons now precede platform documentation in five sections: LLM
basics. Prompt/context/harness/agent engineering, loops/RSI and multi-agent.
chips/clusters/engines/metrics/token factories. Coding/AIGC/AI4S/other work.
industry and LunaNexa's narrow platform role. The new default `ai-start` gives
a simple 120-minute speaking route including examples, questions and a break,
plus a 25-minute short route. Durations are suggested, not measured learning
outcomes. Each lesson has practice, transfer and retrieval with a revisit time.
All 41 previous platform pages and their Chinese overlays are semantically
identical to the start-of-task snapshot. Their existing URLs remain valid.

`docs/AI_FOUNDATIONS.md` records definitions, original toy examples, checked
primary references and the platform boundary. Educational application examples
do not assert live offerings. Managed inference nodes remain free of application
agents, MoonSuite products, domain data and application credentials. Separate
workspace domains retain their existing boundaries. RSI is distinguished from
retry/self-critique and bounded code search, and aggregate token throughput is
distinguished from individual latency and useful accepted work.

All 60 bilingual pages have review coverage. The evidence ledger has 51 source
digests. Its original content-audit report still describes the original 41-page
review, while the curriculum source describes the 19-page expansion. Independent
subject-matter review and representative beginner comprehension testing were
not performed and are explicitly recorded as missing evidence. No simulated
human comprehension result is claimed.

Authoring/release evidence is under `output/ai-foundations-20261110/`: five
lesson payloads, deterministic `assemble.mbtx`, semantic preservation and raw
byte measurement in `verify-content.mbtx`, before/stage snapshots, and a fenced
content-only `release.mbtx`. The three JSON assets grew from 324,161 to 457,722
raw bytes (+133,561). No new frontend code, image, CDN dependency, request path
or backend service was introduced. Release preserves the deployed shell and
image layers, changing only the three documentation JSON assets.

Published documentation image:
`moon/lunanexa-coursebook@sha256:e1502b1c48d870e1f1793304d7409f81d7625c311127ae6f46e13f93ad627897`.
Deployment UID/prior-image tests fenced the single docs-image replacement.
rollout completed. All six staged assets match exact bytes on public 8443 and
internal 443, and `/user/`, `/mana/`, `/docs/` serve HTML. No inference runtime,
GPU allocation, portal deployment or customer business state was changed.

Validation passed: 55 documentation tests. All 51 source digests unchanged.
15 existing shell recipes pass `bash -n` without execution.`moon info`,
`moon fmt`, native deny-warn check and all 1,983 native tests. Scoped whitespace
checking passes and public MoonBit interfaces remain unchanged.

Official browser acceptance covered the new default Chinese desktop route,
English translation, concept search and navigation to the latency lesson,
390px English metric-table overflow, mobile menu navigation, Chinese opening
flow and retrieval-answer disclosure. Body width is 390px. The 580px metric
table scrolls in its 356px container. Restored Chinese and default viewport.
The course tab is retained as a deliverable. 200% text zoom, print and independent
audience testing remain unverified. No backend/model capability was exercised.

Pitfall: the previous compact helper locates locale objects by a key prefix.
Reusing a group slug as a page slug (`ai-industry`) makes it match the navigation
string before the page object and corrupt the locale structure. Checks caught
this before release. Rebuilt from the saved baseline and use the new assembler's
separate evidence formatter. Do not run the old compact helper on this expanded
book. Regression checks require both complete bilingual pages and string-valued
navigation labels. Browser screenshots captured immediately after a viewport or
locale action can show the previous frame. Inspect the resulting DOM and take
a subsequent screenshot to judge the actual layout.

## Classroom rewrite after user rejection - 2026-11-10

The user explicitly rejected the first AI introduction as unsuitable for a
classroom and too AI-written, then instructed: remove all hardening from the
introduction. This is a durable editorial requirement. Do not put permission,
acceptance, risk, SLO, readiness, platform-boundary disclaimers or engineering
review checklists back into introductory teaching. Do not reuse the repeated
practice/transfer/checkpoint/revisit template. The user's teaching direction
overrides those defaults in the MoonBook skill. Actual application controls and
the original platform operation guides were not changed.

Rewrote all 19 new lessons in both languages around a weekend-planning
conversation. Start with familiar events, explain them, then introduce names.
Tokenization uses pieces and IDs. Next-token prediction uses sentence completion.
training/context uses learned ability versus a desk of materials. Harness uses
weather-tool calls. Loops use writing/running/changing code. Multiple agents use
travel-planning division of work. Chips use a kitchen analogy and latency versus
throughput uses a coffee shop. Applications begin with actual kinds of work:
packing-list software, creative media, protein prediction and meeting notes.
The final platform page simply places LunaNexa in the picture. Main content
contains no hardening passages or workbook templates. The two-hour and short
speaking plans are advanced-only. The opening starts directly with a conversation.

Updated `docs/AI_FOUNDATIONS.md` to record this teaching approach and sources.
Retained all original 41 platform pages and Chinese overlays unchanged.
`output/ai-classroom-20261110/` contains the rejected-version snapshot, five
replacement payloads, assembly/preservation scripts and content-only release.
Combined JSON size is now 407,821 raw bytes, down 49,901 from the rejected
version. Shell assets and backend services are unchanged.

Published image:
`moon/lunanexa-coursebook@sha256:493f04e5a1b8f78c336fde3070d57906580b8287a12503e7a4d00109652abaa3`.
Documentation rollout completed. Six assets match staged bytes on external
8443 and internal 443. All three supported routes serve HTML. Passed 55 docs
tests, 51 unchanged source digests, native info/fmt/deny-warn and 1983 tests.
The curriculum regression now enforces absence of hardening/workbook blocks
and keeps the speaking schedule out of the normal opening.

Official browser showed the new Chinese desktop opening, Token explanation,
English translation and 390px Chinese typography with no body overflow. Restored
Chinese, default viewport and the new opening. Retained the tab. No live
classroom trial was performed. Do not describe automated checks as teaching
quality or claim the user has accepted this rewrite.

## Animated classroom projection and full author walkthrough - 2026-11-10

User asked to go through the whole course as a teacher, make it directly
projectable, use concrete examples and diagrams, start immediately and avoid
small talk. They additionally required animation. Do not return to documentary
prose, decorative motion or the earlier hardening/workbook templates.

Added a projection view inside the existing MoonBook `/docs/` site. The normal
AI chapter header has “开始上课” / “Start presentation”. Direct entry:
`/docs/?view=lecture&page=ai-start`. It has 43 content screens plus a break and
questions (45 total), with a 120-minute speaking plan. Slides are manual.
animations have play/pause, next step and restart. Arrow keys turn slides,
Space advances a diagram, Escape exits. Speaker notes are separate from the
audience canvas. Chapter selection, both languages, refresh/deep links and exit
to the corresponding book chapter work. The initial screen directly shows
translation, summary and coding inputs/outputs. The travel-chat warm-up is gone.

Visuals are native SVG/DOM: token pieces/IDs, probability bars, autoregressive
feedback, context/tool paths, parameter updates, agent/RSI cycles, parallel-time
bars, latency timeline, batching, code/output, denoising and protein ribbon.
Motion explains data movement or changing values. It is finite and started by
the user. Animations stop when leaving a figure/view or hiding the document.
Reduced-motion CSS is included. No external runtime, CDN, font or model call
was added. Projection normally shows title, visual and one conclusion. Detailed
explanations and transitions live in bilingual speaker notes.

Permanent content authoring: `scripts/build-ai-lecture.mbtx` produces
`docs-site/ai-lecture.json`.`scripts/sync-ai-coursebook.mbtx -- RFC3339_TIME`
updates the 19 book chapters, localized projections and evidence hashes.
The normal book reuses the same visuals. Chinese diagram overlays inherit the
bilingual canonical visual to avoid duplicate data. All original 41 platform
chapters and Chinese overlays remain semantically unchanged. The source ledger
now has 52 entries. Authoring rules/references are in `docs/AI_FOUNDATIONS.md`.

Completed an author walkthrough of every one of the 45 Chinese screens: opened
notes and advanced every diagram stage in order. Also walked all 45 English
screens. Found and fixed English label overflow on RAG, factory, scientific
search and recap screens. Rechecked the four corrected screens. Fixed blank
code-line rendering, duplicate SVG marker IDs, stale slide URL parameters,
language-specific region names and static “10:00” that resembled a countdown.
Actual playback reached its final stage and stopped. Pause held its stage.
restart, manual steps, Space, arrow keys, reload, exit and re-entry were checked.
This is author rehearsal, not a live two-hour audience trial. Do not claim
measured classroom comprehension or that the user has accepted the result.

`output/ai-projection-20261110/REHEARSAL.md` records the sequence and findings.
The output directory also holds before/stage snapshots, preservation checks,
test logs and release tooling. The classroom JS/CSS plus lazily fetched deck are
about 200 KB raw. Deck data is fetched only when entering projection. Current
figures have a few hundred nodes at most. There is no infinite animation or
background polling. No backend, model runtime or GPU resource was changed.

Updated both coursebook container packaging paths and optional browser-layer
assets so the viewer and deck ship together. Fixed versioned asset URLs to
avoid stale JS/CSS after refresh. Browser-layer helper retains compatibility
with historical staged bundles that lack the optional new assets.

Published documentation image:
`moon/lunanexa-coursebook@sha256:05c42cd25ef8b792d9a0f10b46d56f1fe2eca634d3805cbf7f3d0ebadfd345e8`.
Rollout completed. Nine assets match staged bytes on external 8443/internal
443. All three supported portal routes serve HTML. Passed 59 documentation
tests, minimal image-context tests, native info/fmt/deny-warn and 1,983 native
tests. Source drift is zero. Public MoonBit interfaces are unchanged.

Official-site browser checks covered entry from the book, probability playback,
parameter-update values, denoising animation, English latency timeline and
390px controls. Body remains 390px. Wide figures scroll inside their viewport.
Restored Chinese/default viewport, retained the official first-screen tab and
closed the local rehearsal tab/server. No 200% text/print or real audience
trial was performed. Use “43 content slides and a 120-minute plan”, not an
assertion that an actual two-hour class was delivered.

## Public lecture research and original teaching art - 2026-11-10

User rejected the projection as too basic and explicitly asked to search other
public lecture designs, then revise. Inspected Li Hung-yi's actual introductory
PDF pages 7 and 17 (downloaded/rendered), 3Blue1Brown's GPT prediction image,
Jay Alammar's token/vector diagram, Transformer Explainer's interface and
Google PAIR's controlled-input explorable. Exact primary links, inspected
scope and derived decisions are in
`docs/AI_TEACHING_DESIGN_REFERENCES_20261110.md`. Do not claim to have studied
Stanford CS25 slide designs. Its lecture links were found, not inspected.
No third-party artwork, slides or prose were copied.

Added `lecture-studio.js/css`: original SVG documents, model layers, editors,
GPU/memory/data buses, racks, queues, café denoising panels, video frames/audio
timeline and protein ribbons. Semantic colors and stable object positions
connect stages. Replaced the shared giant comparison boxes with ruled columns.
Three teaching experiments calculate actual results: temperature normalization
and sampling, gradient updates of y=w*x with MSE, and JavaScript default versus
numeric sorting. These are small teaching examples, not connected model runs.
Training's bilingual slides and notes now match the worked numerical example.
Normal book figures reuse the same new art. No hardening/workbook boilerplate
was restored. Retain the user's direct classroom style requirements.

Walked all 45 Chinese and 45 English screens, advancing every diagram stage.
Found and fixed an English Output-label overflow. Rechecked the corrected SVG
inside the visible lecture canvas. Important pitfall: querying the first SVG
without scoping to `.lecture-canvas` reads the hidden underlying book figure
and gives false projection geometry. Checked real temperature/sampling,
continued training (MSE falls 10.50→2.99→0.85), code execution, notes and playback
termination. Mobile keeps figures horizontally scrollable, as before. Restored
default viewport and Chinese. This is author review, not audience acceptance
or a measured two-hour class.

All 41 platform chapters/localizations remain semantically unchanged. There
are 54 source entries and zero drift. Passed 61 documentation tests, minimal
image-context checks, moon info/fmt/strict native and 1,983 native tests. Public
MoonBit interfaces unchanged. New studio JS/CSS are 40,478 raw bytes. Total
classroom assets including the lazily fetched deck are 242,941 raw bytes.
No external fonts, CDN runtime, model weights, backend or GPU load were added.
Updated every documentation packaging path to ship the studio module/styles
before the viewer. Versioned URLs prevent stale cached assets.

Published image:
`moon/lunanexa-coursebook@sha256:226ee8d16ac979e4a4fa01eee5ea90bafdab1b4665d9820532b63f1f66b20a2f`.
Rollout succeeded. All 11 assets match staged bytes on external 8443 and internal
443. All supported routes serve HTML. Official browser verified probability,
training, GPU and video scenes and language switching. No console errors.
Retained `/docs/?view=lecture&page=ai-start`, closed local preview and server.
`output/ai-studio-20261110/` holds prior snapshot, reference PDF renders, test
and release logs plus `public-gpu.jpg` and `public-video.jpg` screenshots.
Do not describe passing tests or publication as the user approving the design.

## Second lecture-design research and revision - 2026-11-10

User requested more examples and another revision. Added actual inspection of
five works: Anthropic's coding-agent swimlane image, Hugging Face's continuous
batching image, UW CSE599K serving PDF pages 10/11 (downloaded/rendered),
Diffusion Explainer (including timestep slider), and Bycroft's nano-gpt overview.
Separately read DeepMind's GNoME description to check scientific feedback.
Extended `docs/AI_TEACHING_DESIGN_REFERENCES_20261110.md` with precise inspection
scope, links and applied ideas. No source artwork is included in the website.

Rebuilt eight scenes: weather-dependent agent choices, fixed/dynamic workflows,
three distinct objects of improvement, hypothetical RSI version chain,
coding-agent message swimlanes, concrete multi-agent product handoffs, calculated
batch scheduling, and scientific candidate scatter/observations. Diffusion also
shows its text condition. Café video frames use progressive camera cropping.
Added two-slot decode-only scheduling computation and a weather-result selector.
The former compares identical lengths [2,4,1,3], yielding 7 versus 6 rounds and
ten tokens each. The latter chooses between two prepared explanatory paths,
not a connected autonomous agent. Fictional/scientific values are identified.
Updated matching bilingual notes. Keep the user's ban on introductory hardening
and repeated workbook templates. Original 41 platform chapters remain unchanged.

Walked 45 screens in each language and every diagram stage. Actual screenshot
review found overlapping branch labels and collapsed spaces between science
table values. Fixed with separate label positions and independently placed
table columns. SVG collapses multiple ordinary spaces: do not align columns by
padding a text string. Rechecked both corrected scenes. Tested third-round
counts (5/10 vs 6/10), completion, reset, normal-step synchronization, weather
switching and 390px controls. Wide mobile figures still scroll internally.
This is author review, not a real audience trial or user acceptance.

Passed 62 docs tests, image-context tests, moon info/fmt/strict native. No public
MoonBit interface changes. Source drift zero across 54 entries. Full native run
was **1981/1983**, failing operator_reads_wbtest.mbt's reconciliation read test
(401 vs 200) and trial_key_repair_wbtest.mbt's legacy trial-key test
(AccountError.Unauthorized). Isolated sequential rerun of those two files passed
**5/5**. Their fixtures use 60-second credentials. Load/timing is a plausible
cause, not proven. No auth/backend files were modified. Do not claim the full
matrix passed. Preserve both full and retry logs. Contract preview computation
made the full run slow under current host load. The process was progressing.

Published docs image:
`moon/lunanexa-coursebook@sha256:5828a816f9f74803855fdd52385bf04d910a51d31a1e33324c2df78a284ace0c`.
All 11 resources match exact staged bytes on external 8443/internal 443, and all
supported routes serve HTML. Fresh remote release directory ends in
`ai-studio2-20261110-final`. An earlier prepared candidate was superseded before
publication by screenshot corrections. Local release helper points to final.
Official browser checked scheduling, weather choice and corrected English
scientific table. No console errors. Restored Chinese/default viewport and
retained the course opening. Closed localhost tab/server.

Evidence is in `output/ai-studio2-20261110/`, including REVIEW.md, references,
logs and public-batching.jpg/public-agent.jpg. Classroom assets total 255,811
raw bytes, up 12,870 bytes from the first studio release, with no external
runtime/model download, polling or GPU/backend load.

## 2026-11-10 - Local build disk cleanup

The Mac data volume had only 1.3 GiB free. The management server was not full
(96 GiB free). The largest recurring source was accumulated MoonFish installed
payloads in both the Desktop app workspace and `/Users/kq/moonsuite`, alongside
regenerated compiler/script caches. Removed 559 obsolete payloads and 583 unused
cache directories. The Mac had 49 GiB free after cleanup. Concurrent LunaChip
and LunaFlux native test builds were left running and continue writing output.

Preserved active MoonFish 0.22.358, rollback payloads 0.22.357/0.22.356, original
pack manifests/receipts/uninstall notes at their canonical paths, product data,
models, and running app resources. Do not treat MoonRobo `target` (experiments
and checkpoints), LunaFlux `_build/models`, or active LunaChip hardware output
as disposable compiler caches. MoonDesk runs directly from its native build
and UI dist paths. Preserve those while live, and preserve primary native CLI
build outputs for cold launches.

Reusable standalone tools are `scripts/clean-local-build-caches.mbtx` and
`scripts/prune-obsolete-moonfish-builds.mbtx`, each accepting `report` or `clean`.
They inspect live references and recent files. The pack helper also fences the
active pointer and retains provenance. No automatic retention schedule was
installed. Private manifests and receipt backups are under
`output/build-cleanup-20261110/`. Post-clean MoonFish report found zero eligible
payloads. Both helpers passed formatting and standalone native deny-warn checks.
MoonDesk 4199/4200, MoonFish 4318/4319 Paiwork UI, and public video 5005 returned
HTTP 200 after cleanup. No product source or remote service configuration changed.

## 2026-11-10 - Automatic local build retention

User authorized hourly automatic pruning. Codex heartbeat `automation-2`, named
`旧构建自动清理`, is ACTIVE with failure-only notifications. It runs
`moon run /Users/kq/Workspace/lunanexa/scripts/maintain-local-builds.mbtx clean`.
This is a local Codex scheduler task: Codex must be running on this Mac. There
is no separate launchd daemon. No remote cluster cleanup is authorized here.

The historically named `prune-obsolete-moonfish-builds.mbtx` now reads all Moon/
Luna active pack pointers in the Desktop/home stores and top-level Moon/Luna
Git workspaces. Retain the active release plus two latest complete older
installed releases, using numeric three-part version order, not patch-number
subtraction. Metadata-only previously pruned directories are not rollbacks.
Unknown/prerelease versions and versions newer than current are untouched.
Running references and builds changed in the past 24 hours are additionally
protected. Active pointers are rechecked during removal. Canonical receipts,
manifests, uninstall notes and unknown/data directories remain untouched.

Cache cleanup now defers while compiler/build-tool processes are running and
rechecks immediately before deletion. Retains primary native build outputs,
LunaChip, model/experiment directories, tracked files, live references, and
everything modified within 24 hours. OS advisory lock prevents overlapping
maintenance and releases on exit/crash. New generated manifests live under
`~/Library/Logs/MoonSuite/build-retention/` and expire after 30 days. Earlier
manual cleanup evidence in `output/build-cleanup-20261110/` is retained. Less
than 20 GiB free after safe cleanup raises a failure for notification, rather
than deleting protected content. This cannot cap growth of ongoing builds or
other user data. A low-space alert still needs investigation.

Validation: standalone native deny-warn checks, scoped `moon info` and format
passed. Self-tests cover gapped/cross-major versions, no older versions, invalid
versions, real payload deletion, repeat runs, preserved receipt/user data,
changed active pointer, symlink rejection, compiler exclusion and overlapping
locks. A real clean took 4.59 seconds: after another workflow published 0.22.359,
it retained 359/358/357 and removed two obsolete 356 payloads (381096 KiB).
Cache cleaning deferred because live MoonBit/hardware compilation was detected.
No compiler, service, deployment or model was stopped or changed.

Schedule correction: user's latest request is once daily. `automation-2` now
runs every 24 hours, with the same retention, live-build protections and
failure-only notifications. Earlier hourly/half-day schedules are superseded.

## 2026-11-11 - Whole-course teaching and animation revision, round 3

User requested more reference collection and a complete teacher-style rehearsal,
not isolated page changes. Revisited original Distill attention diagrams, MLU
Explain neural-network/error diagrams and Jay Alammar's GPT-2 output animation.
TensorFlow Playground was read as a primary reference. Its browser page did not
load successfully, so no interactive inspection is claimed. Research scope and
design decisions are in `docs/AI_TEACHING_DESIGN_REFERENCES_20261110.md`.

All 43 content scenes now have explicit bilingual stage speech, causal motion
and a spoken bridge in `docs/ai-class-storyboard.json`. The build validates exact
scene/stage coverage. Examples include numerical attention weighting, jointly
changing training slope/residual/MSE, shifted next-token training pairs, cache
reuse through prefill/decode, actual GPU dot products, diffusion update feedback,
audio/transcript/field-table/software handoffs and concrete classification,
forecasting and route-planning examples. Original artwork remains locally owned.
Fuller background notes are collapsed. Current speech follows the current stage.

Playback uses finite requestAnimationFrame movement, writes, quantity growth,
path drawing and numerical updates. Pause/resume retains exact progress and
stops when hidden or unmounted. Rehearsal caught and fixed stale animated values
overwriting manual input, missing Pause labels after manual advance, internal
diagram overlaps, a route crossing obstacles and a symbolic 21-token drawing in
the 101-token/100-gap explanation. Counted examples now match their arithmetic.

Author rehearsal covered all 45 screens in Chinese and English (90 total),
including notes, every stage and bridges. All ten contact sheets were visually
reviewed. No desktop SVG text overflow or vertical canvas scroll remained.
This is author rehearsal, not a real audience trial or a two-hour timed class.
Full evidence is under `output/ai-course3-20261110/rehearsal/`. The index is
`output/ai-course3-20261110/REHEARSAL.md`. Official-site training screenshots also
produce `output/ai-course3-20261110/public-training.gif` (960x540, 3.10 seconds,
479206 bytes). Verified pause at progress .229 (w=.66/MSE=8.38), resume to
w=1.20/MSE=2.99, then another update to w=1.57/MSE=.85. Attention swap, sampling
and continuous batching also retain correct interactive state.

Validation passed: 64 documentation tests, minimal image context, moon info/fmt,
native deny-warn check and full native suite 1983/1983. All 41 original platform
chapters and both localizations were preserved. 56 tracked sources have zero
drift. Public .mbti interfaces are unchanged. Classroom assets total 398030 raw
bytes (+142219 from round 2), with lazy lecture data loading, finite animation,
no new dependencies, external assets, polling or backend inference cost.

Deployed image:
`moon/lunanexa-coursebook@sha256:e6e1151c9c718d8c193c4f940f30e0d7b729f800aca6c86ebcb438e0e43b9d79`.
All eleven assets match staged bytes through external :8443 and internal :443.
all supported /user/, /mana/ and /docs/ routes serve HTML. Official browser checks
covered classroom entry, attention/notes, diffusion, training, English cache and
390px layout with no console errors. Kept the official course tab, restored its
Chinese opening/default viewport, closed the temporary preview tab and stopped
the local preview server. This does not imply user acceptance or audience testing.

## 2026-11-11 - Beginner comprehension walkthrough, round 4

User requested a complete zero-prerequisite audience review: unexplained terms,
missing reasoning steps and diagrams/animations whose mechanism cannot be
followed. All 43 content scenes received new bilingual stage explanations and
bridges. `docs/AI_BEGINNER_WALKTHROUGH_20261111.md` records the specific gap and
correction for every page. It is now a tracked coursebook source. The storyboard
also owns optional bilingual title/lead/key/caption/stage-label overrides, which
the builder validates. The 19 chapters, 120-minute plan and original 41 platform
chapters plus Chinese localizations are preserved (semantic comparison passed).

Teaching changes include removing Token/context/harness/engine/GPU jargon from
the early three-layer figure. Explaining IDs and vectors before using them.
defining probabilities/sampling/temperature. Splitting attention multiplication
and entry-wise addition. Replacing anonymous x/y regression with quantity,
unit price and total. Labeling predictions, target points and the changing error
formula. Defining the app/tool/harness/agent sequence and all requested engineering
terms. Defining bit/byte/FP16/quantization/cache before storage arithmetic. Showing
prefill A/B/C cache reuse followed by appending D. Introducing three arrivals/two
gaps before 101/100. Defining slots/A1 and the decisive third batching round.
showing a diffusion cell's 0.60-0.20=0.40 update and decode separately. Using a
single protein chain. Labeling scientific axes and candidate-selection reasons.
and correcting the final diagram's hardware support versus response path.

Playback now plays only the current step and holds the result and explanation.
It never automatically advances steps. Future SVG groups are fully hidden.
Compute animations have mechanism-specific finite durations. Batching unfolds
over 8.4 seconds and retains the manual one-round button. Sampling now actually
selects on reaching the selection stage. Its cue follows the sampled result and
current probabilities. The next slide explicitly fixes blue as a teaching example
so a preceding gray/dark draw does not contradict the transition. Attention motion
calls computed weights proportions, instead of confusing them with learned
parameters. No introductory hardening or repeated exercise template was added.

Rehearsal: Chinese 45 screens and English 45 screens, 274 stage explanations,
notes and bridges. Ten contact sheets visually inspected. No recorded desktop
text overflow or canvas scroll. This remains author review, not a real audience
trial or two-hour timed delivery. Local whole-course screenshots/step text are
under `output/ai-course4-20261111/rehearsal/`. Final focused production checks are
in `public-checks.json` there. Final checks explicitly cover late sampling,
attention and diffusion corrections in addition to the complete walkthrough.

Official-site checks confirmed first-step playback still at step 1 after five
seconds. Temperature 2 changes bars to widths 189.09355/133.70933/77.19712 (sum
400), percentages and actual selected-token explanation agree. Swapping attention
weights gives [0.20,0.80]. Training moves w=.50 to1.20 with error10.50 to2.99,
then another step reaches1.57/.85. Both languages' new diffusion/grid cell and
English cache explanations were inspected. Book exit/re-entry works and captured
browser console errors are empty. Kept official tab2 at the Chinese opening,
closed preview tab11 and stopped local preview server50338. No viewport override
was applied in this round.

Validation: all 64 documentation tests and minimal image-context test pass.
moon info/fmt, native deny-warn check and full native suite1983/1983 pass. Public
.mbti files are unchanged. Source drift is0/57. Classroom assets total441062 raw
bytes (+43032 from round3). All eleven updated static files total986113 raw bytes
(+62393). No new dependency, external media, model calls or polling. Lecture data
remains lazy-loaded and animation stops on pause/hidden/unmount.

Published and verified image:
`moon/lunanexa-coursebook@sha256:936f7b2f8353ecaf3bd6aa88dfb5aa77e7dbac481152e5a089de871fa7e942d8`.
All eleven assets match staged bytes externally on:8443 and internally on:443.
supported /user/, /mana/, /docs/ routes serve HTML. Release, validation and byte
comparison logs are in `output/ai-course4-20261111/`. An actual production training
recording (69 captured frames over2665ms) is exported as `public-training.gif`
(960x540,4.31 seconds including holds,1059049 bytes).`public-diffusion.jpg` shows
the final diagram. These artifacts are evidence, not new website dependencies.

Rehearsal pitfalls: local server JS/CSS responses cache for300 seconds, so a
normal reload can retain an earlier same-version script during iterative editing.
Use a fresh asset version for releases and inspect final late changes on the
official origin. Do not infer runtime freshness from new JSON alone. Screenshot
bytes from this browser are JPEG even when a caller chooses a .png filename.
rename according to the actual encoding before ffmpeg contact-sheet decoding.
The final storyboard JSON is the editing source. Historical output helpers are
not prerequisites and should not be blindly rerun over later authoring changes.

## 2026-11-11: fifth classroom rehearsal and searchable directory

Completed the user's full-class teaching simulation request and subsequent
request for a listing page. Every one of 43 content scenes now has an individually
authored bilingual opening, three answered beginner questions (why, how, link),
a concrete demonstration and pause, and optional details to shorten if behind.
The authoritative new source is `docs/ai-class-rehearsal.json`. The builder copies
its teacher material separately from audience-facing stage explanations. The
129 questions are on-demand substitutes for explanations, not extra material to
read in full on top of the two-hour talk. Corrected probability provenance,
training versus language targets, attention weights versus learned parameters,
tool-description origin, workflow branching versus model-directed actions,
multi-agent contexts, cache causality, throughput versus individual wait,
diffusion training, and science feedback. Added actual parameter update arithmetic,
pretraining probability example, GPU operands, tool description, and cache labels.

`scripts/rehearse-ai-class.mbtx` estimates speech in both languages, reserves
demonstration/processing/questions/transitions, and rejects overfull segments.
The first pass found 18 overfull scenes. Revised repetitions and openings. Final
content checkpoints are 26,50,87,108,115 minutes, with break50–60 and questions
115–120. Normal CN210 units/minute and EN135 words/minute yield2920 seconds of
speech,692 seconds of margin,800 seconds of optional details. Slower CN180/EN115
and a separate six-extra-minute-question simulation recover at checkpoints using
declared optional cuts. These are author planning estimates, not a measured
two-hour class or evidence of learner understanding. Summary:
`docs/AI_CLASS_TEACHING_REHEARSAL_20261111.md`. Full page-by-page report:
`output/ai-course5-20261111/TEACHING_REHEARSAL.md`.

Added `?page=ai-course-map`: five topic groups,43 concept entries, bilingual/NFKC
keyword matching, exact book figure anchors, and exact presentation slide links.
The classroom Contents dialog uses the same outline, pauses animation, restores
focus on close, and can jump or exit to the matching book figure. AI chapters also
link back to the directory. It is not a forced opening slide. Counts are now61
bilingual book pages:19 teaching chapters+one directory+41 original platform pages.
All41 original pages and their Chinese overlays match the pre-round snapshot.

Browser verification walked all45 screens in both languages and expanded all129
questions per language. Evidence is `browser-teacher-walk.json` under the output
directory. Inspected changed training/pretraining/tool/cache/diffusion drawings.
tested CN/EN search, fullwidth RAG, no results, direct Read/Present, dialog Escape
and focus, and classroom exit to book. At390px the directory has43 rows and no
document horizontal overflow. Modal remains usable. Viewport override reset.
Fixed pale inherited text on the speaker-note paper and stale browser titles
after classroom navigation. Final static cache version is20261111-course5-3.

Checks:66/66 docs tests, minimal image-context check, moon fmt/info, native
deny-warn check, and1983/1983 full native tests pass. Public .mbti files unchanged.
Source drift0/58. Final evidence review time2026-11-11T05:18:50Z. Classroom assets
636060 raw bytes. All11 changed assets1196913 raw bytes, +210800 from round4.
Lecture JSON gzip size111943 bytes versus67764 previously (compression estimate.
not a claim that the current server sends gzip). No new dependency, external
search service, model calls, polling, or media assets. Deck remains lazy loaded.

Published and verified content-only image:
`moon/lunanexa-coursebook@sha256:4de93e823a06ca1ef6688301a79d7629d5d9ae2b61690f47b81408143a15431f`.
All11 assets match staged bytes externally on8443 and internally on443. Supported
/user/, /mana/, /docs/ return HTML. Official tab2 verified actual new directory,
teacher questions/pacing/contrast, training arithmetic, bilingual cache labels,
and directory-to-class-to-book navigation. Console errors empty. Kept it on the
Chinese directory. Closed preview tab12 and stopped local server48408. Official
proof screenshot: `output/ai-course5-20261111/public-course-directory.jpg`.

Pitfall: book deep links scroll on requestAnimationFrame with smooth behavior.
an immediate bounding-box read can precede the scroll. Observe the settled screen
before diagnosing broken anchors. The RAG second-figure anchor settles at132px
below the fixed header. Keep rehearsal/storyboard JSON authoritative. Historical
output authoring helpers overwrite later refinements if rerun blindly.

## 2026-11-14 - /lead 4K exhibition carousel

User-requested collage split and static display published at `/lead/` with a
port-preserving `/lead` redirect. Source and maintenance notes are in
`public-site/lead/README.md`. Source crops, ZIP and live 4K screenshot are in
`output/lead-20261114/`. Deterministic crop helper removes the door/fire gaps
and measurement labels without regenerating text or photographs.

Isolated `lunanexa/nexai-lead-display` Deployment, Service and IngressRoute use
the existing qualified homepage NGINX image, management node `ubuntu` (.173),
read-only static release `/home/HwHiAiUser/lead-display-20261114-r1/site`.
Receipt and complete manifest are in its parent directory. Homepage and GPU
services were not modified. Browser verified 3840×2160 and 375×812, all three
images, manual switches, pause/play and automatic 20-second advancement, no
horizontal overflow or console errors. Fullscreen control changes state.
Asset SHA256 matched external served bytes. Internal 443 HTML matched release.

Pitfall: Mac external 443 handshake fails while management-local 443 with
correct Host/SNI works. External acceptance and user link use :8443. Internal
users can omit the port. Keep redirects relative and assets relative so both
origins work. Do not overwrite existing routes or run the new-release-only
publisher twice. It deliberately refuses existing named resources.

### /lead r2 correction

User corrected playback to right → middle → left (03,02,01), each 15 seconds.
Updated HTML initial image/preload/accessible numbering and JS interval 15000.
versioned JS URL prevents an old cached timer. Published isolated static release
`/home/HwHiAiUser/lead-display-20261114-r2/site` with only the display Deployment
volume path changed. r1 content and `deployment-before.json` are retained for
rollback. Update helper: `scripts/update-lead-order.mbtx`.

### /lead r3 subtle width adjustment

User requested slight horizontal stretch. Applied centered `scaleX(1.03)` to
all slide images, height unchanged. Original order 03,02,01 and 15-second timer
retained. CSS URL versioned r3. Published isolated static release
`/home/HwHiAiUser/lead-display-20261114-r3/site`, with r2 and previous Deployment
saved for rollback. Browser at 3840×2160 verified matrix(1.03,0,0,1,0,0), all
images loaded, image bounds within viewport, no overflow or console errors.
Proof: `output/lead-20261114/lead-r3-live-4k.jpg`.

### /lead r4 width adjustment

User requested slightly wider again: `scaleX(1.05)` replaces 1.03. Height,
order and 15-second timer retained. Live static release is now
`/home/HwHiAiUser/lead-display-20261114-r4/site`. Previous r3 retained.
4K browser confirmed matrix(1.05,0,0,1,0,0), all images loaded and contained
painted image bounds within the viewport. Served CSS SHA256 matches source.
Proof: `output/lead-20261114/lead-r4-live-4k.jpg`.

## 2026-11-14 - Seven board photographs expanded into the course

Inspected the seven newest top-level Downloads images by modification time
(including nanoseconds), all seven full previews and all 28 native-resolution
quadrants. Sanitized local copies and selection hashes are recorded under
`output/ai-course-images-20261114/`. Originals are unchanged. Original filenames
contain web download query parameters: do not commit, publish or repeat them.
No photographs are shipped in the website.

The explicit reading order is download rank **7 → 6 → 5 → 4 → 3 → 2 → 1**.
Seven bilingual `ai-board-*` chapters expand 186 identifiable board entries
across 47 sections. The atomic crosswalk is
`docs/AI_WHITEBOARD_COVERAGE_20261114.md` and
`docs/ai-whiteboard-coverage.json`. Authoring lives in `docs/ai-whiteboard/`.
Six literal readings remain explicitly unresolved: Opus version, ecosystem
parenthesis, NPC abbreviation, Kimi number, DeepSeek comments and small
Context/Harness wording. Two asynchronous transcription questions were sent.
no response had arrived at handoff. Concepts are explained, but do not claim
confirmed verbatim transcription or zero unresolved handwriting.

Build with `moon run scripts/build-ai-whiteboard.mbtx`, then run
`scripts/sync-ai-coursebook.mbtx` with the actual review timestamp. The original
19 AI chapters, 41 platform chapters and 120-minute/43-content-slide deck are
structurally unchanged in both languages. Board expansions are additional
reading, not an assertion that all extra material fits into the two-hour talk.
The directory now searches 90 concepts, including group names, with correct
reading anchors and reading-only actions for expansion sections. Filtered
right-hand navigation follows the filtered groups. The class directory can
also open these reading sections and exit presentation correctly.

`docs-site/whiteboard-studio.js` adds nine worked SVG mechanisms, used among
25 figures in the seven chapters. Inputs change computed results: ReLU,
negative log probability, baseline/advantage, fixed-budget scaling, multi-GPU
communication, top-2 expert routing, signed INT4 clipping, task evaluation and
model/harness comparisons. Synthetic examples and measured model specifications
are distinguished. Primary references are available in collapsible source lists.
Raw static assets total 1,381,903 bytes, +184,990 over the before snapshot.
the new module is 12,371 bytes and adds no external media or network calls.

Validated 68 documentation tests, minimal image context, 0/70 source drift,
`moon info`, `moon fmt`, warning-free native check, and 1983/1983 native tests.
Both languages were walked through all seven chapters and all figures to their
final stages. No chapter errors, horizontal page overflow or new SVG text
outside its frame. Live directory-to-MoE interaction, English navigation,
90-concept total, group-name search, filtered TOC and 390px directory were
verified. Preview tab and local server were closed. Official tab 2 remains on
the complete Chinese directory. Proof and browser walk JSON are in the output
directory, including `public-moe.jpg` and `public-board-directory.jpg`.

Final content-only image:
`moon/lunanexa-coursebook@sha256:e1ba1d4087be3639f03817535d0e700db2aab0791d29a65bd759588ccb440201`.
Release helper and rollback snapshot are under
`output/ai-course-images-20261114-r2/` locally and
`/home/HwHiAiUser/ai-course-images-20261114-r2/` on management. All 12 assets
matched exact published bytes on external 8443 and management-local 443.
`/user/`, `/mana/` and `/docs/` returned HTML on both routes. Only the docs
Deployment image changed. No commit was made. Unrelated dirty work is retained.

Pitfalls: some existing studio objects have no `kind`. Integration must use
`studio?.kind?.startsWith(...)`. Missing the second optional check breaks
chapters at their first such figure. Version changed JS URLs on every preview
iteration because a reload can reuse a 300-second cached asset. The final
lecture/app cache key is `20261114-board3`, whiteboard module `board2`, and
lecture CSS `board1`. Browser viewport overrides apply to the selected tab.
read the actual rendered width before asserting a mobile check. Smooth anchor
scrolls need a settled observation before screenshot assessment. A global
`git diff --check` still reports pre-existing whitespace in user AGENTS.md.
the changed documentation/runtime/build paths pass the scoped check.

## 2026-11-14 - Board material now drives the main curriculum

User rejected the separate expansion route and asked for the photograph content
to be integrated into the chapters as the main material. This supersedes the
previous section's optional-reading design and its unchanged-43-slide claim.

All 186 identifiable entries now form 47 primary sections inside 24 normal AI
chapters. They occupy 33 of 46 content scenes and 78 of 105 content minutes.
13 supporting scenes occupy 27 minutes. Break is still 50–60, questions
115–120, giving 48 total screens and 120 minutes. The book has 66 bilingual
pages: 24 AI chapters, a 60-concept directory and the same 41 platform pages.
The seven `ai-board-*` pages and `ai-board-notes` navigation were removed.
Legacy page URLs, including the 47 heading anchors, route to the matching
normal chapter. Six uncertain handwritten readings remain explicitly open.

Authoritative sequence and ownership: `docs/ai-integrated-course.json`.
New questions, demonstrations, short narration, titles and all causal bridges:
`docs/ai-integrated-teaching.json`. Full primary prose remains in
`docs/ai-whiteboard/`. It is rendered as ordinary book text and expanded primary
detail in the teacher panel, not hidden as optional background. The crosswalk
now links every board entry to both its chapter and actual main-class scene.
Related directory concepts can share a scene via `slide_id`. Never pass the
section ID blindly to the presentation controller.

Build: `moon run scripts/build-ai-whiteboard.mbtx`, then
`moon run scripts/sync-ai-coursebook.mbtx ACTUAL_RFC3339_TIME`.
The former safely orchestrates the support-art builder and
`scripts/integrate-ai-course.mbtx`. `scripts/build-ai-lecture.mbtx` now writes
only `output/ai-course-authoring/base.json`. It must not overwrite the final
integrated deck. The obsolete `docs/ai-whiteboard-outline.json` was removed.
The sync rebuilds the AI route while preserving the 41 platform objects and
their Chinese overlays exactly. Existing source guides now identify the
older 43-scene material as historical supporting artwork.

Teaching corrections include an article-specific prompt illustration, actual
17×23 checking for inference-time compute, explicit meaning of natural log in
the probability/loss example, a consistent fare/a/b reference, and a break
handoff into corpora/training instead of directly into a GPU picture. No new
external media, model requests, polling, runtime or infrastructure coupling.

Checks: 68 documentation tests. Native info/fmt/check and 1983/1983 tests.
minimal image-context check. 0/73 source drift. Scoped whitespace check.
Walked all 48 class screens in each language, advancing all 46 diagrams through
their final steps. No canvas overflow or SVG text outside its frame. Primary
teacher detail visibly expanded on all 33 primary scenes. Walked all 24 book
chapters in both languages (120 section headings, 92 diagram instances), no
load failures, duplicate main-content IDs or page overflow. Tested seven old
deep links, the shared-scene Qwen directory link, changed MoE routing and a
390px directory. Official tab 2 remains on the full Chinese directory. Preview
tab 3 and local server were closed.

`output/ai-course-integrated-20261114/timing.json` estimates per-stage spoken
narration plus causal bridges at 220 Chinese characters/min or 150 English
words/min. All 46 fit their speech/transition budget, with separate demo and
processing allowances. Full book prose, teacher detail and all 138 prepared
student questions are not recited verbatim. This is not an audience trial.
Raw twelve-asset total: 1,982,294 bytes, +600,391 from the previous release.
content archive ~407 KiB. This archive size is not an HTTP compression claim.
Only current-chapter figures are instantiated. Presentation data loads on demand.

Published image:
`moon/lunanexa-coursebook@sha256:20bb99b80b2dc7d8aae049613f51f182515a18ba42a2a255ee5e7f8b949da588`.
Release helper, snapshots, walks, timing and proofs are under
`output/ai-course-integrated-20261114/`. Management release/rollback directory
is `/home/HwHiAiUser/ai-course-integrated-20261114/`. All 12 assets matched exact
bytes externally on 8443 and internally on 443. All three supported portals
served HTML. Changed only the docs Deployment image. Official browser verified
the 60-concept directory, integrated MoE scene 38/48 at 100–103 minutes, Chinese
and English chapter titles, and old quantization link migration into chapter 14.
Proof: `public-main-class.jpg` and `public-integrated-directory.jpg`.

Pitfalls: a book heading and an unchanged-art figure may share the same ID.
book rendering drops the figure ID when a preceding heading owns it. Primary
section IDs differ from shared scene IDs. Chinese presentation language toggle
is labelled `中文`, not `简体中文`. CUA role locators do not support a heading
`level` option, so use a known h1 locator. Allow normal page loading and smooth
anchor scrolling to settle before assessing a migrated live URL. Runtime cache
keys: lecture `20261114-integrated2`, app `20261114-integrated1`.

## 2026-11-16 - Complete speaking manuscripts for every class screen

The existing 48-screen main class now has a complete Chinese manuscript for
every screen, including the break and discussion. Four sources in
`docs/ai-speaking/` supply openings, 149 animation-stage actions and actual
spoken paragraphs, closings and conditional discussion guidance. The core
spoken text contains 15,084 characters, excluding conditional guidance.
No separate curriculum was added. All 66 existing bilingual book page objects,
the 46 content scenes, visuals, ordering and durations remain structurally
unchanged. The seven-photo, 47-section, 186-entry mapping remains primary.
The existing six uncertain handwriting readings remain unresolved.

The Chinese **讲稿** panel displays the current page's manuscript. Each
**演示这一步** button resets the example's default values before selecting the
stage, so the numerical script matches the diagram after experimenting.
Existing teaching detail and answered questions live in expandable preparation
reference. English keeps its prior teaching notes and a clearly named link
to the complete Chinese manuscript. There is no new full English verbatim copy.
The book's **逐页讲稿** link opens `/docs/ai-speaker-script.html`: a 48-item
directory with deep links to actual class scenes, print CSS and Markdown
download. Editable local copy: `docs/AI_PAGE_SPEAKER_SCRIPT_20261116.md`.
This release adds web manuscripts, not an exported PPTX or PDF file.

Build `scripts/build-ai-whiteboard.mbtx` now runs the base builder, integrated
curriculum builder, then `scripts/build-ai-speaker.mbtx`. The last step checks
all 48 page IDs, all stage counts and the total 120-minute route, emits the
HTML/Markdown and `docs/ai-speaking-audit.json`, and budgets time for the fuller
narration. All content pages fit at an assumed 220 Chinese characters/minute,
with separate control, observation, question and transition time. Speech may
accompany animation. It is not double charged as silent demo time. This is an
estimate, not a live audience trial. The print stylesheet starts each slide's
script on a fresh page and also has an introductory page. 48 slide scripts
does not imply exactly 48 physical printed pages.

Validation: 70 documentation tests. One opt-in headless browser integration
test walks all 48 screens and drives all 149 manuscript action buttons, checks
MoE defaults restore after selecting B, English notes, all directory links,
actual Markdown download bytes, print media visibility and 390px reading.
It passed on localhost and on the supported public `/docs/` deployment.
Native phase gate: info/fmt/check and 1983/1983 tests passed. Minimal image
context test passed. 0/81 source drift. Kimi K3's 2.8T and the Qwen3.6 model
card's 35B total/3B activated example were rechecked against their primary
report/card. Notes and screenshots are under
`output/ai-course-speaker-20261116/`.`browser-walk.json` records the checked
origin. Browser uses an isolated headless profile, not a personal browser.

Published final image:
`moon/lunanexa-coursebook@sha256:68268293ae13b2f1e33764b4aae1c87d7328e4d2457e67d3d495b729b8584445`.
Release helper is `output/ai-course-speaker-20261116/release.mbtx`. Final remote
release/rollback directory is `/home/HwHiAiUser/ai-course-speaker-20261116-r2/`.
Only the docs Deployment image changed. Runtime now includes 16 files.
the four new files are the manuscript HTML/Markdown and its CSS/JS. All 16
match exact published bytes externally on 8443 and internally on 443, and
`/user/`, `/mana/`, `/docs/` still serve HTML. Raw static total: 2,233,256 bytes,
+250,962 bytes from the prior release. Manuscript HTML/Markdown load only
when opened, and the enriched lecture JSON still loads on demand. No new
external runtime, network library, polling or model request.

Cache keys: app/lecture JS `20261116-script1`, lecture CSS
`20261116-script2`, standalone print CSS/JS `20261116-script1`.
Pitfalls: route scene IDs differ from some concept IDs. Always bind speaking
pages by actual flattened scene ID. Gray stage directions are not spoken.
Do not restore the old outline in place of the full Chinese manuscript.
The task-owned localhost server on port 4396 was stopped after final public
verification. No shared browser or other development server was changed.

## 2026-11-17 - Manual local build cleanup

- User requested another Mac-only MoonSuite/LunaNexa compiled-artifact cleanup.
  Existing maintenance removed 33 stale generated build/cache directories
  (2,570,776 KiB). Found an additional gap: old local deployment staging
  `tmp/<stage>/*browser-dist*` bundles were outside its candidate scan.
- Added only these generated staging bundle directories to the existing
  cache helper. All existing tracked-file, open/running reference, compiler
  exclusion and 24-hour protection checks still apply. Staging sources,
  receipts, OCI evidence and other adjacent files remain untouched.
- Reviewed a report containing 21 eligible old browser bundles, then ran the
  same maintenance entry to remove them (472,364 KiB). Total 54 directories,
  3,043,140 KiB (~2.90 GiB) released. Final available ~8.04 GiB. The entry's
  exit 1 reflects the existing <20 GiB free-space alert after safe deletion.
- Current plus two complete rollback installations, primary native outputs,
  recent/running builds, models, learning runs, hardware evidence and user
  data retained. MoonRobo `target/learning` is experiment data, not a Cargo
  build tree. Never delete `target` based on its name. No remote operation,
  .191 test/reboot or service stop was performed.
- Compiler exclusion self-test, scoped formatting and actual eligible-path
  report passed. Evidence and both manifests are linked in
  `~/Library/Logs/MoonSuite/build-retention/manual-cleanup-20261117.json`.

## 2026-11-17 - Deeper unused-artifact cleanup

- User explicitly requested wider inspection while preserving live services,
  models, user data and rollback releases. Read-only inventory found real
  MoonFish raw/normalized datasets and exports (~43 GiB in home-suite state),
  LunaChip hardware/experiment workspace (~52 GiB), MoonRobo learning data
  (~15 GiB), and a stopped LunaChip Colima VM (~19 GiB). All were preserved.
  Never treat a directory named `target`, `objects`, `artifacts`, or a stopped
  VM as disposable solely from its name. No VM was started or deleted.
- Cleared npm `_cacache` downloads using vendor npm CLI (its source maps
  flatOptions.cache to `_cacache`.`_npx` retained), pip HTTP/wheel downloads,
  and pnpm's unreferenced package store using vendor non-force prune. Installed
  environments, project node_modules and tool binaries were retained.
- Root cause of a remaining cleanup gap: archived Git repositories under
  `~/moonsuite/development` were outside the main Workspace scan. Existing
  cache helper now discovers those checkouts to depth 5 and applies the same
  protections, retaining primary native builds. Report-reviewed 65 old test,
  check and JS/wasm caches removed (du total ~7.25 GiB. Shared blocks overlap).
- One-time `scripts/clean-extra-build-artifacts.mbtx` removed 80 old Homebrew
  download archives and 84 file-format-checked Verilator .o/.a files. Retained
  executables, generated source, simulation TSV/VCD output, logs and receipts.
  Uses the same OS maintenance lock, compiler exclusion, open-file and 24-hour
  age checks. This one-time helper was not added to the daily schedule.
- Final free space 16.27 GiB, net ~8.24 GiB gain from this pass's 8.03 GiB
  baseline. Do not sum `du` deletion totals as physical recovery on APFS:
  cloned/shared data means the `df` gain is smaller. Still below the existing
  20 GiB alert threshold. Main helper exit 1 was that alert, not a delete error.
- Compiler exclusion self-test, candidate review, actual runs and scoped
  formatting passed. No running service stopped, no remote operation or .191
  test/reboot. Evidence, retained categories and both deletion manifests:
  `~/Library/Logs/MoonSuite/build-retention/deep-cleanup-20261117.json`.

## 2026-11-17 - Stopped LunaChip VM retained after offline audit

- User conditionally authorized deletion only if the stopped validation VM
  held unused rebuildable artifacts. Inspected both raw disks offline using
  Sleuth Kit. Did not boot, mount, mutate or delete the VM. Final Colima state
  remains Stopped. No cluster or running-service operation was performed.
- The separate Docker data disk has 458 volume entries and 5,326 regular files
  under volume data, including 42 VCD traces, proof logs, source HDL, status
  databases and solver models. These are protected experiment results. Do not
  infer a stopped VM or anonymous Docker volume is disposable build cache.
- No complete byte comparison with retained host archives establishes these
  results are redundant. LunaChip requires that comparison before deleting
  redundant evidence copies, including failed runs. VM therefore retained
  intact (~18.90 GiB allocated). Do not add it to automatic build cleanup.
- Homebrew Sleuth Kit was installed with dependencies for read-only ext4
  inspection. Old kegs retained and auto cleanup disabled. This cost roughly
  0.6 GiB. Final measured free space about 17.5 GiB. Below the 20 GiB target, with
  no VM space reclaimed. Full decision, example trace hash and private file
  inventories: `output/vm-audit-20261117/REPORT.md`.
- Follow-up role check: creation record explicitly disables host mounts. VM
  is the local pinned Yosys/SBY/Bitwuzla/Verilator toolbox, distinct from the
  separate workstation Vivado build guest. Found one exact host copy of the
  sampled trace at `lunachip/artifacts/prx100-layer-20261018/work/formal-run-a2/output/result/engine_0/trace.vcd`.
  This proves partial duplication, not that every guest result is backed up.
  Current offline-gate recipes still reference the local Docker context.

## 2026-11-25 - Repair build-cleanup starvation and missed script caches

Manual follow-up authorized by the user's request to actually remove unused
MoonSuite/LunaNexa builds. Daily cleanup was incorrectly classifying the
long-running `moon run .../p1s-ftp-tunnel-proxy.mbtx` wrapper as compilation.
Its direct moonrun child had already been serving for hours. The detector now
uses PID/PPID relationships: only a `moon run` wrapper with a direct moonrun
child is exempt. Real moonc/clang/build tools and not-yet-running script
wrappers still defer cache deletion. Active runtime cache paths remain fenced
by current process arguments/open-file checks. The printer proxy stayed at
PIDs90985/90988. Short actual servo-probe builds caused some safe deferrals.
no robot/proxy processes were stopped to clean up.

Extended the existing helper's scan to conventional targets in Moon/Luna
temporary compile copies, MoonSuite tools, and nested diagnostic `.mbtx`
build caches in output/outputs/benchmarks. Nested script caches require their
matching source to remain present. Primary Workspace native builds, models,
results, receipts, live references, tracked files and all builds changed in
24h remain protected. Temporary compile copies' native targets are secondary
outputs, not primary installed/runtime builds. Installed-pack retention is
unchanged: current plus two complete rollbacks. Available older payloads had
already been pruned. No broad removal of product data or release bundles.

Used only `maintain-local-builds.mbtx` for real deletion. Multiple passes safely
deferred when actual compilation started, then resumed on subsequent runs.
Measured available space rose from364688KiB to7493724KiB (net~6.80GiB), about
7.15GiB remaining. Successful removals still return exit1 because free space
is below the existing20GiB alert threshold. This is not a compiler failure.
Evidence manifests in `~/Library/Logs/MoonSuite/build-retention/`:
`20261124T171145Z-clean.json`, `20261124T171456Z-clean.json`,
`20261124T171804Z-clean.json`, `20261124T171926Z-clean.json`,
`20261124T172252Z-clean.json` (UTC filenames. Nov25 China date).

Validation: complete maintenance self-tests passed (overlap lock, retention,
provenance/pointer changes, symlink/repeat removal, running-wrapper vs real
compiler regression). Changed standalone scripts passed native deny-warn
checks and format, plus diff whitespace checks. No product package interface
or deployment changed. `scripts/report-build-space.mbtx` is a read-only size
and manifest summary helper. No remote cluster, .191, VM, model or user-data
cleanup. Largest remaining MoonSuite allocations include financial objects
and query-service objects. These are not old installed build versions and
were retained.
Final report `20261124T172350Z-report.json` found zero eligible candidates:
112 caches retained as recent and3 retained as running. Printer proxy PIDs
unchanged. Final free7491940KiB (~7.14GiB). Daily maintenance uses the corrected
helper automatically. Schedule and deletion protections unchanged.

## 2026-11-25 - Second disk audit: historical targets and scratch builds

User asked for a deeper unused-build cleanup after only7.1GiB remained.
Found historical --target-dir outputs under Documents/Codex/Oct17 push and
Oct6 integration, MoonFort Nov6/7 scratch copies, nested UI build targets and
Homebrew download archives. Extended discovery using compiler .moon_db
markers plus standard backend target names. Preserved surrounding sources,
receipts, approvals, reports, SDKs, .git and installed release payloads.
Inherited Git worktree checks protect tracked files inside nested targets.

Ordinary `clean` still defers during real builds. Added manual
`maintain-local-builds.mbtx clean-archives`: a fixed-root, backend-only
operation that rechecks whole-root process/open-file references and24h age
before deleting. This allowed removal of independent old targets while main
workspace builds continued. Both modes share the OS maintenance mutex.
Native .exe runtime children now distinguish long-running `moon run` services
(e.g. neck_camera) from compilation, as moonrun children already do. Read-only
`report` can inventory during compilation. Extra-artifact cleanup reuses this
detector and retains installed Homebrew kegs. It removed24 old download files.

LunaChip requires special care: scripts/_build contained copied dependency
source and formatting snapshots, not only generated files. Audited all file
types and only manually removed standard generated script backend targets
whose original script remains present. Kept format/.mooncakes/metadata and
the generated-test cache needing review. Source inventories before/after:
34590 .mbt,186 .mbtx,2739 .md files. Primary LunaChip _build remained
1323256KiB exactly. Sealed evidence/artifacts untouched. This root is excluded
from automatic `clean`. No LunaChip build, check, test or simulation was run
locally. No VM or .191 operation occurred.

Removed13570876KiB allocated across six successful passes (~12.94GiB).
Measured free space rose7491036→18080532KiB (~7.14→17.24GiB), net10.10GiB.
Do not equate summed du allocations with physical recovery under APFS and
concurrent writes. Final report20261124T175745Z-report.json: zero candidates,
127 recent and3 running caches retained. Normal maintenance still exits1
solely because free space is below20GiB. Runtime apps retain PIDs3884/3888
and16094/53676. Their supported HTTP pages return200. Printer proxy and
camera processes also retained their PIDs. Current+two rollback releases,
models and user data remain. Schedule unchanged.

Important remaining protected allocations include54.6GiB financial/runtime
state,32.6GiB LunaChip artifacts,29.9GiB Codex state/tools,15.8GiB Ollama
models and13.8GiB workspace backups. Even .cache/moonfish-linux-build/src
contains~747MiB of book data, so never delete that cache wholesale.
Canonical details/manifests/checks:
`output/build-cleanup-20261125/second-pass.json`.
Scoped native deny-warn checks, formatting, diff whitespace and maintenance
self-tests passed. No product package interface or deployment changed.

## 2026-11-25 - Persistent MoonFish/hardware storage audit (manual migration)

User explicitly authorized auditing MoonFish exports/query stores and hardware
experiment archives, compacting duplicates/rebuildables, and retaining durable
records on NAS. This is separate from daily build retention. Do not expand that
automation into deleting application state. Codex history, model weights, live
services, current/two rollback payloads, the build VM and .191 are out of scope.

Initial SHA256 inventory:281936 files, including17545 home-suite exports,
15759 desktop-profile exports,10970 query objects,64 snapshots,10813 research
dataset artifacts and226784 hardware files. Same-content groups total20076370052
extra logical bytes. This is not a claim of physical recovery under APFS.
Both real export profiles still register their saved files. These are durable
research outputs, not disposable temporary build files. Query captures retain
historical source evidence and cannot safely be recreated from today's upstream.

Existing `/Volumes/wework` and `/Volumes/wework-1` mounts are deliberately
read-only. Reused the existing authenticated SMB session to mount the same
DataManager@192.168.0.52/wework share writable at
`/Users/kq/.moonsuite/nas-archive`, leaving service mounts unchanged. Manual
mount helper:`scripts/mount-persistent-nas.mbtx`. It does not print credentials.
Archive root:`/Volumes/wework/moonsuite-persistent/mac-kq/20261125/`.
Keep NAS mounts out of local disk totals (use `du -x` when surveying a parent).

Important archive pitfall:macOS/libarchive tar handling consumed existing
AppleDouble `._*` files during packing/restoring despite copyfile/mac-metadata
flags. Complete extracted-directory comparisons caught this before any affected
source removal. Tested an actual163-byte sidecar:InfoZIP zip/unzip preserves it
exactly. Use that round-trip for subsequent archives. Sealed source directories
are readonly, so after full verification only the redundant local directories
need owner-write added for unlinking. Original modes remain in archive. Additional
recursive Mac xattr hex and permission/flag listings are retained on NAS.

Hardware archives are preserved whole, including unsuccessful proofs and
regenerable material embedded in sealed evidence. Each NAS archive is extracted
locally and compared completely with `diff -qr`, SHA256 hashed, checked against
unchanged source metadata/live references, and receipted before local removal.
The first verified archive uses tar.gz. Subsequent archives use ZIP. Recovery
locations are recorded individually, not inferred from a common extension.
Use each receipt's archive to restore its original directory when historical
drivers require that path. Do not compile inside restored sealed archives.

MoonFish export readers reject symbolic links and nlink>1 for some registered
files. Keep those paths as independent files. Identical old exports can share
APFS extents through verified clones, not hardlinks. Complete export/research
archives provide durable NAS copies while active local working files retain
normal reader semantics. 17980 registered export files were compacted this way.

The completed query strategy does NOT introduce live NAS aliases. Slow SMB
plaintext transfer was stopped before its replacement phase. Instead complete
raw, normalized and snapshot ZIPs were written directly to NAS, fully extracted
locally and byte-compared. A conservative reference graph roots all metadata,
all materialized snapshots and all three Paiwork profiles, then follows object
references transitively. Of10970 content-addressed object IDs,3934 were rooted
and7036 unreferenced (19969969656 logical bytes). There were no exact duplicate
query payloads. `scripts/audit-query-references.mbtx --clean` additionally keeps
recent/changed files, guards reference-root versions throughout cleanup, verifies
the NAS archive checksums, and records archive member recovery paths before each
local unlink. All referenced objects and all64 materialized snapshots remain
local. Unique historical bytes remain in verified NAS archives. Do not rerun
the earlier plaintext-copy/alias branch of the migration worker as this task's
final policy. Final counts and retained exceptions are in summary.json.

New application output still needs a future explicit persistence pass. No new
state-GC schedule, automatic output redirection or product deployment here.

Operational pitfall: async fs.write_file(append=true) still defaults to truncating
create mode. Use create_mode=OpenOrCreate for JSONL append. Individual hardware
receipts were complete. Finalization rebuilds aggregate indexes from them rather
than trusting the early truncated aggregate. Archive verification is already
recorded before each removal. Finalization reconciles those durable receipts
without needlessly rereading all sealed archives again.

Evidence and in-progress/final receipts:
`output/persistent-audit-20261125/`. Checksum inventory/duplicate report also
copied byte-for-byte to NAS. Service baseline captures three saved-query pages
and both MoonDesk/Paiwork profiles with unchanged PIDs before migration.

Completed pass:288 hardware directory archives verified before local removal
(33917668KiB allocated locally);166 small top-level receipt/transport/script
files retained in place and backed up separately. Query cleanup removed5566
unreferenced cold objects (14790082424 logical bytes), retained1470 recent or
changed unreferenced objects and3934 referenced objects. All64 snapshots remain
local. 17980 export clones account for2309204928 logical duplicate bytes while
retaining independent nlink1 inodes. Net free space is about59.4GiB (consult the
final summary for the exact sample. Concurrent builds can change it).

Acceptance:three persisted query-result pages are byte-identical to the baseline,
both profile download APIs return the original SHA256, all five app/service URLs
return HTTP200, and original service PIDs remain alive. A cache-only public query
also reads its expected normalized object with a true cache hit in15ms, with no
upstream acquisition. Protected main LunaChip `_build` remains1323256KiB and
Ollama models16600544KiB. Full audit/acceptance evidence is copied to the NAS
archive's `audit-evidence/`.`lunachip/manifest.json` and
`docs/evidence/storage-migration-20261125.json` provide recovery mappings.

NAS enumeration pitfall:the async fs host returned EOVERFLOW (`Result too large`)
for the abandoned SMB plaintext staging directory. Use macOS find for bounded
namespace validation there. The complete verified query ZIPs are authoritative.
the partial plaintext transfer was never activated as a service mount.
Final sealing removed that task-owned partial transfer after namespace/size
validation. Cache-only acceptance and complete recovery/audit manifests are
mirrored on NAS and their summary/manifest copies compare equal. The temporary
writable archive mount was unmounted after completion. The existing readonly
`/Volumes/wework` mounts remain available. Remount through the dedicated helper
for a future explicitly authorized persistence pass.

## GLM pair recovery - 2026-11-25

User requested restoring the existing GLM service on .178/.179 and one actual
inference. The normal management SSH alias's old32122 jump closes connections.
the existing HwHiAiUser@106.39.18.146:32123 route works. Do not reopen public SSH
mappings or weaken host-key checks to work around this. Both original TensorFold
user units were loaded/inactive, not missing.

Root cause of blocked UI startup: the Kubernetes API's live endpoint is now
192.168.2.173:6443, but lunanexa-reservation-host-api-egress still allowed only
the old192.168.2.175:6443 after service NAT. Model-pool reads timed out. Existing
zero-replica Qwen bindings stayed Unknown, correctly retaining capacity and
blocking the GLM pair. Do not bypass ownership or force those records to Stopped.
Correct the controller's API connectivity first. A guarded JSON patch replaced
only that endpoint /32. TCP6443, the API service-IP rule, selectors and all other
fields are unchanged. Reconciliation then observed Qwen on177 Running and the
zero-replica legacy bindings Stopped, without scaling/restarting them or the
controller. Model-pool GET recovered from a12-second diagnostic timeout to488ms.

The first UI Start was rejected before the fix. The second, after ownership
reconciliation, was accepted through the same service-company-text lifecycle.
Head start20:18:59 CST, serving20:20:21, runtime-reported load81.9s. Both original
rank units are active. Model discovery confirms524288 context tokens and aliases
glm-5.3 / glm-5.3.flash. No model files, precision, context, reserve or runtime
arguments were changed. No new concurrency limit, key, grant or model deployment.

One authenticated native-runtime request returned HTTP200 in1.145666s with
finish_reason=stop and {"product":391,"status":"GLM_OK"} for17×23. This proves
real pair inference. It does not claim personal-portal/API-key end-to-end or long
context/performance acceptance. Private before/after policy, controller metadata,
model discovery and response evidence are in output/glm-recovery-20261125/.
scripts/inspect-glm-recovery.mbtx supports bounded read-only inspection,
--metadata-only, the scoped --repair-api-egress and --infer. It never prints
existing operator/backend credentials. No .176/.177 workload, VM or .191 change.

## 2026-11-29 · Suite MoonBit 1.0 RC1 migration

See [scope, qualification and release limits](docs/MOONBIT_1_SUITE_MIGRATION_20261129.md).
The SDK is RC1, not final 1.0.0. Default checks miss native CLI and JS-only
entrypoints. Qualify both explicitly. Check actual test counts, not only exit
status: an existing empty package can exit zero with zero selected tests.
Preserve HTTP header normalization, bounded JSON depth and cancellation cleanup.
Do not unpack a source copy containing moon.pkg under another module's output:
the module planner discovers it. Private source-comparison copies live outside
the workspace. Keep pre-existing finance/hardware/prototype work out of bulk staging.

## Company verification dispatch recovery - 2026-12-03

Company creation commits the company, default project and active membership
before writing the optional verification outbox record. A missing record
after a failed outbox write can be recovered with the selected company's
scoped retry. Keep GET polling read-only and use the retry after registration
has committed. Existing provider records and completed or manual reviews
return the current status without dispatching a second request.

The PostgreSQL worker pool opens lazily. The failure fixture reads a snapshot
before closing its database handle so the subsequent write reaches a closed
pool. Closing only the original startup connection does not exercise that
failure path.

## Application readiness - 2026-12-03

Application readiness belongs to each published client. Any-ready is sufficient
for onboarding to enter Applications, but it does not end observations for
other visible applications with a workspace and contract. A fresh client
projection may report readiness before the cached company model projection.
Recheck the current source while that discrepancy blocks the launch, including
when the first model read succeeds but still reports the model offline.

## Paid bare-machine credentials - 2026-12-03

The reconciler writes the paid order's exact exclusive-lease reference into the
order store. It does not create a portal lease request. Both customer credential
routes must recognize that active order binding in the selected company before
applying the existing broker checks. Keep the original portal-approval path and
preserve its historical projections.

## Fixed company model replacement - 2026-12-07

The fixed company service owns the nodes even when its legacy runtime is
stopped. Use the company service's rollout action and the normal signed
assignment path for a replacement. Verify generation on the exact observed
candidate instance before changing the company's MaaS route. An API key retains
its explicit model allowlist through the switch. Use a company-scoped Qwen key
for public proof and keep the secret out of the evidence.

On a Spark, the earlier Qwen 4 auto context plus resident Engram allocation
exhausted unified memory and cut off SSH. The ARM64 serving profile caps
context, concurrency and container memory and uses the upstream disk Engram
option. A legacy model copy can seed only matching files into the materializer's
partial revision. Its own verification writes the ready marker.

The registry PVC uses the management root filesystem. Check both the OCI
manifest layer media types and total compressed bytes before uploading a large
runtime. A Docker archive imported with ctr can become a plain tar layer
manifest. A 25.1 GiB upload caused management DiskPressure and evictions.
Preserve the candidate archive off-root, use compressed registry pushes, and
allow the kubelet condition to clear after its five-minute transition period.
On management, the 5% hard eviction threshold has a 10% minimum reclaim,
so the pressure clears at 15% available after the transition period. Check
both fields in kubelet configz and budget enough headroom for the retry.

Encode the rollout response candidate as a single object or null. Standalone
MoonBit Option serialization adds an array wrapper that the browser's derived
record decoder rejects for a populated field. A company assignment generation
must exceed the target node's observed generation. Reconciliation reissues the
same stale assignment ID with a newer signed generation. Keep the node's
persisted generation and resource ownership intact.

With a production node override, verify that the artifact cache directory has
the same absolute path inside the agent and on the host. Kubernetes renders a
hostPath from the materialized artifact path. Mounting the old private agent
state directory over `/var/lib/lunanexa` also shadows `models`, so neither a
host-side cache seed nor a Pod's hostPath may see the agent's downloaded model.
The `.178` agent has the separate same-path cache mount now. Its state path
stays on the original volume.

An ARM64 node image can pass heartbeats and artifact downloads while the
Kubernetes lifecycle client fails before HTTPS. `ldd` on the agent misses its
runtime-loaded `libssl.so.3`. The production image mixed OpenSSL requiring
`GLIBC_2.38` with GLIBC 2.35. Package the same-build-host TLS dependencies and
libc together, then qualify the loader and OpenSSL as UID 65532 in the final
image. The agent and controller still verify the Kubernetes CA.

Kubernetes returns extended resources such as `nvidia.com/gpu` as string
quantities. Emit the canonical string in both requests and limits before
stamping the intent. A numerically equivalent JSON number fails the strict
readback comparison and the supervisor safely stops the affected Pod.

For the approved `.178` same-node Qwen 4 replacement, use the old assignment's
stop action in `/mana/`, wait for the old Pod to exit, then select the v2
template and `.178` under the company's switch panel. An accepted deployment
can take roughly 100 seconds to reach the inference check with cached weights.
The panel auto-refreshes startup status. Its progress bar is indeterminate.
Verify the instance in `/mana/` before promoting. The 49,208-token proof and
the recorded click sequence are in the Dec 8 redeployment evidence.

The operator key issuance route requires an effective MasterLease. Fixed
enterprise model grants can authorize issuance through the customer portal
when that operator route rejects it. The controller computes preset expiry
from `lifetime_days`. For a custom duration the portal sends `expires_unix_ms`.
On Dec 8, a 100-day Qwen-only enterprise key passed public model
discovery, a 49,208-token completion, and streaming. Check the full expiry
timestamp because the days-remaining label rounds down. Revoke the test key
from its exact row and prove denial with the same credential. Keep credentials
out of evidence and command output.

The `.178` Qwen 4 512K profile uses three native MTP draft tokens while
retaining eager execution and on-disk PLE. For throughput testing, compare
identical prompts and output lengths, record time to first token separately,
and discard samples when the vLLM per-request counters cannot be attributed
to one request. v3 improved decode from roughly 26 to 36–38 tok/s with
22.69 GiB of KV cache. Use the existing 512K v2 template for rollback.

The v4 pinned host PLE experiment on `.178` used 16 GiB of KV and advertised
512K. It cut available host memory from roughly 51 to 26 GiB and increased
end-to-end time on both matched prompts despite slightly faster decode.
Keep v3 as the serving profile. v4 was discarded and v3 restored through
the operator UI. See the before/after measurements in the rollout evidence.

## Public and company model switch preflight - 2026-12-08

The requested end state is Qwen 4 512K on public `.177` through `/mana/`,
and the previous GLM 512K TensorFold pair on reserved `.178/.179` through
`/user/`. The live public pool targets `.177` and offers only the existing
Qwen 3.6 profile. Catalog preflight accepts Qwen 4 v3, but the form does not
pin or display the selected node. `.177` was already serving a shared Qwen
runtime with 11.8 GiB available. A successful catalog preflight therefore
does not establish that a deployment can replace that runtime on `.177`.

The enterprise card showed Qwen 4 running at 512K. Once a company rollout
is active, the owner view has no restore action and the generic adopted
runtime start is blocked. The fixed-company rollout remains operator-only,
and the operator console exposes both company switching and assignment stop.
The public deployment API requires operator authority, but the desired
company-only lifecycle boundary is not implemented. No runtime was stopped,
started, or rerouted during preflight. Preserve the existing assignments
until the two supported portal paths can complete their own changes.

### Published placement and owner restore

The controller, `/mana/`, and `/user/` now support pinned public placement and
company-admin restoration of the previously adopted runtime. The live operator
restore endpoint returned 403. Pinned public preflights for both reserved nodes
returned no eligible replicas. The explicit node option remains part of the
durable operation intent, and signing starts above the target's observed and
published assignment generations. A stopped fixed company binding still owns
its whole node group.

On `.177`, keep the host and agent model cache path identical and include the
qualified Qwen image repository in node inventory. The first v3 placement
was blocked with 86 GiB available after stopping the previous shared runtime.
ComfyUI remained deployed. Restore the prior public service while preparing a
bounded profile. The signed v5 recipe uses the same FP8 weights and MTP3 with
a 44% memory target, 80 GiB admission threshold, and 72 GiB container envelope.
Use `/mana/` to launch it on `.177` and observe actual capacity and inference
before accepting the shared route. Full native and portal fixtures already pass.
See [the cutover record](docs/evidence/public-qwen-company-glm-cutover-20261208.md)
for live status and publication evidence.

On `.177`, a Ready Pod with no ready assignment in signed heartbeats can be
a host-clock fault. The host was approximately seven seconds ahead of the
controller, so heartbeats carrying runtime observations failed the future
timestamp check while ordinary heartbeats still worked. Compare both clocks,
repair the node's time source and confirm NTP synchronization before replacing
the runtime. The Qwen v5 retry became Ready after synchronization with the
controller's existing time source. The original GLM pair needed its startup
binding moved from an obsolete address to the currently assigned CX7 address.
Only the enterprise administrator's UI started and stopped the model service.

The annual key combines the organization-authorized shared Qwen deployment and
the reserved GLM pair. Verify from the key card's advanced controls. The probe
uses the public machine API from the controller because browser sessions cannot
forward an API-key bearer. The live test confirmed exact model discovery, two
completions and two complete SSE replies. If a controller release leaves the
old deployment visible as Ready but the gateway returns 503, verify via the
public key probe and reissue the .177 deployment in `/mana/` after the stopped
instance frees memory. The management UI now shows capacity, lease selection
and automatic startup progress for that workflow. The public trial draft
points to the same signed runtime, so it requires no extra GPU instance.

## Model runtime drift - 2026-12-09

The live controller and both portal scripts still match the December 8
cutover hashes. The managed Qwen 4 512K deployment on `.177` remains Ready
and its runtime health endpoint returns 200. The Qwen 4 public-trial draft
still has registration closed.

The company GLM pair still has the same owner and desired running state.
The `.178` GLM rank stopped at 09:51 CST. After `.178` rebooted at 10:46,
both GLM unit variants there were masked at 10:47. Both variants on `.179`
were masked at 10:50. The controller reports the company runtime as Unknown.
At 12:23 a separate host Docker container, `qwen4-ray`, started serving
`qwen4-35b-a3b` on `.178:8000` with a 131,072-token context. Check systemd
unit masks and host GPU workloads when the company runtime is Unknown even
though both nodes report Ready. Platform audit records did not attribute
these host changes to a person. This was a read-only production inspection.

### Enterprise GLM recovery

The independent Qwen was a Ray pair, with the head on `.178` and its worker
on `.179`. Both user services were stopped and disabled. The GLM runtime
executables on both nodes matched the previously accepted TensorFold digest.
The rank unit files had become masks and their original local model and
dependency directory was missing. Recovery uses the approved NVFP4 source
manifest. Restored 182 GiB per node from the approved source through `.178`
and the direct CX7 link. All 132 SHA-256 entries matched on both nodes.
Restored the same pinned TensorFold runtime and NCCL 2.31.2, with the active
CX7 addresses and the existing backend credential reference.

On Dec 9 at 14:39 CST, an enterprise administrator submitted Start from
`/user/`. The page showed Starting and then Running with a 512K context.
TensorFold loaded in 89.7 seconds and reported 524,288 tokens. The existing
GLM-only enterprise key passed public model listing, JSON inference (`391`),
and SSE inference (`391`, `stop`, and `[DONE]`) through `/user/v1`. Public
Qwen on `.177` had the same Ready Pod and zero restarts throughout the check.

### Model transfer bottleneck

The management route to both Spark LAN addresses uses `br-ngfw-in` on `.173`.
Its physical port `eni3` is an Intel I210 at 1 Gb/s full duplex. The separate
10 Gb/s ports are outside that transfer path. Two concurrent SSH streams
with an in-memory source and a discard sink reached 110.7 MB/s combined.
One disk-to-SSH stream reached 98.8 MB/s. Isolated direct reads of four model
shards on the Exos 7E10 reached 178–205 MB/s. The `.178` to `.179` CX7 SSH
path reached 360 MB/s. Check the actual route and bridge member before
ascribing the copy rate to the source disk or the faster NICs. Current access
did not support SMART or privileged kernel-log verification.

### Source-bound model transfer - 2026-12-09

The two Intel X540 ports already have source address rules. ModelScope
HTTPS bound to `.174` exits on `enp1s0f0` via `.1`, and SSH bound to `.175`
exits on `enp1s0f1` directly to the Spark LAN addresses. `.178` and `.179`
return to `.175` on their 10GbE LAN ports and learn its verified MAC. Use
source binding per transfer job. The default management route stays on
`.173`. The production model-source process runs in a pod with its own IP.
the host tests do not establish source-bound egress for that pod.

A 64 MiB range from a public ModelScope shard returned HTTP 206 and reached
durable storage at 14.7 and 21.0 MB/s on `.174`. The paired same-CDN sample
on `.173` reached 14.1 MB/s. A 384 MiB direct read written to Spark NVMe over
SSH with `fdatasync` reached 84.2 MB/s via `.173` to `.179`, and 114.6 MB/s
via `.175` to `.179` or 116.1 MB/s to `.178`. Memory-source SSH via `.175`
reached 198.2 MB/s single stream and 334.2 MB/s across both nodes. Physical
interface counters confirmed both paths. Samples were removed. No routes,
firewall rules, services, or model placements changed during the tests.

Two interleaved 256 MiB samples using the same shard and offsets showed
`.173` versus `.175` at 98.7 versus 115.8 MB/s with the Spark receiver
discarding bytes, and 96.1 versus 115.0 MB/s with NVMe writes and fdatasync.
Local source HDD direct reads were 182–234 MB/s. Direct reads from `.179`
NVMe to a discard sink on management reached 103.8 versus 184.4 MB/s.
These samples include SSH setup. They show a larger benefit for NVMe
readback and little change from removing the forward destination write.
Compare transfer modes and repeated samples before extrapolating link rates.

### Enterprise key scope - 2026-12-09

An empty model restriction listed 21 catalog aliases and allowed GLM
inference. The same key received `NoPlacement` for the Ready managed shared
Qwen model. The shared runtime route requires the model alias in the key's
explicit scope. Issued a replacement with `glm-5.3.flash` and `qwen4-35b-a3b`.
The signed-in key card passed public model discovery, ordinary inference,
and streaming for both. Revoked the empty-scope key through the same portal.
Treat listed catalog aliases and runnable models as separate observations.

### DeepSeek Harness compatibility - 2026-12-09

The installed Mac Harness profile retained an old `/trial/v1` credential and
the prior Qwen 3.6 alias. It reproduced HTTP 401 with its saved settings. The
current enterprise key listed both models and passed GLM via raw HTTPS on
`/user/v1`. The installed Harness headless runner on the same `/user/v1`
returned `browser-bearer-rejected` for both models. Node fetch emitted
`Sec-Fetch-Mode: cors` on a local probe, and the enterprise gateway excludes
requests carrying that metadata from its machine API branch.

The same installed runner with a temporary custom OpenAI Chat Completions
profile passed inference for `glm-5.3.flash` and `qwen4-35b-a3b` using the
existing scoped enterprise key and the published `/trial/v1` gateway. The
temporary profile was removed. The saved desktop profile and credentials
were preserved. No secret values belong in troubleshooting records.

The enterprise gateway now accepts a lone `Sec-Fetch-Mode: cors` on model
listing and chat completions for scoped API keys sent without cookies.
Origin, referrer, and other browser Fetch Metadata still select the browser
session boundary. No CORS permission or new route was added. The active Linux
gateway source was patched in isolation and deployed by rolling both replicas.
Set host-mounted binary directories to mode 0755 explicitly because the host
umask can remove traversal permission for the non-root gateway. The existing
replicas served while that permission was corrected.

The Mac's installed Harness headless runner passed GLM and Qwen inference
directly through `/user/v1` using the existing company key. Live Node Fetch
listed both models. Cross-origin, same-origin without a session, and cookie
fixture requests returned 401 without a CORS allow-origin header. `/user/`
and `/mana/` returned 200. The warning-denied native check passed, all 2,062
native tests passed on rerun, and the 30 isolation/response fixtures passed.

### Mac client verification on `.185` - 2026-12-09

The Mac reached the production `/user/v1` endpoint and its scoped key
listed `glm-5.3.flash` and `qwen4-35b-a3b`. Saved both in the Harness desktop
profile and WorkBuddy models file. On `.185`, the installed Harness runner
and the CLI bundled with WorkBuddy each returned `391` from both models.
The WorkBuddy desktop runtime picked up both model IDs in its logs.

The desktop-distributed Harness CLI disables its file-backed credentials
plugin in the generated headless profile. For a saved-key verification,
enable that plugin in a temporary headless overlay and point it at the
desktop credential file. A default headless invocation can report a
missing credential even though the saved credential works. Keep desktop
and headless verification separate in the acceptance record.

TRAE CN reads its custom models through the desktop settings workflow. The
running `.185` instance had neither LunaNexa alias, and macOS Screen Sharing
refused the connection. TRAE configuration and inference remain pending
desktop access.

### Desktop MaaS gateway compatibility - 2026-12-09

A production request with a valid scoped key and a full set of desktop
Fetch headers reproduced `401 browser-bearer-rejected`. Both enterprise
model discovery and chat completions now enter the machine API when the
request carries the scoped `lnx_` bearer and no cookie. The inference API
still validates the secret, model scope and expiry. Other browser routes
and the gateway's CORS policy keep their existing behavior.

Rolled both public identity-gateway replicas. The same header fixture listed
both aliases and returned `391` in ordinary JSON and completed SSE responses
for GLM and Qwen. Missing and counterfeit keys, the cookie fixture, and the
operator API fixture were rejected. Both portal entry pages returned 200.
All 2,062 native tests and the source-only isolation scan passed. The
production copy needed the current derive syntax and matching test fixtures
to run its warning-denied gateway tests. TRAE desktop retest is pending.

### OpenAI long chat history - 2026-12-09

TRAE worked in a new chat and failed in the existing chat. A public probe
with 513 messages reproduced the old 256-message rejection. Both request
paths now use the same 4,096-message bound with separate 400 diagnostics
for a missing or non-array field, an empty array, and an over-limit array.
Body, input, output, and runtime context budgets still apply.

The production controller rolled out successfully. GLM returned `391`
with 513 messages in JSON and SSE, and the 4,097-message, empty, and null
fixtures returned their expected errors. Both portal entry pages returned
200. All 2,063 native tests and the source-only isolation scan passed.
The Qwen Pod remained Ready on `.177` but public inference returned
`SharedTrialModelUnavailable` after the controller advanced to epoch 1254.
The old assignment still carried epoch 1253. With the user's approval,
rolled back generation 99 through the deployment API and submitted the
same deployment and template on `.177` using the remaining original lease
duration. Generation 100 reconciled at epoch 1254. The public company API
then returned `391` from 513-message JSON and SSE requests for both models.
The synthetic completions finished in 1.1–2.4 seconds. No other model
deployment was changed. Managed public assignments still need a safe
recovery path when the controller epoch advances.

### Exos read size follow-up - 2026-12-09

The source volume is ext4 on the 8 TB Seagate `ST8000NM017B`. Two 512 MiB
reads from different regions of one shard were repeated at 4 MiB and
32 MiB per direct read, reversing test order for the second region. The
smaller reads measured 201 and 206 MB/s. The larger reads measured 227
and 223 MB/s. The vendor's 255 MB/s rating is the outer-diameter maximum.
These read-only samples isolate a sensitivity to read size. They do not
locate the remaining difference by disk zone or explain the single-stream
SSH overhead. No disk writes, route changes, or model actions were made
for the storage follow-up.

### `.175` to `.179` SSH stage measurements - 2026-12-09

For the same 256 MiB file slice, direct disk-only read took 1.14 s
(235 MB/s). Piping direct reads into an existing default SSH connection
took 1.93 s (139 MB/s) to a discard sink. A new SSH connection took 2.38 s
(113 MB/s), with a 0.29 s empty-session baseline. The earlier paired Spark
NVMe comparison measured 115.8 MB/s to discard and 115.0 MB/s with
`fdatasync`. Compare elapsed time for each cumulative stage.

On the same endpoints, a temporary plain TCP sink counted all 512 MiB in
0.47 s, about 9.1 Gb/s. Default SSH negotiated ChaCha20-Poly1305 and sent
512 MiB from memory at 211 MB/s. Its management-side SSH process used
88% of one core, and explicit ChaCha reproduced the result at 216 MB/s
and 91% of one core. Per-connection AES-128-GCM reached 559–603 MB/s from
memory. Both CPUs report AES acceleration support. Compression was off.

Across alternating 512 MiB direct disk-to-SSH samples, default SSH reached
129–135 MB/s and AES-GCM reached 209–216 MB/s using existing connections.
Cold 256 MiB sessions reached 118 versus 164 MB/s. These runs used a discard
sink and one short-lived LAN-only TCP listener. The listener and temporary
SSH sockets were closed after the measurements.

### Qwen 4 image input and workspace limits - 2026-12-09

Qwen4-35B-A3B supports image input upstream. The active `.177` public
runtime is launched with `--language-model-only` and a 524,288-token
context. Through `/user/v1`, a short text request returned 200. A 298-byte
synthetic PNG request reached the runtime and returned 502. A 105-byte
text request asking for 32,769 output tokens reproduced the workspace
limit error that reports 262,144 input bytes and 32,768 output tokens.
Check the requested output limit and serialized input size independently.
Vision requires a runtime with image input enabled.

### Public Qwen image deployment - 2026-12-09

The approved FP8 checkpoint already includes the vision encoder. The signed
vision image uses digest
`sha256:3d63256f793a48d9145acdf3c8adadbb31dfac0101debc84918d6ed488da9090`
and reuses all layers of the previous text image. It keeps the 512K window
and 44% GPU allocation, accepts one inline image, caps image preprocessing
at 1,048,576 pixels, and disables video. The approved catalog entry is
`qwen4-35b-a3b-fp8-spark-vision@v1`.

The official management UI submitted the `.177` deployment. The R580 node
loaded the encoder and reported 1,030,836 KV-cache tokens with the 524,288
context setting. Direct JSON and SSE tests identified the left and right
colors of two opposite synthetic images. Public text remained available.
Public image calls exposed a second gate in the managed chat adapter, which
had collapsed text parts and rejected `image_url` before reaching vLLM.
The adapter fix accepts inline PNG, JPEG, and WebP user parts for attested
runtime endpoints. All 2,065 native tests and the source isolation check
passed. Controller build
`2464344094197a294e8326461cced9325bae652ed7d35e344c2cf0a1d1dac197`
rolled out. The management form uses a 30-day deployment term. After the
controller epoch advanced to 1255, the same vision deployment reconciled
as generation 102 on `.177` with the remaining term. The official
management page showed generation 102 Ready. The runtime reported
1,022,952 KV-cache tokens and the configured 524,288-token window.

Through the public `/user/v1` API, the original scoped key listed both
models. Qwen identified the two opposite test images in JSON and SSE
in 1.79 s and 1.09 s respectively. Qwen and GLM each returned `391` for
the text smoke test. The original input and output lease limits apply.

### WorkBuddy request budgets - 2026-12-10

The WorkBuddy 5.12.3 custom profiles on Mac `.185` declared 507,904 input
tokens, 16,384 output tokens, and disabled image attachments for both models.
Updated the two local profiles to a 49,152-token client context and enabled
images for Qwen. Keeping the client window smaller allows earlier conversation
compaction. The lease still measures serialized UTF-8 bytes, including
conversation history, tool definitions, and base64 image data.

Using the installed WorkBuddy runner with the updated profiles, GLM and Qwen
both returned `391` and Qwen identified the two colors in an inline PNG.
The public API also identified the colors in ordinary and streaming replies.
A 264,083-byte synthetic text request asking for 64 output tokens and a
99-byte request asking for 32,769 output tokens both returned HTTP 400
`WorkspaceLimitExceeded`. The same error covers both independent limits.
The reported WorkBuddy reference did not match logs on `.185`, so the
original request's exceeded field was unconfirmed. The running desktop GUI
was left open. A fresh conversation after relaunch uses the updated profiles.

### Full-context MaaS request path - 2026-12-10

Three active company text leases had a 262,144-byte input allowance and a
32,768-token output allowance. The live gateway read up to 16 MiB and the
administrator policy allowed up to 10,000,000 canonical input bytes. A
1,200,241-byte Qwen probe still returned `InvalidRequest` because canonical
workload validation enforced a separate 1 MiB payload limit. At 160 KiB,
Qwen and GLM returned the correct start-of-prompt marker at 20,057 and
20,043 prompt tokens in 5.2 s (JSON) and 13.7 s (SSE), respectively.

Canonical text validation now measures UTF-8 payload bytes against the
existing 10,000,000-input-unit contract ceiling. The operator can update an
active non-trial text lease's input allowance in place and must supply the
expected previous value. The operator path preserves lease IDs, expiry,
grants, output and concurrency budgets, quota accounting, and other
capabilities. After explicit rollout approval, the controller build
`74274fce8fa1a253abcd3b00d940be47e8d30fd5f589d2d520c080ae0ad67f41`
restarted at epoch 1256. The public Qwen vision recipe reconciled on `.177`
as generation 103. The operator updated all three existing company leases
from 256 KiB to 8 MiB and re-read the same 32,768-token output and concurrency
limits. The full native suite passed 2,067 tests. Restart reconciliation and
the source-isolation scan passed. The wider secret scan flagged existing
literals in unrelated deployment manifests outside the scoped build change.

The public Qwen JSON lookup carried 4,080,241 request bytes, used 510,057
prompt tokens, and returned the exact leading marker in 124.7 s. The public
GLM SSE lookup carried 4,080,240 request bytes, used 510,044 prompt tokens,
and returned its exact leading marker and `[DONE]` in 362.6 s. The previous
256 KiB workspace and 1 MiB canonical caps both prevented these requests.

Both WorkBuddy profiles on `.185` are back to 507,904 input tokens and reserve
16,384 output tokens. Qwen remains image-enabled. The installed WorkBuddy
runner returned the leading marker from 520,121-byte prompts in 19.8 s with
Qwen and 47.5 s with GLM. The GLM WorkBuddy run reported 71,025 input tokens.
The Qwen WorkBuddy summary omitted usage. The post-rollout public model list,
both short text calls, and Qwen image calls in JSON and SSE all passed.
Relaunch an already open desktop session to read the revised profiles.

## 2026-12-24 · DeepSeek 1214 draft and attention experiment

[LunaFlux measurements](https://github.com/vectie/lunaflux/blob/443e3c768/docs/DEEPSEEK_1214_FP8_SPLIT_20261224.md).
Keep four-way K. In TP2 the tiled FP8 Markov path saved 0.145 ms per
correction step. Do not enable automatic Split-KV based on the advertised
512K window. The attention reader uses at most 640 selected keys, and both
partition counts lost at every measured length. The 32K/128K/512K extension
measured attention kernels only. The trial ran in isolated processes on
idle hardware. Original release files were verified after restoration.
Both public JSON and streaming inference passed, with 8 lanes, 524288 input
and no outstanding work. No production release pointer changed.

## 2026-12-24 · Standalone profiling placement

Use .176 when idle for standalone GPU benchmarks, admin ncu collection
and host/device handoff tests. Build on .191. Leave the production pair
serving. Linux MemAvailable did not predict whether the driver could
allocate another GPU context on a loaded node. The .178 context failed
before test weights were allocated. Nothing was stopped. The paired
leader still returned HTTP 200. LunaFlux records the isolated results in
docs/DEEPSEEK_1214_CORE_20261224.md. Reusing a single weight buffer
reversed the kernel ranking, and profiling changed host submission cost.
Do not project those isolated numbers onto live request throughput.

## 2026-12-25 · DeepSeek 1214 production pair on opt45

The LunaNexa host release supervisor switched .178/.179 from a788c00e
to 43bc7256 in about 195 s. [Source and rollback](docs/PRODUCTION_SOURCE.md).
Both ranks verified RoCE, program and module digests, plus both manifests.
Keep the separate previous KV directories for rollback. The new pair
starts cold with 8 lanes, 524288 input tokens and 655360 shared tokens.
The HB6-only depth 2 experiment lowered register count but increased
paired Down time for both input lengths. Retain depth 4 for all three.
See the [paired traces and measurements](https://github.com/vectie/lunaflux/blob/main/docs/DEEPSEEK_1214_HB6_DOWN_20261225.md).
