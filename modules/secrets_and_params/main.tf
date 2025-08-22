locals { base = lower(join("-", [var.project, var.env, var.region])) }

output "db_secret_arn" { value = var.rds_secret_arn }

resource "aws_ssm_parameter" "params" {
  for_each = var.params
  name  = "/${var.project}/${var.env}/${each.key}"
  type  = "String"
  value = each.value
  tags  = var.tags
}
