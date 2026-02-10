locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }

  # Environment-specific sizing
  lambda_memory_size = 256
  lambda_timeout     = 30
}