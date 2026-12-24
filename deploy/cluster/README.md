# 集群形态的一键部署

> 仓库中的 `cluster.json` 和其他带 `example.com`、`192.0.2.0/24`、
> `198.18.0.0/15` 或 `203.0.113.0/24` 地址的清单均为脱敏样例，不能直接部署。
> 将现场参数保存在仓库外或被忽略的 `deploy/local/` 下，审核后用
> `one-click.sh --manifest /path/to/site-cluster.json` 显式传入。脚本会拒绝样例地址。
> 不要把真实节点 IP、GPU UUID、账户主体或凭据提交到 Git。

这份目录是 LunaNexa **唯一**的集群部署入口。它取代此前散落在管理节点家目录里的一堆
一次性脚本（`enroll-sparks.py`、`label-sparks.py`、`roll-node-r4*.sh`、`import-r4-local.sh`、
`switch-cx7-addr.sh`、`rebuild-control-image.py`……），那些脚本里有大量已经过期的副本，
而且互相矛盾。

## 一种形态，没有第二种

| 维度 | 这一版的唯一取值 | 为什么不是别的 |
| --- | --- | --- |
| 节点 agent 载体 | 每节点一个 `Deployment`（`lunanexa-node-agent-<node>`） | `DaemonSet` 无法给每个节点挂不同的 inventory / runtime 配置；`deploy/node-daemonset.yaml` 属宿主机文件形态，本集群不用它 |
| 运行时后端 | `LUNANEXA_RUNTIME_BACKEND=kubernetes` | 运行时由 Kubernetes API 拉起，宿主机上不需要任何容器引擎；现场宿主机只有 docker，而镜像里连 `sh` 都没有，OCI 形态在这套部署里从来不成立 |
| 容器引擎 | **无** | 上面的后果。OCI 形态（`deploy/lunanexa-node.env.example` + `deploy/systemd/lunanexa-node.service`）是宿主机形态，本集群不使用 |
| 节点身份 | `ServiceAccount/lunanexa-node` | 原来仓库里另有一个 `lunanexa-managed-node`，而集群里从来只存在前者 |
| 运行时命名空间 | `lunanexa-managed-runtime` | 文档里出现过第三种拼法 `lunanexa-runtimes`，已统一 |
| 每节点配置 | ConfigMap：`lunanexa-node-inventory-<node>`、`lunanexa-node-runtime-<node>` | 宿主机形态把这些放在 `/etc/lunanexa` 的 hostPath 里，那种形态本集群不用 |
| 集群描述 | `deploy/cluster/cluster.json` | 节点清单、CX7 配对、fabric 地址、镜像标签、运行时参数都在这一个文件里 |

## 模型流量分离

同一台管理机可以有三个地址。以下均为文档示例，现场值留在仓库外。

| 流量 | 接口 | 验收 |
| --- | --- | --- |
| 控制、心跳、Kubernetes API | `.173` | 主路由和控制代理保持不变 |
| 魔搭等公网 HTTPS 下载 | `.174` | CDN 返回包和导入文件增量同时出现 |
| 管理机向计算节点分发已核验的模型 | `.175` | Agent 拉取真实制品时核对发送接口、接收字节和摘要 |

### 公网下载

仅适用于单个运行中的 `lunanexa-model-source` Pod、IPv4、同机 CNI 网桥和
Flannel 出口伪装。路由选择早于源地址转换，单靠按宿主机源地址分表会漏掉
Pod。先核对下载口已有源路由和独立的默认路由表，集群网段规则优先于
下载规则，优先级 10170 和 10171 空闲。不要修改全机默认路由。
在管理机上用独立网络命名空间做测试，再安装以下文件。

