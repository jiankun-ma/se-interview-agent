# se-interview-agent

[中文](README.md) | [English](README.en.md)

Alluxio SE interview toolkit repository. It turns a hands-on interview document into an executable workflow, including one-click AWS environment provisioning, candidate guidance, interviewer scoring, and post-interview cleanup.

## Repository Structure

- `Alluxio Hands On.docx`: original interview prompt
- `.github/skills/alluxio-interview/SKILL.md`: interview skill definition and evaluation framework
- `aws-interview-kit/`: executable toolkit (Terraform + scripts + docs)

## Quick Start

### 1. Clone

```bash
git clone git@github.com:jiankun-ma/se-interview-agent.git
cd se-interview-agent/aws-interview-kit
```

### 2. Prepare

```bash
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
chmod +x scripts/*.sh
```

Edit `terraform/terraform.tfvars` as needed (AK/SK can be empty; scripts will fall back to local AWS credentials):

```hcl
aws_access_key = ""
aws_secret_key = ""

aws_region    = "ap-southeast-1"
instance_type = "t3.2xlarge"
```

### 3. Provision 3 Interview Nodes

```bash
./scripts/provision_interview_env.sh --auto-approve
```

### 4. Run the Interview with Standard Docs

- Candidate guide: `aws-interview-kit/docs/candidate-guide-template.md`
- Interviewer scorecard: `aws-interview-kit/docs/interviewer-scorecard.md`
- Team self-service manual: `aws-interview-kit/docs/team-self-service-manual.md`

### 5. Cleanup After Interview

```bash
./scripts/post_interview_cleanup.sh --auto-approve
```

## Workflow Diagram (Provision -> Run -> Cleanup)

```mermaid
flowchart TD
    A[Prepare credentials and tfvars] --> B[Run provision_interview_env.sh]
    B --> C[Verify 3 nodes and SSH access]
    C --> D[Share candidate task document]
    D --> E[Candidate completes tasks 1-5]
    E --> F[Interviewer records evidence by scorecard]
    F --> G[Optional: inject faults with inject_faults.sh]
    G --> H[Run post_interview_cleanup.sh]
    H --> I[Verify resources destroyed and local state cleaned]
```

## Common Commands

Check node public IPs:

```bash
terraform -chdir=terraform output node_public_ips
```

Destroy cloud resources only:

```bash
./scripts/destroy_interview_env.sh --auto-approve
```

## Notes

- Default region is `ap-southeast-1`. For AWS CLI checks, explicitly pass `--region ap-southeast-1`.
- Direct AI-hosted deployment is prohibited by interview rules.
- Always run cleanup after interviews to avoid ongoing costs.
