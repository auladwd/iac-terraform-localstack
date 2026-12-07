project_name         = "devops-iac"
environment          = "prod"
aws_region           = "us-east-1"
localstack_endpoint  = "http://localhost:4566"
vpc_cidr             = "10.20.0.0/16"
public_subnet_cidrs  = ["10.20.1.0/24", "10.20.2.0/24"]
private_subnet_cidrs = ["10.20.11.0/24", "10.20.12.0/24"]
ec2_instance_type    = "t3.small"