```sh
cd deploy/cluster
sh model-source-route-test.sh
sudo install -d /usr/local/libexec /etc/lunanexa
sudo install -m 755 model-source-route.sh /usr/local/libexec/lunanexa-model-source-route
sudo install -m 644 lunanexa-model-source-route.service lunanexa-model-source-route.timer /etc/systemd/system/
sudo install -m 600 /path/to/site-route.env /etc/lunanexa/model-source-route.env
sudo systemctl daemon-reload
sudo systemctl start lunanexa-model-source-route.service
sudo systemctl enable --now lunanexa-model-source-route.timer
```

站点文件需指定以下值。网桥、命名空间和规则起始优先级可分别用
`MODEL_POD_BRIDGE`、`MODEL_NAMESPACE` 和 `MODEL_DOWNLOAD_PRIORITY` 覆盖。

```ini
MODEL_DOWNLOAD_DEVICE=example-ingest
MODEL_DOWNLOAD_IP=192.0.2.174
MODEL_DOWNLOAD_TABLE=174
MODEL_MANAGEMENT_NODE=example-node
```

规则只匹配已识别 Pod 从网桥进入的 TCP 443。专用表失效时第二条规则
拒绝该流量。定时器约每 15 秒重新识别 Pod。新 Pod 获得 IP 到规则生效之间
有时间差，须同时安装下方的下载前检查，防止走控制口。
若出现多个运行副本或 Pod 迁往其他节点，先停下载并检查拓扑。检查命令
在管理机 root shell 运行，站点配置应只含受信任的赋值。

```sh
set -a
. /etc/lunanexa/model-source-route.env
set +a
export KUBECONFIG=/etc/rancher/k3s/k3s.yaml
/usr/local/libexec/lunanexa-model-source-route check
```

在管理机上用常驻运维用户安装检查服务。该用户需要能列出本命名空间的
Pod，用户服务使用 `~/.kube/lunanexa-management`。确认退出登录后用户
定时器仍在运行。站点文件与上方一致，只含网卡、地址、路由表和节点参数。
确认容器的运行用户可读取挂载目录中的 ready 文件。

```sh
cd deploy/cluster
export MODEL_ROUTE_RECEIPT_DIR="$HOME/.local/share/lunanexa/model-source-route"
install -d "$HOME/.local/libexec" "$HOME/.config/lunanexa" "$HOME/.config/systemd/user" "$MODEL_ROUTE_RECEIPT_DIR"
install -m 755 model-source-route.sh "$HOME/.local/libexec/lunanexa-model-source-check"
install -m 600 /path/to/site-route.env "$HOME/.config/lunanexa/model-source-route.env"
install -m 644 lunanexa-model-source-check.service lunanexa-model-source-check.timer "$HOME/.config/systemd/user/"
systemctl --user daemon-reload
systemctl --user enable --now lunanexa-model-source-check.timer
loginctl show-user "$USER" -p Linger
```

检查服务约每 10 秒验证一次网卡、路由和禁止回退的规则，成功后原子写入
Pod UID 和时间。下载器在请求清单、分段和跳转前检查这两个值，缺失、
UID 不匹配或达到 45 秒会等待。目录只读挂载，不能用单文件 subPath。
无专用下载口的集群可继续使用通用清单。在多网卡站点，首次发布前先
准备好该目录，使用以下补丁将镜像与路由检查一起生效。后续发布也要保留。

```sh
export KUBECONFIG="$HOME/.kube/lunanexa-management"
set -a
. "$HOME/.config/lunanexa/model-source-route.env"
set +a
: "${MODEL_MANAGEMENT_NODE:?set the management node hostname}"
: "${MODEL_ROUTE_RECEIPT_DIR:?set the local receipt directory}"
: "${MODEL_SOURCE_IMAGE:?export the pinned registry image with @sha256 digest}"
export MODEL_SOURCE_IMAGE
patch=$(envsubst < model-source-ingress-patch.yaml.tmpl)
kubectl -n lunanexa patch deployment lunanexa-model-source --type=strategic --patch "$patch" --dry-run=server
kubectl -n lunanexa patch deployment lunanexa-model-source --type=strategic --patch "$patch"
kubectl -n lunanexa rollout status deployment/lunanexa-model-source
```

