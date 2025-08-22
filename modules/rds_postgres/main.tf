locals { name = lower(join("-", [var.project, var.env, "rds-postgres", var.region])) } # sj-sit-rds-postgres-ap-northeast-1

resource "random_password" "db" {
  length  = 20
  special = true
}

resource "aws_db_subnet_group" "this" {
  name       = "${var.project}-${var.env}-rds-subnets-${var.region}"
  subnet_ids = var.subnet_ids
  tags       = var.tags
}

resource "aws_secretsmanager_secret" "db" {
  name = "${var.project}-${var.env}-secrets-db-${var.region}"
  tags = var.tags
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id     = aws_secretsmanager_secret.db.id
  secret_string = jsonencode({
    username = "appuser",
    password = random_password.db.result,
  })
}

resource "aws_db_parameter_group" "this" {
  name   = "${var.project}-${var.env}-rds-params-${var.region}"
  family = "postgres${replace(var.db_engine_version, ".", "")}"
}

resource "aws_db_instance" "this" {
  identifier              = local.name
  engine                  = "postgres"
  engine_version          = var.db_engine_version
  instance_class          = var.db_instance_class
  allocated_storage       = var.db_allocated_storage
  db_subnet_group_name    = aws_db_subnet_group.this.name
  vpc_security_group_ids  = var.sg_ids
  username                = "appuser"
  password                = random_password.db.result
  skip_final_snapshot     = true
  backup_retention_period = var.db_backup_retention
  multi_az                = var.multi_az
  publicly_accessible     = false
  storage_encrypted       = true
  parameter_group_name    = aws_db_parameter_group.this.name
  apply_immediately       = true
  tags                    = var.tags
}

output "db_endpoint"   { value = aws_db_instance.this.address }
output "db_secret_arn" { value = aws_secretsmanager_secret.db.arn }
