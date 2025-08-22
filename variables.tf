variable "project"       { type = string  default = "sj" } # short for shopjapan
variable "env"           { type = string }
variable "region"        { type = string }
variable "cost_center"   { type = string  default = "ops" }

# Networking
variable "vpc_cidr"              { type = string }
variable "public_subnet_cidrs"   { type = list(string) }   # e.g., one public subnet
variable "private_subnet_cidrs"  { type = list(string) }   # e.g., two private subnets

# EC2
variable "backend_instance_type"     { type = string  default = "t2.medium" }
variable "backend_key_name"          { type = string  default = null }
variable "backend_additional_ebs_gb" { type = number  default = 20 }

# RDS Postgres
variable "db_engine_version"     { type = string default = "16.3" }
variable "db_instance_class"     { type = string default = "db.t3.medium" }
variable "db_allocated_storage"  { type = number default = 20 }
variable "db_backup_retention"   { type = number default = 7 }
variable "db_multi_az"           { type = bool   default = false }

# CloudFront / domain (optional)
variable "use_custom_domain"   { type = bool   default = false }
variable "admin_domain_name"   { type = string default = null }
variable "clinic_domain_name"  { type = string default = null }

# S3 data bucket lifecycle
variable "data_bucket_expiration_days" { type = number default = 365 }

# Allowed egress CIDRs for EC2 if you want egress restriction
variable "egress_cidrs" { type = list(string) default = ["0.0.0.0/0"] }

# Map of additional tags
variable "extra_tags" { type = map(string) default = {} }

# ECR
variable "ecr_repositories"   { type = list(string) default = ["backend"] }
variable "ecr_scan_on_push"   { type = bool default = true }
variable "ecr_tag_immutability" { type = bool default = true }
variable "ecr_images_to_keep" { type = number default = 10 }
