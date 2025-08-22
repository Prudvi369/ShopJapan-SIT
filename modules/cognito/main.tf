locals { name = lower(join("-", [var.project, var.env, "cognito-users", var.region])) } # sj-sit-cognito-users-ap-northeast-1

resource "aws_cognito_user_pool" "this" {
  name = local.name

  auto_verified_attributes = ["email"]

  password_policy {
    minimum_length    = 8
    require_lowercase = true
    require_numbers   = true
    require_symbols   = false
    require_uppercase = true
  }

  tags = var.tags
}

resource "aws_cognito_user_pool_client" "app" {
  name         = "${var.project}-${var.env}-cognito-client-${var.region}"
  user_pool_id = aws_cognito_user_pool.this.id

  explicit_auth_flows = [
    "ALLOW_REFRESH_TOKEN_AUTH",
    "ALLOW_USER_PASSWORD_AUTH",
    "ALLOW_USER_SRP_AUTH"
  ]

  generate_secret = false
}

output "user_pool_id"  { value = aws_cognito_user_pool.this.id }
output "app_client_id" { value = aws_cognito_user_pool_client.app.id }
