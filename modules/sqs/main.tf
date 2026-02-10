locals {
  queue_name = "${var.project_name}-${var.environment}-${var.queue_name_suffix}"
}

# --- Dead Letter Queue ---

resource "aws_sqs_queue" "dlq" {
  count = var.enable_dlq ? 1 : 0

  name                      = "${local.queue_name}-dlq"
  message_retention_seconds = 1209600 # 14 days

  sqs_managed_sse_enabled = true

  tags = merge(var.tags, {
    Name   = "${local.queue_name}-dlq"
    Module = "sqs"
  })
}

# --- Main Queue ---

resource "aws_sqs_queue" "this" {
  name                       = local.queue_name
  visibility_timeout_seconds = var.visibility_timeout_seconds
  message_retention_seconds  = var.message_retention_seconds
  receive_wait_time_seconds  = var.receive_wait_time_seconds

  sqs_managed_sse_enabled = true

  redrive_policy = var.enable_dlq ? jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq[0].arn
    maxReceiveCount     = var.dlq_max_receive_count
  }) : null

  tags = merge(var.tags, {
    Name   = local.queue_name
    Module = "sqs"
  })
}

# --- SNS Subscription ---

resource "aws_sns_topic_subscription" "this" {
  count = var.enable_sns_subscription ? 1 : 0

  topic_arn = var.sns_topic_arn
  protocol  = "sqs"
  endpoint  = aws_sqs_queue.this.arn

  raw_message_delivery = true
}

resource "aws_sqs_queue_policy" "sns_access" {
  count = var.enable_sns_subscription ? 1 : 0

  queue_url = aws_sqs_queue.this.url

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowSNSSendMessage"
        Effect    = "Allow"
        Principal = { Service = "sns.amazonaws.com" }
        Action    = "sqs:SendMessage"
        Resource  = aws_sqs_queue.this.arn
        Condition = {
          ArnEquals = {
            "aws:SourceArn" = var.sns_topic_arn
          }
        }
      }
    ]
  })
}