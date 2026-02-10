output "api_gateway_url" {
  description = "API Gateway invoke URL"
  value       = module.api_gateway.stage_invoke_url
}

output "cognito_user_pool_id" {
  description = "Cognito User Pool ID"
  value       = module.cognito.user_pool_id
}

output "cognito_client_id" {
  description = "Cognito User Pool Client ID"
  value       = module.cognito.user_pool_client_id
}

output "s3_bucket_name" {
  description = "S3 storage bucket name"
  value       = module.s3_storage.bucket_id
}

output "dynamodb_table_name" {
  description = "DynamoDB table name"
  value       = module.dynamodb_main.table_name
}

output "sqs_queue_url" {
  description = "SQS processing queue URL"
  value       = module.sqs_processing.queue_url
}

output "sns_topic_arn" {
  description = "SNS notifications topic ARN"
  value       = module.sns_notifications.topic_arn
}