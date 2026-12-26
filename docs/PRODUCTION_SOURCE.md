# 2026-12-26 线上源码索引

按要修改的组件选择起点。标签记录本次核对时的版本，后续开发继续用 `main`。

| 组件 | 仓库与标签 | 核对结果 |
| --- | --- | --- |
| 控制器 | LunaNexa · `production/control-86f531d2` | 源码提交 `86110a30ad`，应用目录独立观测，启动重新授权 |
| 正式站身份网关 | LunaNexa · `production/gateway-f065e9db` | 源码提交 `a8061995e6`，普通与流式响应共用断连处理 |
| 机器人工作区网关 | LunaNexa · `production/control-86f531d2` | 同一代码树单独构建 `cmd/webide-gateway`，仅更新该应用的入口 |
| 双机发布进程 | LunaNexa · `production/control-ef65bad0` | 源码提交 `202a33d3b6`，本轮未切换 |
| 用户端 | LunaNexa · `production/portals-025fa65` | 应用图标按内容版本发布，保留企业授权与下架配置 |
| 管理端 | LunaNexa · `production/portals-4e1b86a` | 运维按需读取及企业端启停反馈 |
| 工作台 | LunaNexa · `production/portals-6ef8ef7` | 保持原版 |
| DeepSeek 1214 双机推理 | LunaFlux · `production/deepseek-1214-43bc7256` | [构建及验证边界](https://github.com/vectie/lunaflux/blob/main/docs/PRODUCTION_SOURCE.md)，源码提交 `9b354c0ecf`，回滚标签 `production/deepseek-1214-a788c00e` |

### 2026-12-26 22:32–22:43　企业应用图标

企业门户脚本 SHA-256 为 `b2aca13797108608d9ebe3ff930a67668a59c02f2bdbaef2a260c3a6b1ef24d5`。
回退可用 `production/portals-4e1b86a`。保留环境专属入口配置、ComfyUI 下架标记和新旧脚本。
先发布两版页面需要的全部资源，核对公网内容，再切入口。图标可独立于 JS 变更，
发布标识应覆盖 HTML 和图标，不能只比较 JS 摘要。

工作区沿用各自完整的基础镜像，增加来自 Vectie `7b706c1` 的静态文件层。
各自使用相对路径的标签图标，保留原有脚本、服务程序、存储和模型代理。
MoonTown 同步更新标志底色及资源清单，清单包含当前 `platform-base.js` 的实际校验值。

| 工作区 | 基础镜像 / 回退版本 | 更新后镜像 | SVG 摘要前缀 |
| --- | --- | --- | --- |
| MoonDesk / MoonCode | `84a18bbdd50a` | `2000c9fde8d5` | `97f0eb56f905aae1` |
| MoonTown | `f9389cb40cbf` | `23e8927f2302` | `acbddc195836dda0` |
| MoonRobo | `c3127565be01` | `a5c955b34e6e` | `aaf8ced1468da718` |

工作区镜像由应用部署侧保存。恢复时同时还原网关引用和现有工作区的对应镜像。
三款工作区与五个入口网关就绪，登录后再次核对镜像与静态响应。控制器、管理端、推理服务未切换。
原生严格检查、2,192 项原生测试、651 项界面测试、发布扫描及双版本 Nginx 验证通过。

### 2026-12-26 22:16　管理与企业门户

只滚动更新两个门户，先挂载带摘要的脚本并核验新旧 URL，再切换默认入口及脚本。
正式 `/mana/` 和 `/user/` 的返回内容与本地构建一致。控制器、身份网关、推理运行时和文档站沿用原版。
回退至上一基线时取 `production/portals-c80a67f` 对应的两份入口和默认脚本，保留已分发的版本化脚本。
登录态路径、时延样本及未执行项见[逐页记录](PORTAL_SIMPLIFICATION.md)。
严格原生检查通过，工作区 2,192 项、两端界面 650 项测试全部通过。依赖、镜像、契约、凭据和响应扫描通过。

```text
313395b9e06dcc9f9699230fe71fcf8c0a220a4a82e6c746d764a732228894be  enterprise.js
88eac9f067973888453e599d9d87d703e65382aa577dca7859ea6f6046bebdeb  console.js
```

### 2026-12-26 21:03 起　应用状态与门户登录

控制器基于 `production/control-b64c8193` 单独构建，只移植主线 `dba0672` 涉及八个 API 文件的补丁。
基础版本有差异，复现控制器须使用上表的控制器标签。
控制器切换前未观测到在途推理。28 秒后所有容器就绪，约 165 秒后公共 Qwen 4
恢复原分配的 Ready 状态。两者是不同的验收条件。DeepSeek 双机运行时未切换。
身份网关、工作台、文档站保持原版。构建环境沿用本日 20:17 记录。

企业端先挂载带内容摘要的脚本，公网验证新旧两份后再切换入口，保留原下架配置。
管理端与用户端分别发布。回滚时入口与默认脚本一起恢复，同时保留已分发的版本化脚本。
控制器回滚到旧二进制时还需恢复配套应用策略，旧版不支持企业私有授权和公共模型混用。

```text
86f531d2e83fea8aabfec6acc386ecad3e104f5b268eb1205287262106022e3a  control.exe
2be3584743495c8cd2ebc36f1ede07e20e3ee722710d418db156cdb68e789fab  enterprise.js
d7ee0283ee7d2be09af373705f27df181a28e39b5d7035ef4c147e3bec666fc2  console.js
a5d4840ada61a1cd48b5f43e9a4c17ca50ca56c20391461a44b3ada5f4427aeb  webide-gateway.exe
```

主线原生检查及 2,190 项原生测试、实际控制器源码的 2,131 项原生测试、
最终浏览器代码的 643 项 JS 测试及发布扫描通过。正式站登录态与按钮见[逐页台账](PORTAL_SIMPLIFICATION.md)。
公网企业密钥经同一个 `/user/v1` 完成四次推理，均为 200，答案、模型、追踪头、
单份用量和流结束标记通过。表中为单次功能验收，不能用于推断长期性能。

| 模型 | 普通总耗时 | 流式首段正文 | 流式总耗时 | 每次输入 / 输出 token |
|---|---:|---:|---:|---:|
| Qwen 4 | 3,087 ms | 373 ms | 673 ms | 43 / 4 |
| DeepSeek 1214 | 2,664 ms | 446 ms | 446 ms | 22 / 1 |

工作区发布需区分公共入口与个人工作区。MoonTown 使用含 miniapp 的完整工作区镜像
`ae5b5ed4`，仅更新来自 MoonTown `2053ddc9` 的 `platform-base.js` 及其压缩件和校验信息。
新镜像摘要为 `f9389cb40cbf83d35318f48639959638cfb4f0f857c6785b9361867599b4c81f`。
新建工作区和既有工作区使用相同配置。回滚到先前的完整镜像会重新引入子路径识别问题。
不要用缺少 miniapp 的公共入口镜像覆盖工作区。应用镜像与配置保留在应用部署侧。

21:38 单独切换 MoonRobo 工作区网关。10 月旧版在退出预览附近出现四次重启，
旧日志无法确认首次退出原因。新版在响应头发出后停止二次写错，并支持重绑定。
已通过 62 项工作区测试，覆盖中断 206 响应后完成下一次访问。实际进入、退出、
立即再次进入和返回门户成功。只读挂载替换网关可执行文件，回滚恢复先前部署版本。

### 2026-12-26 20:17 门户切换与正式站网关恢复

发布前两个身份网关副本都在反复退出，退出码 139，两个门户和模型入口返回 503。
20:12 换上修复版。上游普通响应仍在发送响应头之前读取完毕，读取失败可以返回 503。
开始写响应后，客户端中断只关闭连接。旧版会把写错误交给外层，再写一次错误响应。
8 MiB 回环断连用例在旧版复现写错误，在修复版通过。切换后观察 7 分钟，两副本均无重启。

20:17 切换三份入口、脚本、标志及缓存配置，保留企业端原有 ComfyUI 下架设置。
先在每个服务验证新旧两个版本的脚本，再切换 HTML。旧版脚本仍可用，回退入口时也要保留新版脚本。
控制器、模型运行时和文档站沿用现有部署。构建使用 Moon 0.1.20261126、MoonLeaf
`f7a3d412ef` 和 pdflite `1b690c791c`。

```text
f065e9db0d1eed9388982f4567959c18e604cae1567db911105343eab233d812  identity-gateway.exe
63c0388c218e3a475f3797c929d6a190170b9e8f012ab88d7fffbd576966b4da  enterprise.js
6db536a06b2da11e1d3dc2df65d454918d17fe06914ed9bdaec6561bd1d1ce8a  console.js
c97e9a10889b9655759c6df8a2bf6fa82736e503d2ea6259715e5f64344ede26  workbench.js
```

严格原生检查、2,188 项原生测试、444 项门户 JS 测试及发布扫描通过。
公网三个首页返回 200。浏览器验证了两端登录页和图标，未复测登录后流程。
版本化脚本缓存一年，无版本脚本要求重新验证，标志缓存一天。一次公网脚本校验超过
25 秒，随后独立连接和默认连接各完成一次全部校验。匿名模型列表和聊天均返回 401。

同一企业密钥经公网 `/user/v1` 测试，每个模型普通、流式各一次。四次均返回 200，
答案、模型 ID 和追踪头正确，各含一份用量，两个流均收到 `[DONE]`。

| 模型 | 普通总耗时 | 流式首段正文 | 流式总耗时 | 每次输入 / 输出 token |
| --- | ---: | ---: | ---: | ---: |
| Qwen 4 | 802 ms | 362 ms | 784 ms | 43 / 4 |
| DeepSeek 1214 | 3,464 ms | 242 ms | 288 ms | 22 / 1 |

### 2026-12-26 流式用量与压缩依赖

本次只更换控制器，沿用生产模型池与企业授权，回滚目标为 `production/control-b0c8bdf4`。
主线与生产标签的运行时、流式测试、工作区和构建脚本补丁一致。生产标签同时补齐主线的三项测试配置与用例修正。构建使用 Moon 0.1.20261126、MoonLeaf `02c7d278f5` 和 pdflite `1b690c791c`，见[工作区复现步骤](development/PDF_READER.md)。

```text
b64c819302f8fe4efe29a7f9c8ce8b3621f59963a0a129f639e18d44fb965fc9  control.exe
```

切换前两款模型的运行和等待请求均为零。北京时间 14:32:51 开始切换，14:33:21 控制器就绪，14:35:42 公共 Qwen 第 103 代路由就绪。控制器恢复用时 30 秒，公共路由恢复用时 171 秒。DeepSeek 双机运行时仍为 `43bc7256`，八路、512K、共享 KV。身份网关与门户未更换。

同一把企业密钥经正式公网 `/user/v1` 列出两个模型。每个模型的普通请求与流式请求使用相同的短算术题，客户端没有传 `stream_options`。四次均为 200，模型 ID、答案和 `finish_reason=stop` 正确，各自的 `X-Moon-Trace-ID` 原样回传，每次仅有一份用量，两个流均收到 `[DONE]`。

| 模型 | 方式 | 输入 | 输出 | 总计 | 首段正文 | 总耗时 |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Qwen 4 | JSON | 43 | 4 | 47 | — | 2,975 ms |
| Qwen 4 | SSE | 43 | 4 | 47 | 360 ms | 628 ms |
| DeepSeek 1214 | JSON | 22 | 1 | 23 | — | 458 ms |
| DeepSeek 1214 | SSE | 22 | 1 | 23 | 342 ms | 342 ms |

这是服务重载后的一轮验收。Qwen 两条持久化回执的输入、输出与公网一致，每条工作负载各有一条按加速器时长计量的事件。vLLM 累计两次成功、输入 86、输出 8。企业 DeepSeek 直连由 LunaFlux 回传用量，两条运行日志均为输入 22、输出 1。此次未修改历史账目。

主线完整原生测试 2,187/2,187，生产版 2,129/2,129。两套严格检查和发布扫描通过。MoonLeaf 原生 510/510，JS 501/501。控制器镜像的源码白名单通过隔离目录检查，正式部署使用原生构建。三个正式站点与两个门户脚本均为 200，匿名模型列表和聊天均为 401。

### 2026-12-26 公共模型请求追踪

将主线 `ab0e8a9` 的完整补丁应用到上一版 `production/control-23605a63`，两边的 Git patch ID 相同。只更换控制器。继续使用现有模型池和路由配置，身份网关、两端门户和双机发布进程沿用原版。回滚目标为 `production/control-23605a63`。Moon 0.1.20261126 构建产物如下。

```text
b0c8bdf4696eb35d6fbe4d1e72c129ea914d9d8bc062e3f7326490867a92da49  control.exe
```

切换前两款模型的活跃请求与等待队列均为零。北京时间 12:58:12 开始，12:58:41 控制器就绪。公共 Qwen 4 第 103 代部署自动重载，13:00:58 路由就绪，用时 166 秒。DeepSeek 1214 双机服务仍为 `43bc7256`，八路、512K、共享 KV。

主线严格检查与发布扫描通过。首次四路并行时开户日志恢复测试超时，单文件复测 4/4 通过，默认两路并行完整重跑 2,142/2,142 通过。生产配置通过 63 项专项测试，含临时加测的流式重放、无效追踪 ID 过滤与上游隔离。三个正式站点均返回 200，匿名列表及聊天均返回 401。使用同一把企业密钥经公网分别验证 Qwen 4 和 DeepSeek 1214，四次回答均正确并原样回传各自的 `X-Moon-Trace-ID`，两条 SSE 均收到 `[DONE]`。

### 2026-12-25 私有模型请求追踪

在已验证的生产源码上保留 `8268dcb` 的会话调度，合入 `19a58af` 的私有推理追踪和 `a5e6172` 的网关转发修正。主线控制器要求已签名的 LunaFlux 路由，现有部署仍使用独立配置的模型池。只移植增量，避免替换路由和密钥来源。生产工作区已不含旧的 pdflite 成员。

用 Moon 0.1.20261126 构建。公网身份网关滚动更新，两个副本均就绪。一个副本启动时遇到一次 PostgreSQL 查询拒绝，重启后恢复。控制器单副本重建到就绪约 29 秒。前一版控制器和网关分别保留在原发布目录，摘要前缀为 `3d626c41` 和 `273ed5d1`。

```text
23605a63aa4f6a75fe4792342c65b49b78749959e75ae7a2abb98a53ab187354  control.exe
0701716b5686d6b53a9c7917fcf6f71c9ed4286651f6c7b16d64e2dbe29e8a04  identity-gateway.exe
```

切换前确认双机活跃、排队和等待处理的输入均为零。北京时间 20:42:59 开始切换，
20:43:28 控制器就绪。公共 Qwen 4 自动重载，20:45:43 健康检查通过，
20:45:46 控制器记录原第 103 代部署恢复就绪。DeepSeek 服务版本、八路并发、
512K 上下文与共享 KV 配置保持不变。通知投递批次在切换前已有 47 条降级记录，
切换后仍有告警，本次未改投递服务。

主线原生测试通过 2,142 项。生产源码额外验证了网关和转发的 50 项测试，
以及队列、断连、发布和公共部署恢复的 12 项测试。正式站三个页面和两个
门户脚本均返回 200，匿名模型列表和聊天请求均返回 401，未回传追踪标识。
正常 JSON 与流式 SSE 回传由集成测试覆盖，本次未使用企业密钥做公网推理。

### 2026-12-25 07:50 历史版本

私有推理的控制器已更新。以 `production/control-ef65bad0` 为基线，
仅将 `api/chat_queue.mbt` 换成八路调度版本，文件 SHA-256 为
`719c68b545394b2001530191e500139c81896a1ef114a9bcc8862b1ea3feff90`。
管理节点使用 Moon 0.1.20261126 编译，当时的 `control.exe` 为
`3d626c41641c50a4322e92732a785cf401210f8243c61295b167709f7c35451f`。
原生控制器旧版 `ef65bad0` 保留用于回滚。其余原生服务、门户和两台推理进程未切换。

在 LunaNexa 仓库执行下列命令，按需创建独立工作目录。用 Vectie 时将 `origin` 换成对应的远端名。

```sh
git fetch origin --tags
git worktree add -b fix/control ../nexa-control refs/tags/production/control-86f531d2
git worktree add -b fix/gateway ../nexa-gateway refs/tags/production/gateway-f065e9db
git worktree add -b fix/runtime-control ../nexa-runtime-control refs/tags/production/control-ef65bad0
git worktree add -b fix/portals ../nexa-portals refs/tags/production/portals-4e1b86a
```

按上表为每个原生服务选择对应的发布标签。双机发布进程保留其独立基线。
用户端和管理端使用最新门户标签，工作台沿用上表单独的标签。修复完成后将独立提交合入 `main`，避免整树覆盖新功能。
构建门户前按[工作区说明](development/PDF_READER.md)准备同级依赖。

```sh
(cd ../nexa-control && moon build --target native --release --deny-warn cmd/control)
(cd ../nexa-gateway && moon build --target native --release --deny-warn cmd/identity-gateway)
(cd ../nexa-runtime-control && moon build --target native --release --deny-warn cmd/runtime-control)
(cd ../nexa-portals && sh scripts/build-browser-bundles.sh)
```

## 2026-12-24 基线文件 SHA-256

原生服务的值取自部署文件，已对应到原构建目录。不同编译器、链接库和构建路径会影响产物，
跨环境重建的原生二进制未达到逐字节一致。构建机上的配置、密钥和运行数据由部署环境提供。

```text
ef65bad08993ca220d8f8d16a42993f0fb4bf404ea40badb6f2d899f5c8cb85b  control.exe
f0a8d4edebd4c4559a0ffea23516b3cb335f2d0ad74938608b67a2a03052921b  runtime-control.exe
273ed5d1583cd2c0ec32569e6352d9833278bec2884857800d4afe80ab7c0c22  identity-gateway.exe
33fbe48868897b194230096f4140f63da1fe36f3b185671effc6addd5c4b795d  enterprise.js
0fbe18c3f1d4b75beb3bd366068a5ecdc013ecd4032707a6eb84c0b4c57d7b91  console.js
```

下次发布时，分别记录组件的 Git 提交、工具链和产物摘要，再执行[成组切换与回滚](PAIRED_RUNTIME_RELEASE.md)。
