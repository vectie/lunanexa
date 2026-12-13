# LunaNexa

<!-- impeccable:product-schema 1 -->

## Platform

web

## Users

企业成员使用平台算力、各类模型以及工作应用。企业管理员负责本企业的成员权限与预留服务管理。租用、签约及财务操作由对应角色处理。平台运维负责公共服务维护、集群管理与故障定位。个人体验用户不必先绑定企业。

## Product Purpose

让已获授权的人在自己的工具里用上服务。第一条要做顺的路径是企业成员选择模型、接入客户端、确认调用成功。用户端保留「算力」「模型」「应用」三个一级入口。

## Positioning

LunaNexa 统一纳管公共模型、企业预留模型以及外部供应方的模型服务。同一个模型名可以对应不同的服务和费用。用户选择的服务、密钥权限、执行归属及结算账单必须保持一致。

## Operating Context

正式入口为 [用户端](https://suanli.kechuangfuwu.com:8443/user/)、[运维端](https://suanli.kechuangfuwu.com:8443/mana/) 与 [文档](https://suanli.kechuangfuwu.com:8443/docs/)。门户使用 Rabbita，控制面使用 MoonBit。界面支持中英文。体验数据只用于测试。

## Product Principles

- 首屏让用户看懂当前状态和下一步。技术参数按需展开。
- 操作归有权处理的人。费用变动、权限调整、停机影响以及不可逆后果在确认前可见。
- 复用有效授权。不能用换密钥解决停机，也不能因服务同名自动改用另一资源池。
- 区分当前运行状态、平台实测结果以及客户实际调用记录。缺少证据时保留未知。打开或刷新页面不发起推理。

## Evidence on Hand

本页记录长期产品约束。具体行为以[产品契约](docs/PRODUCT_CONTRACT.md)为准。[界面重设计与验收](docs/UX_REDESIGN_PLAN.md)、[两端页面台账](docs/PORTAL_SIMPLIFICATION.md)及[服务连续性验收](docs/SERVICE_CONTINUITY.md)分别记录当前上线行为与待验证场景。
