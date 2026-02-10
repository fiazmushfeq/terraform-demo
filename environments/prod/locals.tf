locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }

  # Production sizing
  lambda_memory_size = 512
  lambda_timeout     = 30
}