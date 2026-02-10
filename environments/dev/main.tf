# =============================================================================
# 1. DATA STORAGE LAYER
# =============================================================================

module "dynamodb_main" {
  source = "../../modules/dynamodb"

  project_name      = var.project_name
  environment       = var.environment
  table_name_suffix = "main"
  hash_key          = "PK"
  hash_key_type     = "S"
  range_key         = "SK"
  range_key_type    = "S"
  billing_mode      = "PAY_PER_REQUEST"
  tags              = local.common_tags
}

module "s3_storage" {
  source = "../../modules/s3"

  project_name       = var.project_name
  environment        = var.environment
  bucket_name_suffix = "storage"
  enable_versioning  = true
  force_destroy      = true # dev only — allows easy cleanup
  tags               = local.common_tags
}

# =============================================================================
# 2. MESSAGING LAYER
# =============================================================================

module "sns_notifications" {
  source = "../../modules/sns"

  project_name      = var.project_name
  environment       = var.environment
  topic_name_suffix = "notifications"
  tags              = local.common_tags
}

module "sqs_processing" {
  source = "../../modules/sqs"

  project_name      = var.project_name
  environment       = var.environment
  queue_name_suffix = "processing"
  enable_sns_subscription = true
  sns_topic_arn          = module.sns_notifications.topic_arn
  enable_dlq             = true
  tags              = local.common_tags
}

# =============================================================================
# 3. AUTHENTICATION LAYER
# =============================================================================

module "cognito" {
  source = "../../modules/cognito"

  project_name            = var.project_name
  environment             = var.environment
  password_minimum_length = 12
  tags                    = local.common_tags
}

# =============================================================================
# 4. COMPUTE LAYER
# =============================================================================

module "lambda_api" {
  source = "../../modules/lambda"

  project_name         = var.project_name
  environment          = var.environment
  function_name_suffix = "api-handler"
  description          = "Handles REST API requests"
  runtime              = "python3.12"
  handler              = "index.handler"
  timeout              = local.lambda_timeout
  memory_size          = local.lambda_memory_size
  source_path          = "${path.module}/../../src/api-handler.zip"

  dynamodb_table_arns = [module.dynamodb_main.table_arn]
  s3_bucket_arns      = [module.s3_storage.bucket_arn]
  sns_topic_arns      = [module.sns_notifications.topic_arn]

  environment_variables = {
    DYNAMODB_TABLE_NAME = module.dynamodb_main.table_name
    S3_BUCKET_NAME      = module.s3_storage.bucket_id
    SNS_TOPIC_ARN       = module.sns_notifications.topic_arn
    ENVIRONMENT         = var.environment
  }

  tags = local.common_tags
}

module "lambda_sqs_processor" {
  source = "../../modules/lambda"

  project_name         = var.project_name
  environment          = var.environment
  function_name_suffix = "sqs-processor"
  description          = "Processes messages from SQS queue"
  runtime              = "python3.12"
  handler              = "index.handler"
  timeout              = 60
  memory_size          = local.lambda_memory_size
  source_path          = "${path.module}/../../src/sqs-processor.zip"

  sqs_queue_arns      = [module.sqs_processing.queue_arn]
  dynamodb_table_arns = [module.dynamodb_main.table_arn]

  environment_variables = {
    DYNAMODB_TABLE_NAME = module.dynamodb_main.table_name
    SQS_QUEUE_URL       = module.sqs_processing.queue_url
    ENVIRONMENT         = var.environment
  }

  tags = local.common_tags
}

# SQS -> Lambda event source mapping
# Lives here (not in modules) because it bridges two modules
resource "aws_lambda_event_source_mapping" "sqs_to_lambda" {
  event_source_arn = module.sqs_processing.queue_arn
  function_name    = module.lambda_sqs_processor.function_arn
  batch_size       = 10
  enabled          = true
}

# =============================================================================
# 5. API LAYER
# =============================================================================

module "api_gateway" {
  source = "../../modules/api-gateway"

  project_name           = var.project_name
  environment            = var.environment
  description            = "${var.project_name} REST API (${var.environment})"
  cognito_user_pool_arns = [module.cognito.user_pool_arn]

  lambda_routes = {
    "items-get" = {
      http_method   = "GET"
      invoke_arn    = module.lambda_api.invoke_arn
      function_name = module.lambda_api.function_name
    }
    "items-post" = {
      http_method   = "POST"
      invoke_arn    = module.lambda_api.invoke_arn
      function_name = module.lambda_api.function_name
    }
  }

  tags = local.common_tags
}