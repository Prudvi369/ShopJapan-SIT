project        = "sj"
env            = "sit"
region         = "ap-northeast-1"

vpc_cidr       = "10.10.0.0/16"
public_subnet_cidrs  = ["10.10.0.0/24"]
private_subnet_cidrs = ["10.10.1.0/24", "10.10.2.0/24"]

backend_key_name     = "shopjapan-sit-key"
use_custom_domain    = false

# ECR repos to create
ecr_repositories = ["backend"]
