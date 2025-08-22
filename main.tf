module "networking" {
  source               = "./modules/networking"
  project              = var.project
  env                  = var.env
  region               = var.region
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  tags                 = local.tags
}

module "security" {
  source       = "./modules/security"
  project      = var.project
  env          = var.env
  region       = var.region
  vpc_id       = module.networking.vpc_id
  egress_cidrs = var.egress_cidrs
  tags         = local.tags
}

module "ec2_backend" {
  source                = "./modules/ec2_backend"
  project               = var.project
  env                   = var.env
  region                = var.region
  subnet_id             = module.networking.private_subnet_ids[0]
  sg_ids                = [module.security.backend_sg_id]
  key_name              = var.backend_key_name
  instance_type         = var.backend_instance_type
  additional_ebs_gb     = var.backend_additional_ebs_gb
  iam_instance_profile  = module.security.ec2_ssm_instance_profile
  user_data_file        = "./envs/sit/backend_userdata.sh"
  tags                  = local.tags
}

module "s3_admin" {
  source            = "./modules/s3_static_site"
  project           = var.project
  env               = var.env
  region            = var.region
  site_name         = "admin"
  use_custom_domain = var.use_custom_domain
  domain_name       = var.admin_domain_name
  tags              = local.tags
}

module "s3_clinic" {
  source            = "./modules/s3_static_site"
  project           = var.project
  env               = var.env
  region            = var.region
  site_name         = "clinic"
  use_custom_domain = var.use_custom_domain
  domain_name       = var.clinic_domain_name
  tags              = local.tags
}

module "rds" {
  source               = "./modules/rds_postgres"
  project              = var.project
  env                  = var.env
  region               = var.region
  vpc_id               = module.networking.vpc_id
  subnet_ids           = module.networking.private_subnet_ids
  sg_ids               = [module.security.rds_sg_id]
  db_engine_version    = var.db_engine_version
  db_instance_class    = var.db_instance_class
  db_allocated_storage = var.db_allocated_storage
  db_backup_retention  = var.db_backup_retention
  multi_az             = var.db_multi_az
  backend_sg_id        = module.security.backend_sg_id
  tags                 = local.tags
}

module "cognito" {
  source  = "./modules/cognito"
  project = var.project
  env     = var.env
  region  = var.region
  tags    = local.tags
}

module "secrets_and_params" {
  source   = "./modules/secrets_and_params"
  project  = var.project
  env      = var.env
  region   = var.region
  rds_secret_arn = module.rds.db_secret_arn
  params = {
    "backend/api_base_url" = "https://api.example.com" # change per env
    "frontend/admin_url"   = module.s3_admin.cloudfront_domain_name
    "frontend/clinic_url"  = module.s3_clinic.cloudfront_domain_name
  }
  tags = local.tags
}

# ECR repositories (e.g., backend container images)
module "ecr" {
  source           = "./modules/ecr"
  project          = var.project
  env              = var.env
  region           = var.region
  repositories     = var.ecr_repositories
  scan_on_push     = var.ecr_scan_on_push
  tag_immutability = var.ecr_tag_immutability
  images_to_keep   = var.ecr_images_to_keep
  tags             = local.tags
}

# General data storage bucket
resource "aws_s3_bucket" "data" {
  bucket = lower(join("-", [local.base_name, "s3-data", local.region_suffix]))  # sj-sit-s3-data-ap-northeast-1
  tags   = local.tags
}

resource "aws_s3_bucket_versioning" "data" {
  bucket = aws_s3_bucket.data.id
  versioning_configuration { status = "Enabled" }
}

resource "aws_s3_bucket_lifecycle_configuration" "data" {
  bucket = aws_s3_bucket.data.id
  rule {
    id     = "expire-objects"
    status = "Enabled"
    expiration { days = var.data_bucket_expiration_days }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "data" {
  bucket = aws_s3_bucket.data.id
  rule {
    apply_server_side_encryption_by_default { sse_algorithm = "AES256" }
  }
}

resource "aws_s3_bucket_public_access_block" "data" {
  bucket                  = aws_s3_bucket.data.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
