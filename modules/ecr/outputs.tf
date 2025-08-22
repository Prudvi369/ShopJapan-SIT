output "repository_names" { value = [for r in aws_ecr_repository.repos : r.name] }
output "repository_urls"  { value = { for k, r in aws_ecr_repository.repos : k => r.repository_url } }
