resource "aws_lambda_function" "single_account_onboarding" {
  function_name = (var.role_name_suffix != "") ? "upwind-single-account-onboarding-${var.role_name_suffix}" : "upwind-single-account-onboarding"
  role          = aws_iam_role.lambda_execution_role.arn
  handler       = "upwind_single_account_onboard.lambda_handler"
  runtime       = "python3.13"
  architectures = ["x86_64"]
  timeout       = 30
  s3_bucket = (contains(["DEV", "DEV-EU"], upper(var.deployment_region)) || var.upwind_dev_environment) ? join("-", [
    local.serverless_bucket_prefix,
    "dev",
    data.aws_region.current.region
    ]) : join("-", [
    local.serverless_bucket_prefix,
    data.aws_region.current.region
  ])
  s3_key = "single-account-onboarding/single-account-onboarding.zip"

  logging_config {
    log_format = "JSON"
    log_group  = aws_cloudwatch_log_group.single_account_onboarding.name
  }

  environment {
    variables = {
      UPWIND_CLIENT_CREDENTIALS_ARN = (var.upwind_client_credentials_secret_arn == null) ? one(aws_secretsmanager_secret.onboarding[*].id) : var.upwind_client_credentials_secret_arn
      UPWIND_DEPLOYMENT_REGION      = var.deployment_region
      UPWIND_CLOUD_ORG_ID           = var.cloud_organization_id
    }
  }

  tags = merge(
    var.custom_tags,
    { "upwind:aws:Component" = "Onboarding" },
  )

  depends_on = [aws_secretsmanager_secret_version.onboarding]
}

resource "aws_cloudwatch_log_group" "single_account_onboarding" {
  name              = (var.role_name_suffix != "") ? "/aws/lambda/upwind-single-account-onboarding-${var.role_name_suffix}" : "/aws/lambda/upwind-single-account-onboarding"
  retention_in_days = 1

  tags = merge(
    var.custom_tags,
    { "upwind:aws:Component" = "Onboarding" },
  )
}

# Registers the account with Upwind once, when it is created (CloudFormation uses a custom resource).
resource "aws_lambda_invocation" "single_account_onboarding" {
  function_name   = aws_lambda_function.single_account_onboarding.function_name
  input           = jsonencode({})
  lifecycle_scope = "CREATE_ONLY"
  depends_on      = [aws_iam_role_policy.lambda_execution_policy]
}
