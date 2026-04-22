# Alluxio Interview Kit

这套材料把 Alluxio Hands On 面试题转成可执行的面试包，目标是两件事：

- 在 AWS 上快速准备 3 台可用于面试的节点
- 为面试官提供统一的评分、引导和故障模拟方法

## 目录

- `terraform/`: 创建 3 台 EC2、磁盘、基础安全组和输出信息
- `scripts/provision_interview_env.sh`: 一键读取 tfvars 中 AK/SK 并执行 init/apply
- `scripts/destroy_interview_env.sh`: 一键读取 tfvars 中 AK/SK 并执行 destroy
- `scripts/post_interview_cleanup.sh`: 面试结束后销毁资源并清理本地状态文件
- `scripts/inject_faults.sh`: 面试中途模拟网络、磁盘、CPU 瓶颈
- `docs/team-self-service-manual.md`: 可直接转交同事的自助开通/销毁手册
- `docs/interviewer-scorecard.md`: 面试官评分量表
- `docs/candidate-guide-template.md`: 候选人下发模板

## 对内交付建议

如果要直接交付给内部同事，优先转发以下文件：

- `docs/team-self-service-manual.md`（主手册）
- `docs/candidate-guide-template.md`（给候选人的任务说明模板）
- `docs/interviewer-scorecard.md`（面试官打分模板）

## 环境设计

默认准备 3 台节点，建议规格如下：

- 实例类型：`t3.2xlarge` 或更高
- 操作系统：Ubuntu 22.04 LTS
- 系统盘：50 GiB
- 数据盘：100 GiB
- 网络：三节点内网互通，安全组内部全放通

初始化脚本会完成以下动作：

- 安装 Java 11、Java 17、Python 3、Docker、Containerd、git、iproute2、fio、stress-ng、iperf3
- 配置主机名与 `/etc/hosts`
- 格式化并挂载数据盘到 `/data`
- 创建 `/opt/alluxio-test/`、`/opt/pkg/`、`/data/models/qwen/`
- 可选：从 S3 拉取 Alluxio 安装包、License、RunAI 依赖和模型下载材料

## 使用方法

### 1. 准备变量

在 `terraform/` 下创建 `terraform.tfvars`，默认只需要填写 AK/SK：

```hcl
aws_access_key = "AKIAxxxxxxxxxxxxxxxx"
aws_secret_key = "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
```

其余资源会自动处理：

- 自动创建 VPC、子网、路由表和安全组
- 自动生成 SSH keypair，并把私钥写到 `terraform/alluxio-interview.pem`
- 自动探测当前出口公网 IP，并仅对该地址开放 SSH
- 自动选用 Ubuntu 22.04 最新可用 AMI

如果你已经把包放在 AMI 或自定义镜像里，安装包相关的 S3 地址可以不填。

### 2. 拉起环境

```bash
cd 面试/aws-interview-kit
chmod +x scripts/*.sh
./scripts/provision_interview_env.sh
```

输出会包含三台节点的公网 IP、私网 IP、SSH 示例和本地私钥路径。

如果你希望无交互执行：

```bash
./scripts/provision_interview_env.sh --auto-approve
```

### 3. 销毁与清理

销毁云端资源：

```bash
./scripts/destroy_interview_env.sh --auto-approve
```

销毁并清理本地 Terraform 状态与私钥文件：

```bash
./scripts/post_interview_cleanup.sh --auto-approve
```

如需保留私钥（例如用于审计），增加 `--keep-key`。

### 4. 候选人面试前检查

建议在面试开始前逐项确认：

- 三节点 SSH 可达
- 本地已生成 `terraform/alluxio-interview.pem`
- `/etc/hosts` 已包含 `node1`、`node2`、`node3`
- `/data` 已成功挂载
- `/opt/alluxio-test/` 已放置安装材料
- 候选人账号具备 sudo 权限

## 建议的面试流程

1. 候选人领取三台机器与引导文档。
2. 候选人完成任务 1-3：对象存储 HA、K8s 集群、Alluxio on K8s 与挂载验证。
3. 候选人完成任务 4-5：Alluxio 三项代表性功能展示、RunAI 模型或数据加载冷/热读对比。
4. 面试中后段运行 `scripts/inject_faults.sh` 触发附加题（排障与调优）。
5. 面试官按评分卡记录证据和扣分点。

## 注意事项

- 这套模板默认只负责基础环境和资源交付，不替代候选人手动搭建核心组件。
- 本轮题目明确禁止使用 AI 工具进行直接托管部署，重点考察候选人手动部署与原理理解能力。
- 如果自动探测公网 IP 失败，可以手动补 `admin_cidr_blocks`。
- 如果你明确允许 `kubeadm`，建议在候选人引导文档里写清楚，但仍不要提供一键集群脚本。
- 如果需要 Amazon Linux 2023，请调整 Terraform 中的 AMI 逻辑，并同步修改初始化脚本中的包管理命令。
- AWS CLI 默认 region 如果不是 `ap-southeast-1`，请在查询命令中显式增加 `--region ap-southeast-1`，避免“实例不存在”的误判。