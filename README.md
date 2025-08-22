# ShopJapan — SIT (Tokyo) with Remote State + ECR

Naming: **`sj-{env}-{service/component}-{region}`** (e.g., `sj-sit-ecr-backend-ap-northeast-1`)

Includes: VPC + subnets, EC2 backend, S3+CloudFront for admin/clinic, RDS Postgres, Cognito, data bucket, Secrets Manager, SSM Parameter Store, and **ECR repos**.

## Bootstrap remote state first
```
cd bootstrap
terraform init
terraform apply
```
Then deploy:
```
cd ..
terraform init
terraform plan
terraform apply
```
Adjust `terraform.tfvars` to add more ECR repos, e.g.:
```
ecr_repositories = ["backend","jobs","api"]
```
