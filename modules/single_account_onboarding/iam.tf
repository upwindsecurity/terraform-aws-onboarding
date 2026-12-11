resource "aws_iam_role" "lambda_execution_role" {
  name = (var.role_name_suffix != "") ? join("", [
    var.upwind_lambda_execution_role_name,
    "-",
    var.role_name_suffix
  ]) : var.upwind_lambda_execution_role_name
  path                 = (var.iam_role_path != "/") ? var.iam_role_path : null
  permissions_boundary = (var.permissions_boundary != null) ? (can(regex("^arn:", var.permissions_boundary))) ? var.permissions_boundary : "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:policy/${var.permissions_boundary}" : null
  description          = "Grants Upwind Security the necessary permissions to read the current account and read client credential secret to register this account with the Upwind Security backend.\n"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = ["lambda.amazonaws.com"]
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = merge(
    var.custom_tags,
    {
      "upwind:aws:Component"      = "Onboarding"
      "upwind:aws:ReleaseVersion" = local.upwind_version
    },
  )
}

resource "aws_iam_role_policy" "lambda_execution_policy" {
  name = "OnboardingLambdaExecutionPermission"
  role = aws_iam_role.lambda_execution_role.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "GetUpwindClientSecret"
        Effect = "Allow"
        Action = ["secretsmanager:GetSecretValue"]
        # the given secret, else the one created for the Lambda
        Resource = [[
          var.upwind_client_credentials_secret_arn,
          join("", [
            var.upwind_client_credentials_secret_arn,
            "-??????"
          ])
        ], one(aws_secretsmanager_secret.onboarding[*].id)][(var.upwind_client_credentials_secret_arn != null) ? 0 : 1]
      },
      {
        Sid      = "GetCallerIdentity"
        Effect   = "Allow"
        Action   = ["sts:GetCallerIdentity"]
        Resource = ["*"]
      },
      {
        Sid    = "LambdaBasicExecution"
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = ["${aws_cloudwatch_log_group.single_account_onboarding.arn}:*"]
      },
      {
        Sid      = "DeleteSelf"
        Effect   = "Allow"
        Action   = ["lambda:DeleteFunction"]
        Resource = ["arn:${data.aws_partition.current.partition}:lambda:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:function:${(var.role_name_suffix != "") ? "upwind-single-account-onboarding-${var.role_name_suffix}" : "upwind-single-account-onboarding"}"]
      }
    ]
  })
}
