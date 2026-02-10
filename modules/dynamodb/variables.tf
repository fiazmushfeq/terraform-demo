variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, prod)"
  type        = string
}

variable "table_name_suffix" {
  description = "Suffix appended to the table name after project-env prefix"
  type        = string
}

variable "hash_key" {
  description = "Hash (partition) key name"
  type        = string
}

variable "hash_key_type" {
  description = "Hash key attribute type (S, N, B)"
  type        = string
  default     = "S"
}

variable "range_key" {
  description = "Range (sort) key name. Leave empty for no range key."
  type        = string
  default     = ""
}

variable "range_key_type" {
  description = "Range key attribute type (S, N, B)"
  type        = string
  default     = "S"
}

variable "billing_mode" {
  description = "DynamoDB billing mode: PROVISIONED or PAY_PER_REQUEST"
  type        = string
  default     = "PAY_PER_REQUEST"
}

variable "enable_point_in_time_recovery" {
  description = "Enable point-in-time recovery"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Additional tags to apply"
  type        = map(string)
  default     = {}
}