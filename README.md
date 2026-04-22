# se-interview-agent

[中文](README.md) | [English](README.en.md)

Alluxio SE 面试实操仓库：把题目文档转成可执行面试流程，支持一键开通 3 台 AWS 节点、统一评分、候选人引导和面试后清理。

## 仓库内容

- `Alluxio Hands On.docx`：原始面试题
- `.github/skills/alluxio-interview/SKILL.md`：Skill 定义（面试目标与评估框架）
- `aws-interview-kit/`：可执行面试工具包（Terraform + 脚本 + 文档）

## 快速开始

### 1. 克隆仓库

```bash
git clone git@github.com:jiankun-ma/se-interview-agent.git
cd se-interview-agent/aws-interview-kit
```

### 2. 准备环境

```bash
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
chmod +x scripts/*.sh
```

按需编辑 `terraform/terraform.tfvars`（AK/SK 可留空，脚本会回退到本机 AWS 凭证）：

```hcl
aws_access_key = ""
aws_secret_key = ""

aws_region    = "ap-southeast-1"
instance_type = "t3.2xlarge"
```

### 3. 开通 3 节点面试环境

```bash
./scripts/provision_interview_env.sh --auto-approve
```

### 4. 面试中使用文档

- 候选人：`aws-interview-kit/docs/candidate-guide-template.md`
- 面试官：`aws-interview-kit/docs/interviewer-scorecard.md`
- 团队自助开通/回收：`aws-interview-kit/docs/team-self-service-manual.md`

### 5. 面试后回收

```bash
./scripts/post_interview_cleanup.sh --auto-approve
```

## 标准流程图（开通 -> 执行 -> 回收）

```mermaid
flowchart TD
	A[准备凭证和 tfvars] --> B[执行 provision_interview_env.sh]
	B --> C[核验 3 台节点和 SSH]
	C --> D[发放候选人任务文档]
	D --> E[候选人执行任务 1-5]
	E --> F[面试官按评分卡记录证据]
	F --> G[可选：inject_faults.sh 注入故障]
	G --> H[执行 post_interview_cleanup.sh]
	H --> I[核验资源销毁和本地状态清理]
```

## 常用命令

查看公网 IP：

```bash
terraform -chdir=terraform output node_public_ips
```

仅销毁云资源：

```bash
./scripts/destroy_interview_env.sh --auto-approve
```

## 注意事项

- 默认区域是 `ap-southeast-1`，用 AWS CLI 查询时建议显式加 `--region ap-southeast-1`
- 题目要求禁止使用 AI 工具进行直接托管部署
- 面试结束请务必清理资源，避免持续计费
