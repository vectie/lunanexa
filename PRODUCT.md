# LunaNexa

<!-- impeccable:product-schema 1 -->

## Platform

web

## Users

企业成员使用算力、模型和应用。企业管理员管理本企业的成员、授权和预留服务。租用、签约和财务操作由相应角色完成。平台运维负责公共服务、集群、交付和故障定位。个人体验用户不必先有企业。

## Product Purpose

让已获授权的人在自己的工具里用上服务。第一条要做顺的路径是企业成员选择模型、接入客户端、确认调用成功。用户端保留「算力」「模型」「应用」三个一级入口。

## Positioning

LunaNexa 统一管理公共、企业预留与外部供应方提供的模型服务。同一个模型名可以对应不同的服务和费用。用户选择的服务、密钥权限、执行归属和结算必须一致。

## Operating Context

正式入口为 [用户端](https://suanli.kechuangfuwu.com:8443/user/)、[运维端](https://suanli.kechuangfuwu.com:8443/mana/) 和 [文档](https://suanli.kechuangfuwu.com:8443/docs/)。门户使用 Rabbita，控制面使用 MoonBit。支持中英文。体验数据只用于测试。

## Product Principles

- 首屏让用户看懂当前状态和下一步。技术参数按需展开。
- 操作归有权处理的人。费用、权限变化、停机和不可逆后果在确认前可见。
- 复用有效授权。不能用换密钥解决停机，也不能因服务同名自动改用另一资源池。
- 区分运行状态、平台实测和客户实际使用。缺少证据时保留未知。打开或刷新页面不发起推理。

## Evidence on Hand

本页记录长期产品约束。具体行为以[产品契约](docs/PRODUCT_CONTRACT.md)为准。[界面重设计与验收](docs/UX_REDESIGN_PLAN.md)、[两端页面台账](docs/PORTAL_SIMPLIFICATION.md)与[服务连续性验收](docs/SERVICE_CONTINUITY.md)区分已实现行为和待验证场景。
