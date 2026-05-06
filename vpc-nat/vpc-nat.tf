# ---------- DATA SOURCES ----------
data "aws_availability_zones" "available" {}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

# ---------- NETWORKING MODULE ----------
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.6.1"

  name = var.vpc_name
  cidr = var.vpc_cidr

  azs             = slice(data.aws_availability_zones.available.names, 0, 2)
  private_subnets = var.private_subnet_cidrs
  public_subnets  = var.public_subnet_cidrs

  enable_nat_gateway   = true
  single_nat_gateway   = true
  enable_dns_hostnames = true

  public_subnet_tags = {
    "Type" = "Public"
  }
  private_subnet_tags = {
    "Type" = "Private"
  }

  tags = {
    Environment = var.environment
    Project     = "Bastion-Host-Setup"
  }
}

# ---------- SECURITY GROUPS ----------

# Bastion Security Group
module "bastion_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "5.3.1"

  name        = "${var.vpc_name}-bastion-sg"
  description = "Allow SSH from trusted IP only"
  vpc_id      = module.vpc.vpc_id

  ingress_with_cidr_blocks = [
    {
      rule        = "ssh-tcp"
      cidr_blocks = var.allowed_ssh_cidr
      description = "SSH from allowed IP"
    }
  ]

  egress_with_cidr_blocks = [
    {
      rule        = "all-all"
      cidr_blocks = "0.0.0.0/0"
    }
  ]

  tags = {
    Name = "${var.vpc_name}-bastion-sg"
  }
}

# Private EC2 Security Group
module "private_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "5.3.1"

  name        = "${var.vpc_name}-private-sg"
  description = "Allow SSH only from Bastion Host"
  vpc_id      = module.vpc.vpc_id

  ingress_with_source_security_group_id = [
    {
      rule                     = "ssh-tcp"
      source_security_group_id = module.bastion_sg.security_group_id
      description              = "SSH from Bastion SG"
    }
  ]

  egress_with_cidr_blocks = [
    {
      rule        = "all-all"
      cidr_blocks = "0.0.0.0/0"
    }
  ]

  tags = {
    Name = "${var.vpc_name}-private-sg"
  }
}

# ---------- EC2 INSTANCES ----------

# Bastion Host (Public Subnet)
module "bastion" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "6.4.0"

  name                        = "${var.vpc_name}-bastion"
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = element(module.vpc.public_subnets, 0)
  vpc_security_group_ids      = [module.bastion_sg.security_group_id]
  key_name                    = var.key_name
  associate_public_ip_address = true

  tags = {
    Name = "${var.vpc_name}-bastion"
  }
}

# Private EC2 (Private Subnet)
module "private" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "6.4.0"

  name                        = "${var.vpc_name}-private-instance"
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = element(module.vpc.private_subnets, 0)
  vpc_security_group_ids      = [module.private_sg.security_group_id]
  key_name                    = var.key_name
  associate_public_ip_address = false

  tags = {
    Name = "${var.vpc_name}-private-instance"
  }
}