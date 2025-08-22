terraform {
  backend "s3" {
    bucket         = "sj-terraform-state-ap-northeast-1"  # Create via bootstrap first
    key            = "sit/terraform.tfstate"
    region         = "ap-northeast-1"
    dynamodb_table = "sj-terraform-locks"
    encrypt        = true
  }
}
