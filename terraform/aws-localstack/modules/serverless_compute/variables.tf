variable "name_prefix" {
  description = "Naming prefix for compute and messaging resources."
  type        = string
}

variable "environment" {
  description = "Deployment environment name."
  type        = string
}

variable "s3_bucket_id" {
  description = "S3 bucket name."
  type        = string
}

variable "s3_bucket_arn" {
  description = "S3 bucket ARN."
  type        = string
}

variable "public_subnet_id" {
  description = "Public subnet ID for the simulated EC2 instance."
  type        = string
}

variable "web_security_group_id" {
  description = "Security group ID attached to the simulated EC2 instance."
  type        = string
}

variable "ec2_instance_type" {
  description = "EC2 instance type."
  type        = string
}

variable "lambda_source_file" {
  description = "Path to the Python Lambda handler file."
  type        = string
}
