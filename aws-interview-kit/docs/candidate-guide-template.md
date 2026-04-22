# Alluxio Hands On 面试者须知

## 机器信息

- Node1: `<填写公网 IP>` / 内网 `node1`
- Node2: `<填写公网 IP>` / 内网 `node2`
- Node3: `<填写公网 IP>` / 内网 `node3`
- 登录方式：`ssh <user>@<ip>`

三台机器已经完成基础依赖预装，并已配置内网互通与 `/etc/hosts`。

## 预置软件与资料

- Alluxio 3.7 安装包与 License：`/opt/pkg/` 或 `/opt/alluxio-test/`
- RunAI 相关依赖：`/opt/alluxio-test/`
- AI 模型：`/data/models/qwen/`

## 你的任务

### 任务 1：部署高可用对象存储

- 在 3 台节点部署 Ceph 或其他开源对象存储
- 验证管理节点故障下的可用性
- 完成 bucket 创建、上传、下载和一致性验证

### 任务 2：部署 Kubernetes 集群

- 部署 Master + Node
- 保证 `kubectl get nodes` 全部 Ready
- 配置并验证 CNI 网络通信正常

### 任务 3：在 Kubernetes 中部署 Alluxio

- 部署最新版本 Alluxio
- 验证 coordinator、worker 运行正常
- 挂载对象存储并验证数据可见
- 提供日志或监控（Dashboard/Prometheus/Grafana）证明运行状态

### 任务 4：Alluxio 功能展示

- 阅读 Alluxio 官方文档并自选 3 项代表性能力
- 每项能力都要设计测试与展示用例
- 提供执行结果和截图，证明能力有效

### 任务 5：RunAI 加载性能测试

- 基于 RunAI 框架设计模型或数据集加载脚本
- 至少包含必要的 metrics 采集逻辑
- 对比 Alluxio 冷读与热读加载速度
- 结合日志分析 Alluxio 运行情况

### 附加题：排障与调优

- 面试过程中可能会出现网络、磁盘、CPU 或 JVM 层面的性能问题
- 请说明你的排查步骤、使用的工具，以及你的调优依据

## 限制条件

- 禁止使用 AI 工具进行直接托管部署
- 禁止使用完整一键部署脚本直接交付最终结果
- 允许使用 `kubeadm`
- 重点考察手动配置能力、原理理解和排障方法
- 请使用提供的 Alluxio 3.7 EE License

## 建议交付方式

- 每完成一个关键阶段，请现场演示或截图
- 重点展示：架构图、关键配置、验证命令、监控指标与故障定位过程

## 建议操作顺序

1. 先确认三节点时间同步、主机名解析和磁盘挂载状态。
2. 先完成对象存储 HA，再搭建 Kubernetes。
3. 在 K8s 中部署 Alluxio 并完成挂载与监控验证。
4. 再做三项功能展示和 RunAI 冷/热读对比测试。
5. 最后进入附加题排障与调优。