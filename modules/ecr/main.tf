locals {
  repo_names = [for r in var.repositories : lower(join("-", [var.project, var.env, "ecr", r, var.region]))]
}

resource "aws_ecr_repository" "repos" {
  for_each = toset(local.repo_names)

  name                 = each.value
  image_tag_mutability = var.tag_immutability ? "IMMUTABLE" : "MUTABLE"

  image_scanning_configuration {
    scan_on_push = var.scan_on_push
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = var.tags
}

resource "aws_ecr_lifecycle_policy" "policy" {
  for_each   = aws_ecr_repository.repos
  repository = each.value.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1,
        description  = "Expire untagged images older than 30 days",
        selection = {
          tagStatus   = "untagged",
          countType   = "sinceImagePushed",
          countUnit   = "days",
          countNumber = 30
        },
        action = { type = "expire" }
      },
      {
        rulePriority = 2,
        description  = "Keep last N images (any tag)",
        selection = {
          tagStatus   = "any",
          countType   = "imageCountMoreThan",
          countNumber = var.images_to_keep
        },
        action = { type = "expire" }
      }
    ]
  })
}

output "repository_names" { value = [for r in aws_ecr_repository.repos : r.name] }
output "repository_urls"  { value = { for k, r in aws_ecr_repository.repos : k => r.repository_url } }
