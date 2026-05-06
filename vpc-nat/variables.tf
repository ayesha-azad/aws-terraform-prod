# variables.tf

variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "vpc_name" {
  description = "Name tag for the VPC and its resources"
  type        = string
  default     = "prod-webapp"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "List of CIDR blocks for public subnets (at least 2)"
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_cidrs) == 2
    error_message = "Provide exactly 2 public subnet CIDRs (one per AZ)."
  }
}

variable "private_subnet_cidrs" {
  description = "List of CIDR blocks for private subnets (at least 2)"
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_cidrs) == 2
    error_message = "Provide exactly 2 private subnet CIDRs (one per AZ)."
  }
}

variable "instance_type" {
  description = "EC2 instance type for Bastion and private instance"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "Name of an existing EC2 KeyPair to enable SSH access"
  type        = string
  sensitive   = true
}

variable "allowed_ssh_cidr" {
  description = "Your public IP in CIDR notation (e.g., '203.0.113.25/32') for Bastion SSH access"
  type        = string
  sensitive   = true
}

variable "environment" {
  description = "Environment tag applied to all resources"
  type        = string
  default     = "production"
}