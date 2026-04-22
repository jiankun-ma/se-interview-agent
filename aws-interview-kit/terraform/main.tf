data "aws_ami" "ubuntu_2204" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

data "http" "current_ip" {
  url = "https://checkip.amazonaws.com"
}

locals {
  nodes = {
    for node_name, private_ip in var.private_ips :
    node_name => {
      private_ip       = private_ip
      hostname         = node_name
      data_device_name = "/dev/sdf"
    }
  }

  admin_cidr_blocks = length(var.admin_cidr_blocks) > 0 ? var.admin_cidr_blocks : ["${trimspace(data.http.current_ip.response_body)}/32"]

  hosts_block = join("\n", [
    for node_name, node in local.nodes : "${node.private_ip} ${node.hostname}"
  ])

  common_tags = merge(
    {
      Project = "alluxio-interview"
    },
    var.tags,
  )
}

resource "aws_vpc" "interview" {
  cidr_block           = var.vpc_cidr_block
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(local.common_tags, { Name = "alluxio-interview-vpc" })
}

resource "aws_internet_gateway" "interview" {
  vpc_id = aws_vpc.interview.id

  tags = merge(local.common_tags, { Name = "alluxio-interview-igw" })
}

resource "aws_subnet" "interview" {
  vpc_id                  = aws_vpc.interview.id
  cidr_block              = var.subnet_cidr_block
  map_public_ip_on_launch = true
  availability_zone       = data.aws_availability_zones.available.names[0]

  tags = merge(local.common_tags, { Name = "alluxio-interview-subnet" })
}

resource "aws_route_table" "interview" {
  vpc_id = aws_vpc.interview.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.interview.id
  }

  tags = merge(local.common_tags, { Name = "alluxio-interview-rt" })
}

resource "aws_route_table_association" "interview" {
  subnet_id      = aws_subnet.interview.id
  route_table_id = aws_route_table.interview.id
}

resource "tls_private_key" "interview" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "local_sensitive_file" "private_key" {
  content         = tls_private_key.interview.private_key_pem
  filename        = "${path.module}/${var.ssh_private_key_path}"
  file_permission = "0600"
}

resource "aws_key_pair" "interview" {
  key_name   = "alluxio-interview-${substr(md5(tls_private_key.interview.public_key_openssh), 0, 8)}"
  public_key = tls_private_key.interview.public_key_openssh

  tags = merge(local.common_tags, { Name = "alluxio-interview-keypair" })
}

resource "aws_security_group" "interview" {
  name_prefix = "alluxio-interview-"
  description = "Security group for Alluxio interview nodes"
  vpc_id      = aws_vpc.interview.id

  dynamic "ingress" {
    for_each = var.create_public_ssh_rule ? [1] : []

    content {
      description = "SSH from admin CIDRs"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = local.admin_cidr_blocks
    }
  }

  ingress {
    description = "All traffic within security group"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    self        = true
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, { Name = "alluxio-interview-sg" })
}

resource "aws_instance" "interview" {
  for_each = local.nodes

  ami                         = data.aws_ami.ubuntu_2204.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.interview.id
  private_ip                  = each.value.private_ip
  key_name                    = aws_key_pair.interview.key_name
  vpc_security_group_ids      = [aws_security_group.interview.id]
  associate_public_ip_address = true
  user_data_replace_on_change = true

  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = "gp3"
    delete_on_termination = true
  }

  ebs_block_device {
    device_name           = each.value.data_device_name
    volume_size           = var.data_volume_size
    volume_type           = "gp3"
    delete_on_termination = true
  }

  user_data = templatefile("${path.module}/templates/node-init.sh.tftpl", {
    hostname              = each.value.hostname
    hosts_block           = local.hosts_block
    mount_device          = each.value.data_device_name
    alluxio_bundle_s3_uri = var.alluxio_bundle_s3_uri
    runai_bundle_s3_uri   = var.runai_bundle_s3_uri
    model_bundle_s3_uri   = var.model_bundle_s3_uri
    extra_apt_packages    = join(" ", var.extra_apt_packages)
  })

  tags = merge(local.common_tags, { Name = each.key })
}