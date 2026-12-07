output "vpc_id" {
  description = "ID of the provisioned VPC."
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets."
  value       = module.vpc.private_subnet_ids
}

output "s3_bucket_name" {
  description = "Name of the S3 asset bucket."
  value       = module.s3_storage.bucket_id
}

output "dynamodb_table_name" {
  description = "Name of the DynamoDB events table."
  value       = module.serverless_compute.dynamodb_table_name
}

output "sqs_queue_url" {
  description = "URL of the SQS events queue."
  value       = module.serverless_compute.sqs_queue_url
}

output "sqs_dlq_url" {
  description = "URL of the SQS dead-letter queue."
  value       = module.serverless_compute.sqs_dlq_url
}

output "lambda_function_name" {
  description = "Name of the event processor Lambda function."
  value       = module.serverless_compute.lambda_function_name
}

output "ec2_instance_id" {
  description = "ID of the simulated EC2 web instance."
  value       = module.serverless_compute.ec2_instance_id
}
