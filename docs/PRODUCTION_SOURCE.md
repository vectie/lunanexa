# 2026-12-25 线上源码索引

按要修改的组件选择起点。标签记录本次核对时的版本，后续开发继续用 `main`。

| 组件 | 仓库与标签 | 核对结果 |
| --- | --- | --- |
| 控制器、发布进程、身份网关 | LunaNexa · `production/control-ef65bad0` | 源码提交 `202a33d3b6`，从各自发布目录恢复，保留原分支基线 |
| 用户端、管理端 | LunaNexa · `production/portals-20261224` | 从这个版本构建的两个 JS 文件与在服文件逐字节一致 |
| DeepSeek 1214 双机推理 | LunaFlux · `production/deepseek-1214-43bc7256` | [构建及验证边界](https://github.com/vectie/lunaflux/blob/main/docs/PRODUCTION_SOURCE.md)，源码提交 `9b354c0ecf`，回滚标签 `production/deepseek-1214-a788c00e` |

### 2026-12-25 07:50 更新

私有推理的控制器已更新。以 `production/control-ef65bad0` 为基线，
仅将 `api/chat_queue.mbt` 换成八路调度版本，文件 SHA-256 为
`719c68b545394b2001530191e500139c81896a1ef114a9bcc8862b1ea3feff90`。
管理节点使用 Moon 0.1.20261126 编译，运行中的 `control.exe` 为
`3d626c41641c50a4322e92732a785cf401210f8243c61295b167709f7c35451f`。
原生控制器旧版 `ef65bad0` 保留用于回滚。其余原生服务、门户和两台推理进程未切换。

在 LunaNexa 仓库执行下列命令，按需创建独立工作目录。用 Vectie 时将 `origin` 换成对应的远端名。

```sh
git fetch origin --tags
git worktree add -b fix/control ../nexa-control refs/tags/production/control-ef65bad0
git worktree add -b fix/portals ../nexa-portals refs/tags/production/portals-20261224
```

控制器标签只用于还原三个原生服务。它的基线早于当前门户和部分平台功能。
门户标签只用于定位两个前端。修复完成后将独立提交合入 `main`，避免整树覆盖新功能。
构建门户前按[工作区说明](development/PDF_READER.md)准备同级依赖。

```sh
(cd ../nexa-control && moon build --target native --release --deny-warn cmd/control cmd/runtime-control cmd/identity-gateway)
(cd ../nexa-portals && moon build --target js --release --deny-warn cmd/enterprise cmd/console)
```

## 发布文件 SHA-256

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
