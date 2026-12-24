<img align="right" src="assets/lunanexa.svg" width="88" height="88" alt="LunaNexa" />

# LunaNexa

[English](README.md) · [线上版本与源码](docs/PRODUCTION_SOURCE.md)

控制器与生产清单默认采用 [签名 LunaFlux Chat 路由](docs/LUNAFLUX_NODE_ROUTE.md)。启动时必须传入经审批的节点、模型、监听器及独立校验输入，另一个可选文本配置为签名 LunaFlux Responses。

> **当前控制面基线**：LunaNexa 已内置原生 HTTP 控制器、持久化状态管理（涵盖注册表、调度器、节点注册、遥测与工作空间）、支持 OCI 与 Kubernetes 后端的原生节点协调器、协议中立的客户端与 CLI、在线 Rabbita 控制台，以及发布证据工具。进入生产验收仍需补充具名物理集群配置、私有运行时、CA 与身份体系、实测数据及 [分阶段计划](docs/PLAN.md) 中要求的具名人工审批。

LunaNexa 是基于 MoonBit 原生构建的模型即服务（MaaS）与硬件集群控制平面。它位于上游路由层之下、GPU 节点之上，让硬件集群保持为独立执行环境，而不会演变为 MoonSuite 的应用部署目标。节点也可按需切换至受治理、限时限权的独占用户模式。该模式与托管推理完全隔离，节点归还前必须完成访问撤销与清理流程。

```mermaid
flowchart LR
    S["MoonSuite products"] --> G["MoonGate<br/>authority and provider routing"]
    G -->|"generic provider contract"| N["LunaNexa<br/>model and cluster plane"]
    X["Other authorized clients"] -->|"same generic contract"| N
    N --> A["LunaNexa node agent"]
    A --> D["Explicitly enrolled accelerator nodes<br/>model runtimes only"]
    G --> P["External model providers"]
```

## 产品边界

新版交付目标定义在 [独占节点交付规范](docs/EXCLUSIVE_NODE_DELIVERY.md)。最小资源单位为整台加速节点，支持跨多节点的原子预留。默认 IaaS 交付形式为独占 GPU 容器，不开放宿主机管理权限。PaaS 与 MaaS 共享同一套客户资源分配机制，旧版裸金属路径则作为独立选项保留。该规范刻画的是目标形态，当前已部署集群尚未全部通过其验收场景。

LunaNexa 负责的范围：

- 节点资产台账、健康状态与容量管理。
- 模型制品注册、许可元数据与溯源记录。
- 部署编排、调度放置、灰度发布、回滚与状态协调。
- 有界交互式推理准入、负载均衡与故障转移。
- 已审批模型服务运行时的适配封装。
- 评测基准、性能基线、配额、计量与审计事件。
- 面向显式纳管算力池的确定性策略决策（预热、探活、缓存、背压与传输授权）。
- 组织、成本中心、项目、预算、配额、容量承诺、计费用量、账本证据及版本化电子协议。
- 公共账号接入（通过 LunaNexa 自运营开放注册 Keycloak 配置或企业已有身份提供商）、自助个人/企业客户建档与组织切换。
- 预付费自助裸机与专属端点商品，覆盖实时库存、签名报价、支付结算、资源交付与异常补偿。
- 统一的 Rabbita 运营控制台，集中管理模型、部署、节点、商业治理、资质服务证据、任务与告警。

LunaNexa **不负责**的范围：

- MoonSuite 业务包、应用工作流或具体领域概念。
- MoonClaw 智能体执行逻辑。
- MoonGate 的上游选路、客户端兼容层或产品级权限裁决。
- MoonDesk 编排逻辑或 MoonTown 调度系统。
- 自研模型推理引擎、对象存储、容器引擎或指标数据库。

平台身份方案详见 [`docs/PLATFORM_IDENTITY.md`](docs/PLATFORM_IDENTITY.md)。密码、已验证邮箱、账号找回与 MFA 权限均在独立身份体系内自托管，相关密钥不进入 LunaNexa 控制器。

LunaNexa 是单一产品下的多组件形态。控制器、API、调度器、注册表、节点代理、运行时适配器与控制台同属一套产品契约与版本体系，并非独立的 Luna 子产品线。

## 隔离承诺

受管 GPU 节点仅运行 LunaNexa 节点代理、经审批的模型运行时容器、签名模型制品与基础设施遥测组件。节点内不存放 MoonSuite 代码仓库、应用二进制文件、业务包清单、领域表结构、产品凭据或面向终端用户的应用状态。

推理请求的载荷必然包含需要模型处理的业务文本或媒体内容。LunaNexa 严格区分结构隔离与载荷处理：结构隔离不可突破，载荷则坚持最小化原则，附带策略标签并全程加密传输，默认不写入日志，仅在显式策略许可下留存。

## 技术选型与架构

