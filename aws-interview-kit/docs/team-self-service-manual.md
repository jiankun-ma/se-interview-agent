# Alluxio 面试环境自助使用手册（团队版）

这份手册用于内部同事自助开通和回收面试环境，目标是“谁用谁开，谁用完谁清”。

## 1. 适用范围

- 场景：Alluxio 架构师/高级运维实操面试
- 资源：AWS 3 台 EC2 + 独立 VPC/子网/安全组 + 临时 SSH keypair
- 默认机型：`t3.2xlarge`（8 vCPU / 32 GiB）
- 默认区域：`ap-southeast-1`
- 任务结构：对象存储 HA -> Kubernetes -> Alluxio on K8s -> 功能展示 -> RunAI 加载测试

## 2. 前置条件

本地机器需具备：

- Terraform >= 1.5
- AWS CLI
- 能调用 AWS API 的凭证（任选一种）

凭证方式 A：在 `terraform/terraform.tfvars` 填 `aws_access_key` / `aws_secret_key`

凭证方式 B：不填 tfvars 凭证，使用本机 `AWS_PROFILE` 或环境变量

## 3. 一次性准备

在仓库根目录执行：

```bash
cd se-interview-agent/aws-interview-kit
chmod +x scripts/*.sh
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
```

然后按需编辑 `terraform/terraform.tfvars`：

```hcl
aws_access_key = ""
aws_secret_key = ""

aws_region    = "ap-southeast-1"
instance_type = "t3.2xlarge"
```

说明：

- 凭证留空时，脚本会自动回退到本机 AWS 凭证
- `instance_type` 可改成更高规格，但建议保持 8C32G 起步

## 4. 开通环境（谁用谁开）

```bash
cd se-interview-agent/aws-interview-kit
./scripts/provision_interview_env.sh --auto-approve
```

成功后会输出：

- `node_public_ips`
- `ssh_examples`
- `ssh_private_key_path`
- `vpc_id`

快速查看：

```bash
terraform -chdir=terraform output node_public_ips
terraform -chdir=terraform output ssh_examples
```

## 5. 运行态核验

优先用 Terraform 输出核验连接信息；如果要走 AWS CLI，请显式指定区域：

```bash
aws ec2 describe-instances \
  --region ap-southeast-1 \
  --filters "Name=tag:Project,Values=alluxio-interview" \
  --query 'Reservations[*].Instances[*].{Name:Tags[?Key==`Name`].Value | [0],InstanceId:InstanceId,State:State.Name,PublicIp:PublicIpAddress,Type:InstanceType}' \
  --output table
```

注意：本机默认 region 若不是 `ap-southeast-1`，会出现“查询不到实例”或“实例不存在”的假象。

## 6. 面试期间建议

- 候选人侧：发 `docs/candidate-guide-template.md`
- 面试官侧：按 `docs/interviewer-scorecard.md` 记录证据
- 故障题：在任一节点执行 `scripts/inject_faults.sh`
- 过程规范：明确禁止使用 AI 工具进行直接托管部署

示例：

```bash
sudo ./scripts/inject_faults.sh net-delay eth0 100
sudo ./scripts/inject_faults.sh disk-io /data/loadtest.bin
sudo ./scripts/inject_faults.sh cpu 4 600
```

## 7. 回收环境（谁用完谁清）

只销毁云资源：

```bash
./scripts/destroy_interview_env.sh --auto-approve
```

销毁并清本地状态（推荐）：

```bash
./scripts/post_interview_cleanup.sh --auto-approve
```

如需保留私钥用于审计：

```bash
./scripts/post_interview_cleanup.sh --auto-approve --keep-key
```

## 8. 成本与安全要求

- 每次面试结束必须执行清理脚本，避免资源闲置计费
- 不在群聊传播 `terraform.tfvars`、私钥、会话令牌
- 如需共享，只共享输出 IP 和候选人账号，不共享 AWS 主账号凭证

## 9. 常见问题

Q1：执行脚本报 `No usable AWS credentials found`。

- 检查 `aws sts get-caller-identity` 是否成功
- 检查 `terraform.tfvars` 中 AK/SK 是否有效
- 或设置 `AWS_PROFILE` 后重试

Q2：Terraform 输出有 IP，但 AWS CLI 查不到。

- 基本都是 region 不一致，请加 `--region ap-southeast-1`

Q3：重复开通是否会重复计费。

- 同一目录同一状态下重复 `provision` 只会对齐状态，不会重复创建

## 10. 交付清单（发给同事）

- 本手册 `docs/team-self-service-manual.md`
- `scripts/` 全部脚本
- `terraform/terraform.tfvars.example`
- `docs/candidate-guide-template.md`
- `docs/interviewer-scorecard.md`