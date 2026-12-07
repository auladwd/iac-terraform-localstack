output "dynamodb_table_name" {
  description = "Name of the DynamoDB events table."
  value       = aws_dynamodb_table.events.name
}

output "sqs_queue_url" {
  description = "URL of the SQS events queue."
  value       = aws_sqs_queue.events.url
}

output "sqs_dlq_url" {
  description = "URL of the SQS dead-letter queue."
  value       = aws_sqs_queue.dlq.url
}

output "lambda_function_name" {
  description = "Name of the Lambda event processor."
  value       = aws_lambda_function.event_processor.function_name
}

output "ec2_instance_id" {
  description = "ID of the simulated EC2 web server."
  value       = aws_instance.app_server.id
}
