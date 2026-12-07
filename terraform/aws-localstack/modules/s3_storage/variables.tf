variable "name_prefix" {
  description = "Naming prefix for S3 resources."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID recorded in the S3 deployment manifest."
  type        = string
}
