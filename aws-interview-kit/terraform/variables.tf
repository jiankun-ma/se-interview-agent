variable "aws_region" {
  description = "AWS region for interview nodes"
  type        = string
  default     = "ap-southeast-1"
}

variable "aws_access_key" {
  description = "AWS access key used by Terraform. Leave empty to use environment variables."
  type        = string
  default     = ""
}

variable "aws_secret_key" {
  description = "AWS secret key used by Terraform. Leave empty to use environment variables."
  type        = string
  default     = ""
  sensitive   = true
}

variable "aws_session_token" {
  description = "Optional AWS session token for temporary credentials."
  type        = string
  default     = ""
  sensitive   = true
}

variable "admin_cidr_blocks" {
  description = "Optional CIDR blocks allowed to SSH into interview nodes. Empty means auto-detect current public IP."
  type        = list(string)
  default     = []
}

variable "create_public_ssh_rule" {
  description = "Whether to open SSH to the detected admin IP or provided CIDRs."
  type        = bool
  default     = true
}

variable "vpc_cidr_block" {
  description = "CIDR block of the interview VPC that Terraform creates."
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr_block" {
  description = "CIDR block of the interview subnet that Terraform creates."
  type        = string
  default     = "10.0.1.0/24"
}

variable "ssh_private_key_path" {
  description = "Path where Terraform writes the generated SSH private key."
  type        = string
  default     = "alluxio-interview.pem"
}

variable "candidate_user" {
  description = "Default SSH user used by the Ubuntu image."
  type        = string
  default     = "ubuntu"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.2xlarge"
}

variable "private_ips" {
  description = "Fixed private IPs for node1, node2 and node3"
  type        = map(string)

  default = {
    node1 = "10.0.1.11"
    node2 = "10.0.1.12"
    node3 = "10.0.1.13"
  }
}

variable "root_volume_size" {
  description = "Root disk size in GiB"
  type        = number
  default     = 50
}

variable "data_volume_size" {
  description = "Data disk size in GiB"
  type        = number
  default     = 100
}

variable "alluxio_bundle_s3_uri" {
  description = "Optional S3 URI for Alluxio bundle and license"
  type        = string
  default     = ""
}

variable "runai_bundle_s3_uri" {
  description = "Optional S3 URI for RunAI related dependencies"
  type        = string
  default     = ""
}

variable "model_bundle_s3_uri" {
  description = "Optional S3 URI for Qwen weights or bootstrap package"
  type        = string
  default     = ""
}

variable "extra_apt_packages" {
  description = "Optional extra apt packages to install during bootstrap"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Additional tags applied to all resources"
  type        = map(string)
  default     = {}
}