队列由单个进程持有，更新采用 Recreate。进程内默认两个任务并行，
`LUNANEXA_MODEL_SOURCE_WORKERS` 可设为 1–16。单文件顺序写入，断线、
短读、408、429 和 5xx 按已写长度重发 Range，每段最多重试 8 次。
两个任务各自顺序下载，后台共用一个校验任务，避免机械盘同时读多份权重。
下载器写完并关闭文件就能接着下载下一份。校验队列只保存路径和文件信息。
重启按落盘长度继续传输，之前写完的文件同时在后台复核。字节进度包含已落盘的
部分，文件数只统计本次通过校验的完整文件。字节已齐、校验未结束时显示校验中。
只有全部文件都与魔搭清单的 `Sha256` 一致才会发布。带旧内容的文件校验失败时，
仅该文件从头重取一次，仍然不匹配就停止发布。取消任务会保留断点。

验收时对比校验过程中两条导入的文件增量与下载口、控制口的 RX 增量。更新
下载器会短暂重连，从运维界面确认原任务继续增长即可，无需取消或重新导入。

回滚时先停止导入，确认没有进行中的传输。用运维用户执行
`systemctl --user disable --now lunanexa-model-source-check.timer`，
停止对应的检查服务并移除 `$MODEL_ROUTE_RECEIPT_DIR/ready`。
在上方 root shell 停用路由定时器并移除该脚本记录的规则。

```sh
systemctl disable --now lunanexa-model-source-route.timer
systemctl stop lunanexa-model-source-route.service
/usr/local/libexec/lunanexa-model-source-route remove
```

### 内网分发

默认清单仍通过 `127.0.0.1:18080` 访问控制服务和制品。要分离制品流量，
先在分发地址准备仅供节点访问的 HTTPS 入口，证书匹配专用域名，保留
`/v1/artifacts/` 的节点认证、授权和 Range 续传。网络策略仅允许指定
Agent 访问该地址的 TCP 443，保留原控制策略。不要把该路由暴露到公网。
在站点清单顶层设置以下字段，再通过原有流程仅更新目标节点。

```json
{
  "modelDistribution": {
    "address": "192.0.2.175",
    "tlsName": "weights.example.com"
  }
}
```

渲染器只在节点 Pod 内固定该域名，并修改 `LUNANEXA_ARTIFACT_ENDPOINT`。
控制代理不变。设置错误会阻止渲染，制品端点不可达时不会回退到控制代理。
渲染器不会自动创建入口或放宽网络策略。以真实分发验收，测试流只能验证链路。
回滚时删除整个 `modelDistribution` 字段并重新渲染、更新相同的节点。

## 用法

脚本在**管理节点**上、从本仓库的 checkout 里运行，执行用户需要能 sudo。
请先安装 MoonBit 和 OpenSSL。可在仓库根目录运行 `moon run scripts/test-deployment-tools.mbtx`
离线检查清单、模型登记计划、浏览器入口和三种 OCI 打包流程。此命令无需集群或凭据。
`moon run scripts/model-registry.mbtx -- onboard --dry-run` 只读取本地管理入口，
显示待执行的许可证、核验、批准和别名操作。移除 `--dry-run` 会实际提交操作，
须先完成授权和证据审核。两种登记模式均可加 `--fixture 目录` 在离线样本上生成计划。
目录包含 `registry.json`，`adopt` 还需要 `imports.json`。
**改镜像、换工具链、重滚节点 agent 之前先看 [`docs/IMAGE_BUILD_AND_DEPLOY_SOP.md`](../docs/IMAGE_BUILD_AND_DEPLOY_SOP.md)**
—— 那份记录了这台集群上真正有效的命令、回滚方式，以及每条"看起来像别的问题"的报错。

