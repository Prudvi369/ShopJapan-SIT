provider "aws" {
  region = var.region
}

# Optional provider for ACM in us-east-1 if you add custom domains for CloudFront
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}
