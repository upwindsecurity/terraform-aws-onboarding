locals {
  partitions = {
    "aws" = {
      trusted_account          = "340457201789"
      publishing_account       = "693339160499"
      templates_path           = "get.upwind.io/cfn/templates"
      template_urls            = ["https://s3.amazonaws.com/get.upwind.io/cfn/templates/*", "https://s3.us-east-1.amazonaws.com/get.upwind.io/cfn/templates/*"]
      serverless_bucket_prefix = "upwind-serverless-functions"
    }
    "aws-cn" = {
      trusted_account          = "720941505893"
      publishing_account       = "720941505893"
      templates_path           = "upwind-get-dev-cn-northwest-1/cfn/templates"
      template_urls            = ["https://s3.cn-northwest-1.amazonaws.com.cn/upwind-get-dev-cn-northwest-1/cfn/templates/*"]
      serverless_bucket_prefix = "upwind-serverless-functions"
    }
    "aws-us-gov" = {
      trusted_account          = "592368114658"
      publishing_account       = "592368114658"
      templates_path           = "uw-cfn-templates-knox-us-gov-east-1/cfn/templates"
      template_urls            = ["https://s3.us-gov-east-1.amazonaws.com/uw-cfn-templates-knox-us-gov-east-1/cfn/templates/*"]
      serverless_bucket_prefix = "upwind-serverless-functions"
    }
    "aws-dev" = {
      trusted_account          = "027696145188"
      publishing_account       = "693339160499"
      templates_path           = "get.upwind.dev/cfn/templates"
      template_urls            = ["https://s3.amazonaws.com/get.upwind.dev/cfn/templates/*", "https://s3.us-east-1.amazonaws.com/get.upwind.dev/cfn/templates/*"]
      serverless_bucket_prefix = "upwind-serverless-functions-dev"
    }
    "aws-cn-dev" = {
      trusted_account          = "720941505893"
      publishing_account       = "720941505893"
      templates_path           = "upwind-get-dev-cn-northwest-1/cfn/templates"
      template_urls            = ["https://s3.cn-northwest-1.amazonaws.com.cn/upwind-get-dev-cn-northwest-1/cfn/templates/*"]
      serverless_bucket_prefix = "upwind-serverless-functions"
    }
    "aws-us-gov-dev" = {
      trusted_account          = "592368114658"
      publishing_account       = "592368114658"
      templates_path           = "uw-cfn-templates-knox-us-gov-east-1/cfn/templates"
      template_urls            = ["https://s3.us-gov-east-1.amazonaws.com/uw-cfn-templates-knox-us-gov-east-1/cfn/templates/*"]
      serverless_bucket_prefix = "upwind-serverless-functions"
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
