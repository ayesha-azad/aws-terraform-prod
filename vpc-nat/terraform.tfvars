# terraform.tfvars

aws_region = "eu-north-1"

vpc_name = "prod-webapp"

vpc_cidr = "10.0.0.0/16"

public_subnet_cidrs = [
  "10.0.101.0/24",
  "10.0.102.0/24"
]

private_subnet_cidrs = [
  "10.0.1.0/24",
  "10.0.2.0/24"
]

instance_type = "t3.micro"

key_name = "TESTING-key"

allowed_ssh_cidr = "203.81.238.135/32"

environment = "production"