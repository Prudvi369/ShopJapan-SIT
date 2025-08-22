output "param_names" { value = [for p in aws_ssm_parameter.params : p.name] }
