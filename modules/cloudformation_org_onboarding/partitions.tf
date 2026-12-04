locals {
  partitions = {
    "aws" = {
      trusted_account           = "340457201789"
      publishing_account        = "693339160499"
      ec2_principal             = "ec2.amazonaws.com"
      templates_path            = "get.upwind.io/cfn/templates"
      template_urls             = ["https://s3.amazonaws.com/get.upwind.io/cfn/templates/*", "https://s3.us-east-1.amazonaws.com/get.upwind.io/cfn/templates/*"]
      serverless_bucket_prefix  = "upwind-serverless-functions"
      cloud_scanner_lambda_code = ["arn:aws:s3:::upwind-serverless-functions-*/integrations/cloudscanner/*"]
      cloud_scanner_artifacts   = ["arn:aws:s3:::upwind-get-prod-*/*", "arn:aws:s3:::upwind-releases-prod-*/*"]
    }
    "aws-cn" = {
      trusted_account           = "720941505893"
      publishing_account        = "720941505893"
      ec2_principal             = "ec2.amazonaws.com.cn"
      templates_path            = "upwind-get-dev-cn-northwest-1/cfn/templates"
      template_urls             = ["https://s3.cn-northwest-1.amazonaws.com.cn/upwind-get-dev-cn-northwest-1/cfn/templates/*"]
      serverless_bucket_prefix  = "upwind-serverless-functions"
      cloud_scanner_lambda_code = ["arn:aws-cn:s3:::upwind-serverless-functions-*/integrations/cloudscanner/*"]
      cloud_scanner_artifacts   = ["arn:aws-cn:s3:::upwind-get-dev-*/*", "arn:aws-cn:s3:::upwind-releases-dev-*/*"]
    }
    "aws-us-gov" = {
      trusted_account           = "592368114658"
      publishing_account        = "592368114658"
      ec2_principal             = "ec2.amazonaws.com"
      templates_path            = "uw-cfn-templates-knox-us-gov-east-1/cfn/templates"
      template_urls             = ["https://s3.us-gov-east-1.amazonaws.com/uw-cfn-templates-knox-us-gov-east-1/cfn/templates/*"]
      serverless_bucket_prefix  = "upwind-serverless-functions"
      cloud_scanner_lambda_code = ["arn:aws-us-gov:s3:::upwind-serverless-functions-*/integrations/cloudscanner/*"]
      cloud_scanner_artifacts   = ["arn:aws-us-gov:s3:::upwind-get-prod-*/*", "arn:aws-us-gov:s3:::upwind-releases-prod-*/*"]
    }
    "aws-dev" = {
      trusted_account           = "027696145188"
      publishing_account        = "693339160499"
      ec2_principal             = "ec2.amazonaws.com"
      templates_path            = "get.upwind.dev/cfn/templates"
      template_urls             = ["https://s3.amazonaws.com/get.upwind.dev/cfn/templates/*", "https://s3.us-east-1.amazonaws.com/get.upwind.dev/cfn/templates/*"]
      serverless_bucket_prefix  = "upwind-serverless-functions-dev"
      cloud_scanner_lambda_code = ["arn:aws:s3:::upwind-serverless-functions-*/integrations/cloudscanner/*"]
      cloud_scanner_artifacts   = ["arn:aws:s3:::upwind-get-dev-*/*", "arn:aws:s3:::upwind-releases-dev-*/*"]
    }
    "aws-cn-dev" = {
      trusted_account           = "720941505893"
      publishing_account        = "720941505893"
      ec2_principal             = "ec2.amazonaws.com.cn"
      templates_path            = "upwind-get-dev-cn-northwest-1/cfn/templates"
      template_urls             = ["https://s3.cn-northwest-1.amazonaws.com.cn/upwind-get-dev-cn-northwest-1/cfn/templates/*"]
      serverless_bucket_prefix  = "upwind-serverless-functions"
      cloud_scanner_lambda_code = ["arn:aws-cn:s3:::upwind-serverless-functions-*/integrations/cloudscanner/*"]
      cloud_scanner_artifacts   = ["arn:aws-cn:s3:::upwind-get-dev-*/*", "arn:aws-cn:s3:::upwind-releases-dev-*/*"]
    }
    "aws-us-gov-dev" = {
      trusted_account           = "592368114658"
      publishing_account        = "592368114658"
      ec2_principal             = "ec2.amazonaws.com"
      templates_path            = "uw-cfn-templates-knox-us-gov-east-1/cfn/templates"
      template_urls             = ["https://s3.us-gov-east-1.amazonaws.com/uw-cfn-templates-knox-us-gov-east-1/cfn/templates/*"]
      serverless_bucket_prefix  = "upwind-serverless-functions"
      cloud_scanner_lambda_code = ["arn:aws-us-gov:s3:::upwind-serverless-functions-*/integrations/cloudscanner/*"]
      cloud_scanner_artifacts   = ["arn:aws-us-gov:s3:::upwind-get-prod-*/*", "arn:aws-us-gov:s3:::upwind-releases-prod-*/*"]
    }
  }
  # upwind_dev_environment selects the Upwind dev environment's values (the <partition>-dev entries)
  partition = local.partitions["${data.aws_partition.current.partition}${var.upwind_dev_environment ? "-dev" : ""}"]

  # The combined template published for cfn_release_version (the latest when null), in the partition's templates
  # bucket, unless cloudformation_template_url names another.
  template_version = local.cfn_release_version == null ? "" : ".${local.cfn_release_version}"
  template_url = coalesce(
    var.cloudformation_template_url,
    "${trimsuffix(local.partition.template_urls[0], "*")}iam/cross-account-roles/v3/upwind-combined-org-onboarding${local.template_version}.yaml"
  )
}