```sh
# 只做体检，不改任何东西
bash deploy/cluster/one-click.sh --phases preflight

# 全流程（默认就是这些阶段，按顺序）
bash deploy/cluster/one-click.sh

# 只收敛一台节点
bash deploy/cluster/one-click.sh --phases config,rbac,apply --node spark-a001-00000001

# 先看会改什么
bash deploy/cluster/one-click.sh --dry-run
```

默认依次执行 `preflight`、`build`、`images`、`config`、`registry`、`rbac`、`apply` 和
`verify`。变更 GPU 分配方式后，先执行 `config` 重新生成运行时和权限清单，再执行 `rbac`。

`--credentials FILE`（默认 `~/lunanexa-cluster-credentials.json`）放 sudo 口令，
**不在仓库里**；`cluster.json` 里不含任何口令。渲染结果留在
`/tmp/lunanexa-cluster/current/rendered/`，可直接 review。

所有阶段幂等：重复运行不会轮换已有凭据、不会重建已有的 Secret、不会重复声明地址。

## 三个阻塞的根因与处理

**1. GPU 由 NVIDIA 设备插件分配**

本集群使用 `devicePluginResource: nvidia.com/gpu` 和 `runtimeClassName: nvidia`。
`preflight` 检查节点上报的扩展资源。开启时间切片时，上报份额可以多于物理卡数。
运行时通过 `NVIDIA_VISIBLE_DEVICES` 选择已签名分配的设备。节点角色只获得 Pod 和
NetworkPolicy 所需权限。整机预留清单保留 NVIDIA 设备插件的豁免。

配置格式仍要求填写 `deviceClassName`。在设备插件模式下，该字段不参与设备分配。
仅在其他集群已安装且验证 DRA 驱动和设备类时，才可省略 `devicePluginResource`。
此时渲染器会一并生成 ResourceClaimTemplate 权限。

**2. 节点镜像重建不了（已修）**

三件事让它不可重建，现在都补上了：

- **缺源码**：`lunanexa-loopback-proxy` 这个 sidecar 在镜像里存在、仓库里没有源码；
  现场只有一份没提交的 `~/lunanexa-loopback-proxy.c`。现在
  `cmd/loopback-proxy/` 有实现（MoonBit + 一个半关闭用的 C stub）和测试。
- **缺打包脚本**：镜像怎么打只存在于 `~/pkg-node-image-r4.sh`。现在
  `deploy/cluster/build-node-image.sh` 是同一套流程（单层 rootfs：agent 二进制、
  代理、nvidia-smi、宿主机 glibc/NSS/NVML、ca 证书、passwd/group/nsswitch），
  只是参数化并进了仓库。
- **缺可复现的构建环境**：4 台里只有 **.176** 还留着完整 arm64 工具链
  （`~/moon` 含 core bundle）和 `~/src`。`stage-and-build-node.sh` 能把工具链、
  mooncakes 快照、libpq deb 从管理节点铺到任意一台 Spark 并完成构建；
  .178 上这次就是这么铺的（注意工具链 tar 不能 `--strip-components`，
  否则 core bundle 会被剥掉、报 `Cannot load the core file`）。

**3. 控制面地址会漂（已消）**

运行时的 NetworkPolicy 原来只能点名控制面的 **Pod IP**（控制面不是 host network，
这个地址每次重建都变）。既然策略的意图是"只有控制面能进来"，现在改用
**namespaceSelector**（`kubernetes.io/metadata.name: lunanexa`），地址可以完全不给；
两者同时给也支持（集群外的控制器用得上）。`controller_addresses` 因此不再必须非空
——只要有一个 peer 就够，两个都没有才会被拒。

## 还有一件与平台无关、但同样会拦住"真的跑起来"的事

kubelet **拉不到私有 registry**（`lunanexa-registry-private` 的 NetworkPolicy 只放行控制面
Pod 与 staging）。所以任何要作为 `assignment.runtime` 起来的模型运行时镜像，都必须像节点
agent 镜像一样**先在节点上本地导入**。`images` 阶段已经有这套导入逻辑（节点镜像走的就是
它），但"把某个模型运行时的镜像导到该链路的每台节点"还没有对应的阶段，因为目前还没有
这样一个镜像存在。这是让平台真的服务一个模型之前必须补的一步。

