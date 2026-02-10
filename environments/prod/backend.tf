terraform {
  backend "s3" {
    bucket         = "terraform-demo-tfstate-140225259163"
    key            = "environments/prod/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-demo-terraform-locks"
    encrypt        = true
  }
}