- 控制面与节点端核心代码：MoonBit 原生目标（native）。
- 并发 I/O：`moonbitlang/async`。
- 系统集成：官方 `moonbitlang/x` 包及必要的薄原生适配层。
- 运营端界面：Rabbita，直接复用 API 层的强类型路由与状态契约。
- 运行时边界：文本推理限定签名且摘要锁定的 LunaFlux，媒体推理采用另行审批的运行时。
- 持久化基础设施：按部署环境指定模型源（首个配置采用 `/data/models`），搭配标准 OCI 镜像仓库、PostgreSQL 与 Prometheus 兼容遥测栈，不另起新轮子。

首期生产配置刻意不包含批处理任务子系统与自动扩缩容。旧版主机访问指令虽仅指定单个主体与单台节点，但订单本身不受单节点限制。新版交付预留会整组锁定所选节点集合。已分配节点仅拉取所需的已审批模型，而经过校验的空闲公共缓存遵循独立保留策略。

## 已部署站点

- 客户门户：<https://suanli.kechuangfuwu.com:8443/user/>
- 管理门户：<https://suanli.kechuangfuwu.com:8443/mana/>
- 文档站点：<https://suanli.kechuangfuwu.com:8443/docs/>

产品评审与验收请直接使用上述线上站点。独立浏览器演示页及 `?demo=1` 模式均已下线。内部 `enterprise` 与 `console` 构建包分别对应客户门户与管理门户。

## 核心可执行组件与入口

原生可执行程序位于以下目录：`cmd/control`、`cmd/node`、`cmd/lease-helper`、`cmd/lease-helper-client`、`cmd/cli`、`cmd/benchmark`、`cmd/evidence`、`cmd/recovery` 与 `cmd/qr-trial`。其中二维码工具可基于公开企业门户地址生成可打印的访客试用 SVG，用法见 [访客 Wi-Fi 二维码试用指南](docs/QR_TRIAL.md)。

前端与桌面入口分布如下：

- 运营控制台：`cmd/console`（Rabbita）
- 企业客户门户：`cmd/enterprise`
- 同站 WebIDE：`cmd/workbench`（支持一键免厂商绑定跳转至管理员审批的桌面 WebIDE）
- 编辑器客户端扩展：`extensions/vscode`

所有入口均对接同一套中央 API 与共享契约，详见 [企业门户指南](docs/ENTERPRISE_PORTAL.md) 与 [工作空间指南](docs/WORKSPACES.md)。经审批的 WebIDE 目录可并列暴露个人 MoonDesk、MoonRobo、MoonTown 工作空间及绑定交付的 ComfyUI，各产品仍在各自锁定镜像中独立运行。Lepusa 可按 [macOS 桌面端指南](docs/MACOS_DESKTOP.md) 中的发布流程，将同一套中心托管界面打包为可下载的 Operator 与 Enterprise 两款 macOS 应用。

控制器启动时要求部署方注入密钥值与不可变的运行时及模型摘要。节点台账读取自宿主机持有的 JSON 文件，每台已注册节点均持有各自静态哈希存储的节点凭据。

仓库还包含确定性临时测试替身 **LunaFide**，位于 `testsupport/lunafide`，配套原生 JSONL 场景执行器位于 `cmd/lunafide`。它显式标记为 `TestOnly` 且 `production_ready=false`，严禁替代经审批的身份认证、电子签章、支付或税务发票服务商。

## 本地校验与测试

全新检出仓库后，先借助 FontTools 4.60.2 生成锁定版本的浏览器字体：

```sh
moon run scripts/install-open-contract-fonts.mbtx -- "$PWD" /path/to/fonttools
```

随后运行完整的仓库准入检查脚本：

```sh
sh scripts/release-gate.sh
```

该脚本覆盖原生代码格式化与静态检查、原生测试套件、JavaScript 控制台检查，以及依赖、部署镜像、密钥泄露、接口契约与公开响应扫描。它仅验证软件仓库基线，不涵盖物理集群部署配置或具名人工发布审批。

仅运行原生检查与完整测试套件时，执行以下命令：

```sh
moon info
moon fmt
moon check --target native --deny-warn
moon run scripts/test-native.mbtx
```

原生测试执行器会编译四个核心 CLI 可执行文件，加载仓库内置夹具与临时证据目录，并在失败时保留现场证据。可通过 `LUNANEXA_NATIVE_TARGET_DIR` 指定独立构建目录，通过 `LUNANEXA_NATIVE_JOBS` 调整并发数（默认 2）。如果当前工具链的直出原生编译器在 API 测试上耗时较长，可设置 `MOONBIT_NEW_NATIVE=0` 切换至原生 C 后端。

在缺少 DGX 物理硬件的本地环境，运行 `sh scripts/four-node-simulation.sh` 可演练四节点行为，覆盖独立节点身份、签名协调、严格运行时路由、排队、故障、排空、重启以及一键单节点分配路径。其刻意限定的硬件与性能边界见 [仿真测试指南](docs/SIMULATION.md)。

运行 `sh scripts/production-fault-simulation.sh EVIDENCE_DIRECTORY` 可执行组合式合成故障演练。输出摘要会显式标注真实 mTLS、容器引擎、DGX 硬件、热管理及人工审批各项均为 false。

## 本地制品离线录入

