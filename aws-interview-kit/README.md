# Alluxio Interview Kit

这个目录是可直接执行的面试工具包，覆盖完整流程：

- 开通 3 台 AWS 节点（8C32G）
- 候选人面试引导
- 面试官统一评分
- 故障注入与排障观察
- 面试后一键回收

## 目录说明

- `terraform/`：基础资源（VPC/子网/安全组/EC2/密钥）
- `scripts/provision_interview_env.sh`：开通环境
- `scripts/destroy_interview_env.sh`：销毁云资源
- `scripts/post_interview_cleanup.sh`：销毁 + 清理本地状态
- `scripts/inject_faults.sh`：网络/磁盘/CPU 故障注入
- `docs/candidate-guide-template.md`：候选人任务模板
- `docs/interviewer-scorecard.md`：评分量表
- `docs/team-self-service-manual.md`：团队自助使用手册

## 依赖

- Terraform >= 1.5
- AWS CLI
- 可调用 AWS API 的凭证（tfvars 或本机环境变量/AWS_PROFILE）

## 3 分钟快速上手

在仓库根目录执行：

```bash
cd aws-interview-kit
chmod +x scripts/*.sh
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
```

编辑 `terraform/terraform.tfvars`（AK/SK 可留空）：

```hcl
aws_access_key = ""
aws_secret_key = ""

aws_region    = "ap-southeast-1"
instance_type = "t3.2xlarge"
```

开通：

```bash
./scripts/provision_interview_env.sh --auto-approve
```

销毁：

```bash
./scripts/destroy_interview_env.sh --auto-approve
```

销毁并清理本地状态（推荐）：

```bash
./scripts/post_interview_cleanup.sh --auto-approve
```

## 常见命令

查看节点公网 IP：

```bash
terraform -chdir=terraform output node_public_ips
```

查看 SSH 示例：

```bash
terraform -chdir=terraform output ssh_examples
```

区域核验（避免 region 误判）：

```bash
aws ec2 describe-instances \
	--region ap-southeast-1 \
	--filters "Name=tag:Project,Values=alluxio-interview" \
	--query 'Reservations[*].Instances[*].{Name:Tags[?Key==`Name`].Value | [0],InstanceId:InstanceId,State:State.Name,PublicIp:PublicIpAddress,Type:InstanceType}' \
	--output table
```

## 面试执行建议

1. 把 `docs/candidate-guide-template.md` 发给候选人
2. 面试官按 `docs/interviewer-scorecard.md` 打分
3. 需要附加题时，使用 `scripts/inject_faults.sh` 注入瓶颈
4. 结束后执行 `scripts/post_interview_cleanup.sh --auto-approve`

## 安全与合规

- 本题明确禁止使用 AI 工具进行直接托管部署
- 面试后必须清理资源，避免持续计费
- 不要在聊天工具传播凭证、私钥、会话令牌