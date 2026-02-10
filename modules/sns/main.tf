locals {
  topic_name = "${var.project_name}-${var.environment}-${var.topic_name_suffix}"
}

resource "aws_sns_topic" "this" {
  name              = local.topic_name
  kms_master_key_id = "alias/aws/sns"

  tags = merge(var.tags, {
    Name   = local.topic_name
    Module = "sns"
  })
}