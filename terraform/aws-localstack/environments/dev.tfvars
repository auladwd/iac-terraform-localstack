project_name         = "devops-iac"
environment          = "dev"
aws_region           = "us-east-1"
localstack_endpoint  = "http://localhost:4566"
vpc_cidr             = "10.10.0.0/16"
public_subnet_cidrs  = ["10.10.1.0/24", "10.10.2.0/24"]
private_subnet_cidrs = ["10.10.11.0/24", "10.10.12.0/24"]
ec2_instance_type    = "t3.micro"