## 仍然没做的

- 半关闭：MoonBit 的 socket API 表达不了 `shutdown(SHUT_WR)`，`cmd/loopback-proxy`
  为此带了一个 24 行的 C stub。这是仓库里第三个同类 stub（另两处在
  `workspace/webide`、`cmd/identity-gateway`）。

## 私有 registry（`registry` 阶段）

集群里一直有一个 registry（`lunanexa-registry`，ClusterIP `198.18.2.245:5000`，TLS 由私有 CA 签），
但**没有任何节点能用它**：放行策略里写的是 `192.0.2.180/32` 和 `10.42.1.0/32`——两个已经不存在的
节点地址；节点上也没有信任材料。于是所有镜像都靠 scp + `ctr images import` 送过去。

`registry` 阶段一次把这条路易主：

1. **放行按 Pod 网段**（`registry-pull.yaml`，`10.42.0.0/16`）。原因是 kube-proxy 对集群内源地址
   不做 masquerade：registry 看到的源地址是**客户端节点的 flannel 地址**（`10.42.<node>.0`），
   不是节点的 LAN 地址。按地址逐个列，就是它上次腐烂的原因；写网段则新增节点自动成立。
   代价要说清楚：registry **没有鉴权**，这条策略就是唯一的访问控制，放开网段等于放开给集群里
   所有 Pod。要按租户收紧，得先给 registry 加认证。
2. **每台节点的信任与解析**：装 CA 到 `/etc/rancher/k3s/lunanexa-registry-ca.crt`，
   在 `/etc/hosts` 里钉 ClusterIP（kubelet 在节点上解析，不走 CoreDNS），
   用渲染出来的 `registries.yaml` **整体重写**（原来的做法是追加，会在已有 `configs:` 的文件里
   产生第二个同名顶层键，YAML 就废了），然后重启 `k3s-agent`。
3. **发布平台自己的镜像**并把节点 agent 切到 registry 引用（`lunanexa/node:20260920-arm64-r5`
   现在是从 registry 拉的，不再是 tarball）。
4. **验证**：删掉节点本地副本后真的从 registry 拉一次，四台都过。

一个坑记在这里：`ctr` 不读 k3s 的 `registries.yaml`，它要的是 k3s 生成出来的
`certs.d` 目录（`--hosts-dir /var/lib/rancher/k3s/agent/etc/containerd/certs.d`），
否则 push/pull 会报 `x509: certificate signed by unknown authority`。

## 模型列表（`moon run scripts/model-registry.mbtx -- adopt`）

控制台的模型列表读的是 `GET /v1/registry`，而 `/data/models` 里的 15 个模型只进到了
model-source 的 import 存储（都是 `Verified`），**从未被 adopted**，所以列表里只有 2 个。
另外控制台两个地方各写了一份 adopt 判定，`ui` 那份接受 `modelstore://`、`cmd/console` 那份
只接受 `s3://`——按钮渲染出来了，点下去必然被拒。现在判定只有 `ui` 一份（`pub fn
model_import_adoptable`），`cmd/console` 调用它。

`moon run scripts/model-registry.mbtx -- adopt` 用**控制台按钮调用的同一个端点**把这 17 个已验证 import 走完
adopt（每个的 license 用 store 从上游仓库记下来的真实值，显存下限用 store 校验过的字节数），
registry 里因此有 19 个模型 id。它**不做** license 接受、verification、evaluation、approval——
那四步要真凭据，编造比留白更糟。

## 模型与运行时：两条链在 UI 上闭环

模型链（控制台每一行都有按钮）：adopt → 接受 licence → 校验制品 → 批准 → 提升 alias。
运行时链：注册运行时档案（控制台表单）→ 注册目录模板 → 一键部署。

两个真实的拦路石都移开了：

