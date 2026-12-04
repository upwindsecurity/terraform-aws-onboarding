# The credentials the Lambda registers the account with, unless upwind_client_credentials_secret_arn is given.
resource "aws_secretsmanager_secret" "onboarding" {
  count = var.upwind_client_credentials_secret_arn == null ? 1 : 0

  name                    = "${var.credentials_secret_name_prefix}/account-onboarding-credentials-${var.role_name_suffix}"
  description             = "Upwind Account Onboarding Credentials\n"
  recovery_window_in_days = 0

  tags = merge(
    var.custom_tags,
    { "upwind:aws:Component" = "Onboarding" },
  )
}

resource "aws_secretsmanager_secret_version" "onboarding" {
  count = var.upwind_client_credentials_secret_arn == null ? 1 : 0

  secret_id = aws_secretsmanager_secret.onboarding[0].id
  secret_string = jsonencode({
    client_id     = trimspace(var.upwind_client_id)
    client_secret = trimspace(var.upwind_client_secret)
  })
}