可以从单个本地制品文件生成 Candidate 模型草稿，自动计算 SHA-256 与精确字节大小，再复用已保存的注册表评审与请求提取流程，具体步骤见 [本地制品录入快速上手](docs/LOCAL_ARTIFACT_INTAKE_QUICKSTART.md)。该命令完全离线，不会上传、注册、审批或执行模型。

## 核心文档索引

### 产品契约与架构设计

- [产品契约（Product Contract）](docs/PRODUCT_CONTRACT.md)
- [系统架构](docs/ARCHITECTURE.md)
- [架构决策记录](docs/DECISIONS.md)
- [分阶段实施计划](docs/PLAN.md)
- [后续 P0/P1/P2 扩展与产品发布计划](docs/FUTURE_EXPANSION_PLAN.md)
- [下一线程交接文档](docs/IMPLEMENTATION_HANDOFF.md)
- [LunaNexa 源码课程手册](docs-site/README.md)

### 平台运行、部署与身份认证

- [拓扑中立部署指南与具名硬件配置](docs/DEPLOYMENT.md)
- [管理平面与一键模型服务](docs/MANAGEMENT_PLANE.md)
- [PostgreSQL 管理数据库](docs/DATABASE.md)
- [平台身份配置](docs/PLATFORM_IDENTITY.md)
- [管理员、企业、本地与固定配置权限](docs/SETTINGS_AUTHORITY.md)
- [生产就绪度与对抗测试记录](docs/PRODUCTION_READINESS.md)
- [LunaFlux 运行时资质验证](docs/LUNAFLUX_RUNTIME_QUALIFICATION.md)
- [配置签名 LunaFlux 文本路由](docs/LUNAFLUX_NODE_ROUTE.md)
- [Ascend 310P3 临时算力资质验证](docs/ASCEND_310P3_TEMPORARY_COMPUTE.md)
- [四节点功能仿真](docs/SIMULATION.md)

### 企业门户、商业治理与独占租用

- [企业门户与租约流程](docs/ENTERPRISE_PORTAL.md)
- [自助组织创建与机器订购](docs/SELF_SERVICE_MACHINE_ORDERING.md)
- [独占节点交付规范](docs/EXCLUSIVE_NODE_DELIVERY.md)
- [独占 DGX 节点租约](docs/EXCLUSIVE_NODE_LEASES.md)
- [独占租约生产用例矩阵](docs/EXCLUSIVE_LEASE_USE_CASES.md)
- [开发者工作空间与集成](docs/WORKSPACES.md)
- [访客 Wi-Fi 二维码试用](docs/QR_TRIAL.md)
- [macOS 桌面端发布指南](docs/MACOS_DESKTOP.md)
- [商业控制平面（成本中心与电子协议）](docs/research/suanli/COMMERCIAL_CONTROL_PLANE.md)
- [商业、技术与资质服务扩展](docs/COMMERCIAL_AND_QUALIFIED_SERVICES.md)
- [Suanli 文档调研与适用性评估](docs/research/suanli/README.md)

### 离线工具与运营分析快速上手

- [离线模型目录 CSV 录入与注册草稿](docs/MODEL_INTAKE_QUICKSTART.md)
- [编辑已保存模型目录并生成后继版本草稿](docs/MODEL_CATALOG_EDIT_QUICKSTART.md)
- [本地制品录入快速上手](docs/LOCAL_ARTIFACT_INTAKE_QUICKSTART.md)
- [离线用量分析与成本分摊](docs/USAGE_EXPLORER_QUICKSTART.md)
- [按时间线分析已保存用量](docs/USAGE_TIMELINE_QUICKSTART.md)
- [外部参考号与已保存用量及成本对账](docs/USAGE_CORRELATION_QUICKSTART.md)
- [对比已保存用量快照](docs/USAGE_CHANGES_QUICKSTART.md)
- [合并重叠用量采集记录](docs/USAGE_CONSOLIDATION_QUICKSTART.md)
- [离线候选费率成本测算](docs/USAGE_PRICE_QUICKSTART.md)
- [离线算力集群台账浏览](docs/FLEET_EXPLORER_QUICKSTART.md)
- [对比已保存模型声明与单台集群设备](docs/MODEL_FLEET_QUICKSTART.md)
- [离线已保存部署放置分析](docs/DEPLOYMENT_EXPLORER_QUICKSTART.md)
- [离线集群采集历史对比](docs/FLEET_HISTORY_QUICKSTART.md)
- [重复基准并发扫描分析](docs/BENCHMARK_SWEEP_QUICKSTART.md)
- [基准延迟与排队分布分析](docs/BENCHMARK_DISTRIBUTION_QUICKSTART.md)
- [分组多轮基准 CSV 录入](docs/BENCHMARK_GROUPED_CSV_QUICKSTART.md)
- [离线运营容量规划工作台](docs/CAPACITY_PLANNING.md)
- [审阅并导出近期客户端请求活动](docs/CLIENT_ACTIVITY_REPORT_QUICKSTART.md)
- [将生成文本作为本地选区替换审阅](docs/REVIEWED_SELECTION_REPLACEMENT.md)
