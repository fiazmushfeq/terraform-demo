data "aws_iam_policy_document" "assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "this" {
  name               = "${local.function_name}-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "basic_execution" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# --- DynamoDB Access ---

data "aws_iam_policy_document" "dynamodb" {
  count = length(var.dynamodb_table_arns) > 0 ? 1 : 0

  statement {
    actions = [
      "dynamodb:GetItem",
      "dynamodb:PutItem",
      "dynamodb:UpdateItem",
      "dynamodb:DeleteItem",
      "dynamodb:Query",
      "dynamodb:Scan",
      "dynamodb:BatchGetItem",
      "dynamodb:BatchWriteItem",
    ]
    resources = concat(
      var.dynamodb_table_arns,
      [for arn in var.dynamodb_table_arns : "${arn}/index/*"]
    )
  }
}

resource "aws_iam_policy" "dynamodb" {
  count = length(var.dynamodb_table_arns) > 0 ? 1 : 0

  name   = "${local.function_name}-dynamodb"
  policy = data.aws_iam_policy_document.dynamodb[0].json
}

resource "aws_iam_role_policy_attachment" "dynamodb" {
  count = length(var.dynamodb_table_arns) > 0 ? 1 : 0

  role       = aws_iam_role.this.name
  policy_arn = aws_iam_policy.dynamodb[0].arn
}

# --- S3 Access ---

data "aws_iam_policy_document" "s3" {
  count = length(var.s3_bucket_arns) > 0 ? 1 : 0

  statement {
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
    ]
    resources = [for arn in var.s3_bucket_arns : "${arn}/*"]
  }

  statement {
    actions = [
      "s3:ListBucket",
    ]
    resources = var.s3_bucket_arns
  }
}

resource "aws_iam_policy" "s3" {
  count = length(var.s3_bucket_arns) > 0 ? 1 : 0

  name   = "${local.function_name}-s3"
  policy = data.aws_iam_policy_document.s3[0].json
}

resource "aws_iam_role_policy_attachment" "s3" {
  count = length(var.s3_bucket_arns) > 0 ? 1 : 0

  role       = aws_iam_role.this.name
  policy_arn = aws_iam_policy.s3[0].arn
}

# --- SQS Access ---

data "aws_iam_policy_document" "sqs" {
  count = length(var.sqs_queue_arns) > 0 ? 1 : 0

  statement {
    actions = [
      "sqs:SendMessage",
      "sqs:ReceiveMessage",
      "sqs:DeleteMessage",
      "sqs:GetQueueAttributes",
    ]
    resources = var.sqs_queue_arns
  }
}

resource "aws_iam_policy" "sqs" {
  count = length(var.sqs_queue_arns) > 0 ? 1 : 0

  name   = "${local.function_name}-sqs"
  policy = data.aws_iam_policy_document.sqs[0].json
}

resource "aws_iam_role_policy_attachment" "sqs" {
  count = length(var.sqs_queue_arns) > 0 ? 1 : 0

  role       = aws_iam_role.this.name
  policy_arn = aws_iam_policy.sqs[0].arn
}

# --- SNS Access ---

data "aws_iam_policy_document" "sns" {
  count = length(var.sns_topic_arns) > 0 ? 1 : 0

  statement {
    actions   = ["sns:Publish"]
    resources = var.sns_topic_arns
  }
}

resource "aws_iam_policy" "sns" {
  count = length(var.sns_topic_arns) > 0 ? 1 : 0

  name   = "${local.function_name}-sns"
  policy = data.aws_iam_policy_document.sns[0].json
}

resource "aws_iam_role_policy_attachment" "sns" {
  count = length(var.sns_topic_arns) > 0 ? 1 : 0

  role       = aws_iam_role.this.name
  policy_arn = aws_iam_policy.sns[0].arn
}