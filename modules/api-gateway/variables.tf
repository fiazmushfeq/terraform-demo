variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, prod)"
  type        = string
}

variable "description" {
  description = "API description"
  type        = string
  default     = "REST API"
}

variable "cognito_user_pool_arns" {
  description = "Cognito User Pool ARNs for the authorizer"
  type        = list(string)
}

variable "lambda_routes" {
  description = "Map of API routes to Lambda integrations"
  type = map(object({
    http_method   = string
    invoke_arn    = string
    function_name = string
    authorization = optional(string, "COGNITO_USER_POOLS")
  }))
}

variable "tags" {
  description = "Additional tags to apply"
  type        = map(string)
  default     = {}
}