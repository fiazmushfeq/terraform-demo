variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, prod)"
  type        = string
}

variable "queue_name_suffix" {
  description = "Suffix for the queue name"
  type        = string
}

variable "visibility_timeout_seconds" {
  description = "Visibility timeout for messages"
  type        = number
  default     = 60
}

variable "message_retention_seconds" {
  description = "How long messages are retained"
  type        = number
  default     = 345600 # 4 days
}

variable "receive_wait_time_seconds" {
  description = "Long polling wait time"
  type        = number
  default     = 10
}

variable "enable_dlq" {
  description = "Create a dead-letter queue"
  type        = bool
  default     = true
}

variable "dlq_max_receive_count" {
  description = "Max receives before message goes to DLQ"
  type        = number
  default     = 3
}

variable "enable_sns_subscription" {
  description = "Whether to subscribe this queue to an SNS topic"
  type        = bool
  default     = false
}

variable "sns_topic_arn" {
  description = "SNS topic ARN to subscribe to"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Additional tags to apply"
  type        = map(string)
  default     = {}
}