1. **模板只承认 `s3://` 制品**，而平台自己的模型库里所有模型都是 `modelstore://` 修订版本，
   于是任何已采纳的模型都无法注册模板。`validate_template` / preflight 现在承认
   **两种搬运方式**：上游对象存储的 blob + 分离签名，或本控制面模型库里一个**已验证的修订版本**
   （它的 source manifest 就是签名主体，artifact 网关和节点都是这么处理的）。
2. **评测不再是中间审核门槛**。默认 `LUNANEXA_REQUIRE_MODEL_EVALUATION=0`；
   许可、制品验证与运维明确批准仍是必要步骤。没有真实评测记录的模型可以批准、
   提升 alias 并尝试部署，但不能声称已通过评测或达到性能目标。

当前默认行为：

- 批准只允许从 `Verified`（真做过校验）进入，`Candidate` 仍然批不了；
- 没有评测的 alias 提升，回执里的 `evaluation_id` 是**空字符串**；有真实通过的
  评测则保留其 ID，不能伪造背书；
- 计划阶段的证据同样跟随这个策略（否则会出现"批准了却规划不了"的自相矛盾）。

现场结果：**15 个模型**完成 licence → 校验 → 批准 → alias；registry 里 17 个 `Approved`、
16 个 alias。另外 2 个早期 import（`Qwen/Qwen3-0.6B`、`OpenBMB/MiniCPM5-1B`）在"校验制品"
这一步**被拒**（`SignatureRejected`：修订版本没有如实背书那个摘要）——那两个目录的字节和
清单对不上，闸门按设计拦住了它们。

运行时链现场结果：注册 `sm121` 的 lunaflux 档案 → 注册模板 `glm53-exl3-text:v2`
（artifact 是 `modelstore://Mia-AiLab/GLM-5.3-Flash-EXL3-TR3-4bpw`）→
**计划 `executable: true`**，落在 `spark-a001-00000001`。

节点上的 `runtimeNames` 现在是**运维声明**（`cluster.json` 里写明），不是节点的实测上报；
真实部署里这个字段由节点 agent 从宿主机读取。

## `runtime_names` 现在是测出来的，不是声明的

节点的 `runtime_names` 决定"这台机器能不能被安排上某个服务"。它一度是 `cluster.json`
里我手写的声明——那等于让平台按一句没有依据的话去放置服务。现在：

- `cluster.json` 里**不再有** `runtimeNames`；
- `one-click.sh` 的每个渲染入口都会问控制面要已注册的运行时清单，再逐台去看**该节点容器存储里
  到底有没有那个镜像**，要求**摘要完全一致**（渲染器和节点都用 `<name>@<image_digest>` 作为
  身份，只对仓库名不算数）；
- 结果写进 inventory，节点的心跳把它报上来。

为了让这个"事实"成立，`registry.pull` 列出节点在能被安排之前必须持有的镜像，
`registry` 阶段负责把它们拉下来。目前是 `moon/lunaflux:sha256-bec8730…`，四台都已持有。

（中途抓到过一次自己的假阳性：第一版只按仓库名匹配，而没测到东西时又回退到 `cluster.json`
里的声明——两处都已修掉，现在测不到就是空。）

## 与仓库其余部分的关系

- `deploy/node-kubernetes-rbac.yaml` 现在是这份脚本渲染的模板（`lunanexa-node` +
  `${RUNTIME_NAMESPACE}`），不再是另一套平行定义。
- `deploy/node-daemonset.yaml` 与 `deploy/lunanexa-node.env.example` 保留，但它们描述的是
  **宿主机形态**（凭据与清单在宿主机的 `/etc/lunanexa`），本集群不采用；两者的文件头都
  写明了这一点。
- `docs/CX7_PAIR_TOPOLOGY.md` 记录 CX7 配对能力的实现与现场状态，
  `docs/DEPLOYMENT.md` 是完整的产品级安装说明（含宿主机形态）。
