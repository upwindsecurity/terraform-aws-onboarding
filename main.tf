# This module can be applied to each AWS account within the organisations seperately,
# and will create IAM roles and resources for each account as described in the README.

data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}
data "aws_region" "current" {}

# The Org discovery only needs to be created in the management account
module "org_discovery_role" {
  count = local.condition_is_management_account && !var.is_virtual_organization ? 1 : 0

  source = "./modules/iam_org_discovery_role"

  trusted_account_id                          = local.upwind_trusted_account_id
  external_id                                 = var.external_id
  iam_role_path                               = var.iam_role_path
  org_discovery_role_name                     = local.organization_account_service_role_name
  orchestrator_account_id                     = var.orchestrator_account_id
  account_service_role_name                   = local.account_service_role_name
  cloudscanner_admin_role_name                = local.cloudscanner_admin_role_name
  is_saas_mode                                = local.condition_is_saas_mode
  cloudscanner_saas_customer_assume_role_name = local.condition_is_saas_mode ? local.cloudscanner_saas_customer_assume_role_name : null
  custom_tags                                 = var.custom_tags
  permissions_boundary                        = var.organization_role_permissions_boundary
  additional_orchestrator_account_ids         = var.additional_orchestrator_account_ids
  ssm_parameter_prefix                        = local.ssm_parameter_prefix
}

# The Account Service role will be installed in all accounts but for the management account
# where it is only installed optionally.
module "account_service_role" {
  count = (!local.condition_is_management_account ||
  (local.condition_is_management_account && var.install_roles_in_management_account)) ? 1 : 0

  depends_on = [module.cloudscanner_secret]

  source = "./modules/iam_account_service_role"

  trusted_account_id               = local.upwind_trusted_account_id
  external_id                      = var.external_id
  iam_role_path                    = var.iam_role_path
  upwind_dev_environment           = var.upwind_dev_environment
  account_service_role_name        = local.account_service_role_name
  cloudscanner_admin_role_name     = local.cloudscanner_admin_role_name
  cloudscanner_execution_role_name = local.cloudscanner_execution_role_name
  custom_tags                      = var.custom_tags

  # Pass the names for the managed policies
  account_service_cloudformation_policy_name           = local.account_service_role_cloudformation_policy_name
  account_service_cloudscanner_ec2_policy_name         = local.account_service_role_cloudscanner_ec2_policy_name
  account_service_cloudscanner_policy_name             = local.account_service_role_cloudscanner_policy_name
  account_service_cloudscanner_ec2_network_policy_name = local.account_service_cloudscanner_ec2_network_policy_name

  # Set the secret - either to the created secret or the ARN provided
  cloudscanner_secret_arn = local.condition_create_cloudscanner_secret ? one(module.cloudscanner_secret[*]).secret.arn : (local.condition_cloudscanner_use_arn ? local.given_cloudscanner_secret_arn : null)

  # The management account could be chosen as the orchestrator account (not recommended), so the role should be
  # created with the additional permissions
  # The CloudScanner management policies go where the admin role does (not the default orchestrator in SaaS mode).
  apply_for_orchestrator_account = local.condition_create_orchestration_account_resources

  # Provide conditional features
  upwind_feature_dspm_enabled                       = var.upwind_feature_dspm_enabled
  upwind_feature_dspm_rds_enabled                   = var.upwind_feature_dspm_rds_enabled
  upwind_feature_dspm_account_whitelist             = var.upwind_feature_dspm_account_whitelist
  upwind_feature_dspm_rds_account_allowlist         = var.upwind_feature_dspm_rds_account_allowlist
  upwind_cloudscanner_management_enabled            = var.upwind_cloudscanner_management_enabled
  upwind_include_ec2_network_management_permissions = var.upwind_include_ec2_network_management_permissions

  # Agentless Kubernetes
  upwind_agentless_k8s_access_entries_enabled              = var.upwind_agentless_k8s_access_entries_enabled
  upwind_agentless_k8s_ssm_enabled                         = var.upwind_agentless_k8s_ssm_enabled
  upwind_agentless_k8s_eks_admin_view_policy_enabled       = var.upwind_agentless_k8s_eks_admin_view_policy_enabled
  upwind_agentless_k8s_account_whitelist                   = var.upwind_agentless_k8s_account_whitelist
  current_account_id                                       = data.aws_caller_identity.current.account_id
  account_service_agentless_k8s_access_entries_policy_name = local.account_service_agentless_k8s_access_entries_policy_name
  account_service_agentless_k8s_ssm_policy_name            = local.account_service_agentless_k8s_ssm_policy_name

  # SaaS mode tags
  is_saas_mode                                = local.condition_is_saas_mode
  cloudscanner_saas_customer_assume_role_name = local.condition_is_saas_mode ? local.cloudscanner_saas_customer_assume_role_name : null
  permissions_boundary                        = var.account_service_role_permissions_boundary
  upwind_enable_self_managed_kms_key          = var.upwind_enable_self_managed_kms_key
  is_virtual_organization                     = var.is_virtual_organization
  orchestrator_account_id                     = var.orchestrator_account_id
  enable_securityhub_integration              = var.enable_securityhub_integration
  role_name_suffix                            = var.role_name_suffix
  additional_orchestrator_account_ids         = var.additional_orchestrator_account_ids
  ssm_parameter_prefix                        = var.ssm_parameter_prefix
}

# Create the CloudScanner admin role in the orchestrator accounts (in SaaS mode, only the additional ones).
module "cloudscanner_admin_role" {
  count = local.condition_create_orchestration_account_resources ? 1 : 0

  source = "./modules/iam_cloudscanner_admin_role"

  iam_role_path                        = var.iam_role_path
  upwind_dev_environment               = var.upwind_dev_environment
  cloudscanner_admin_role_name         = local.cloudscanner_admin_role_name
  cloudscanner_admin_role_profile_name = local.cloudscanner_admin_role_profile_name
  cloudscanner_execution_role_name     = local.cloudscanner_execution_role_name
  custom_tags                          = var.custom_tags

  # Set the secret - either to the created secret or the ARN provided
  cloudscanner_secret_arn = local.condition_create_cloudscanner_secret ? one(module.cloudscanner_secret[*]).secret.arn : (local.condition_cloudscanner_use_arn ? local.given_cloudscanner_secret_arn : null)
  # The created secret is granted by name pattern when it has the default name, otherwise by its ARN.
  create_cloudscanner_secret     = local.condition_create_cloudscanner_secret && var.cloudscanner_secret_name == local.default_cloudscanner_secret_name
  credentials_secret_name_prefix = var.credentials_secret_name_prefix
  role_name_suffix               = var.role_name_suffix
  orchestrator_account_id        = var.orchestrator_account_id
  dspm_rds_enabled               = local.dspm_rds_enabled

  permissions_boundary = var.cloudscanner_administration_role_permissions_boundary
}

# The CloudScanner execution role should be created in all accounts which are to be scanned. Optionally,
# this may include the management account.
module "cloudscanner_execution_role" {
  count = (local.condition_has_orchestrator_account_id &&
  (!local.condition_is_management_account || (local.condition_is_management_account && var.install_roles_in_management_account))) ? 1 : 0

  source = "./modules/iam_cloudscanner_execution_role"

  iam_role_path                       = var.iam_role_path
  orchestrator_account_id             = var.orchestrator_account_id
  additional_orchestrator_account_ids = var.additional_orchestrator_account_ids
  cloudscanner_admin_role_name        = local.cloudscanner_admin_role_name
  cloudscanner_execution_role_name    = local.cloudscanner_execution_role_name
  custom_tags                         = var.custom_tags

  # Provide conditional features
  upwind_feature_dspm_enabled           = var.upwind_feature_dspm_enabled
  upwind_feature_dspm_account_whitelist = var.upwind_feature_dspm_account_whitelist


  # SaaS mode trust policy
  is_saas_mode                                = local.condition_is_saas_mode
  cloudscanner_saas_customer_assume_role_name = local.cloudscanner_saas_customer_assume_role_name
  permissions_boundary                        = var.cloudscanner_execution_role_permissions_boundary
}

# ------------------------------------------------------------------------------------------------
# DSPM RDS scanning permissions, created only when DSPM RDS is enabled for this account. Managed rather
# than inline so they do not count against either role's inline-policy size budget.
# - cloudscanner_dspm_rds: attached to the CloudScanner administration role (the executor lambda runs as it).
# - cloudscanner_dspm_rds_execution: the least-privilege set attached to the execution role (assumed
#   cross-account for the member-side snapshot / share / delete).
# The VPC ENI permissions for the in-VPC executor lambda are an inline policy of the administration role.
# Creates and copies require our tag on the new resource (aws:RequestTag); modifies, shares, and deletes are
# restricted to our own tagged resources (aws:ResourceTag).
# ------------------------------------------------------------------------------------------------
resource "aws_iam_policy" "cloudscanner_dspm_rds" {
  # Gated by upwind_feature_dspm_rds_enabled, which defaults to false.
  count = local.dspm_rds_enabled && (length(module.cloudscanner_execution_role) > 0 || length(module.cloudscanner_admin_role) > 0) ? 1 : 0

  name = local.cloudscanner_dspm_rds_policy_name
  path = (var.iam_role_path != "/") ? var.iam_role_path : null

  lifecycle {
    precondition {
      condition     = local.cloudscanner_dspm_rds_policy_name != local.cloudscanner_dspm_rds_execution_policy_name
      error_message = "cloudscanner_dspm_rds_policy_name and cloudscanner_dspm_rds_execution_policy_name must be different."
    }
  }
  description = "Upwind DSPM RDS scanning permissions: create, copy, restore, share, and delete Upwind-tagged RDS snapshots and scan copies, perform the KMS re-encryption, and log in to discover databases."

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      # RDS describes take no resource or tag scoping.
      {
        Sid    = "DspmRdsDescribe"
        Effect = "Allow"
        Action = [
          "rds:DescribeDBInstances",
          "rds:DescribeDBClusters",
          "rds:DescribeDBSnapshots",
          "rds:DescribeDBClusterSnapshots"
        ]
        Resource = "*"
      },
      {
        Sid    = "DspmRdsCreateSnapshots"
        Effect = "Allow"
        Action = [
          "rds:CreateDBSnapshot",
          "rds:CreateDBClusterSnapshot"
        ]
        Resource = [
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:db:*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:cluster:*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:snapshot:*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:cluster-snapshot:*"
        ]
        Condition = {
          StringEquals = { "aws:RequestTag/UpwindComponent" = "CloudScanner" }
        }
      },
      # The copy source may be a cross-account shared snapshot (untagged here, as tags do not cross
      # accounts), so only the new copy carries the tag condition. The account segment stays * for
      # the same reason: the source snapshot lives in the member account, not this one.
      {
        Sid    = "DspmRdsCopySnapshots"
        Effect = "Allow"
        Action = [
          "rds:CopyDBSnapshot",
          "rds:CopyDBClusterSnapshot"
        ]
        Resource = [
          "arn:${data.aws_partition.current.partition}:rds:*:*:snapshot:*",
          "arn:${data.aws_partition.current.partition}:rds:*:*:cluster-snapshot:*"
        ]
        Condition = {
          StringEquals = { "aws:RequestTag/UpwindComponent" = "CloudScanner" }
        }
      },
      {
        Sid    = "DspmRdsRestore"
        Effect = "Allow"
        Action = [
          "rds:RestoreDBInstanceFromDBSnapshot",
          "rds:RestoreDBClusterFromSnapshot",
          "rds:CreateDBInstance"
        ]
        Resource = [
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:db:*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:cluster:*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:snapshot:*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:cluster-snapshot:*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:subgrp:*"
        ]
        Condition = {
          StringEquals = { "aws:RequestTag/UpwindComponent" = "CloudScanner" }
        }
      },
      # RDS authorises the Tags field on create/copy/restore as a separate rds:AddTagsToResource call against
      # the new resource, and the same action is also the standalone tagging API. The two statements below
      # split those cases so the role can never apply the component tag to a resource it does not already own.
      # RDS has no equivalent of ec2:CreateAction, so "being created" is detected as the target not yet
      # carrying the component tag, with the cloudscanner-dspm- name prefix the state machine gives everything
      # the executor creates as the second guard.
      #
      # Claim on create: the request carries UpwindComponent=CloudScanner and the target has no component tag
      # yet. This is what fires inside create/copy/restore. Any other tag keys may accompany it so the new
      # resource also carries the customer's own tags.
      {
        Sid    = "DspmRdsTagOnCreate"
        Effect = "Allow"
        Action = ["rds:AddTagsToResource"]
        Resource = [
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:db:cloudscanner-dspm-*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:cluster:cloudscanner-dspm-*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:snapshot:cloudscanner-dspm-*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:cluster-snapshot:cloudscanner-dspm-*"
        ]
        Condition = {
          StringEquals = { "aws:RequestTag/UpwindComponent" = "CloudScanner" }
          Null         = { "aws:ResourceTag/UpwindComponent" = "true" }
        }
      },
      # Tag own resources: arbitrary customer tags may be added later to resources already marked as ours.
      # The component key may only appear in the request if it restates CloudScanner, so its value cannot be
      # changed here, and nothing allows it to be introduced on a resource that does not already have it.
      {
        Sid    = "DspmRdsTagOwn"
        Effect = "Allow"
        Action = ["rds:AddTagsToResource"]
        Resource = [
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:db:cloudscanner-dspm-*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:cluster:cloudscanner-dspm-*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:snapshot:cloudscanner-dspm-*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:cluster-snapshot:cloudscanner-dspm-*"
        ]
        Condition = {
          StringEquals         = { "aws:ResourceTag/UpwindComponent" = "CloudScanner" }
          StringEqualsIfExists = { "aws:RequestTag/UpwindComponent" = "CloudScanner" }
        }
      },
      {
        Sid    = "DspmRdsModifyOwn"
        Effect = "Allow"
        Action = [
          "rds:ModifyDBInstance",
          "rds:ModifyDBCluster"
        ]
        Resource = [
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:db:*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:cluster:*"
        ]
        Condition = {
          StringEquals = { "aws:ResourceTag/UpwindComponent" = "CloudScanner" }
        }
      },
      {
        Sid    = "DspmRdsShareSnapshots"
        Effect = "Allow"
        Action = [
          "rds:ModifyDBSnapshotAttribute",
          "rds:ModifyDBClusterSnapshotAttribute"
        ]
        Resource = [
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:snapshot:*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:cluster-snapshot:*"
        ]
        Condition = {
          StringEquals = { "aws:ResourceTag/UpwindComponent" = "CloudScanner" }
        }
      },
      {
        Sid    = "DspmRdsDeleteOwn"
        Effect = "Allow"
        Action = [
          "rds:DeleteDBInstance",
          "rds:DeleteDBCluster",
          "rds:DeleteDBSnapshot",
          "rds:DeleteDBClusterSnapshot"
        ]
        Resource = [
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:db:*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:cluster:*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:snapshot:*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:cluster-snapshot:*"
        ]
        Condition = {
          StringEquals = { "aws:ResourceTag/UpwindComponent" = "CloudScanner" }
        }
      },
      # KMS for the re-encryption copy, used by RDS via kms:ViaService.
      {
        Sid    = "DspmRdsKms"
        Effect = "Allow"
        Action = [
          "kms:DescribeKey",
          "kms:CreateGrant",
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*"
        ]
        Resource = "*"
        Condition = {
          StringLike = { "kms:ViaService" = "rds.*.${data.aws_partition.current.dns_suffix}" }
        }
      },
      # Discovery IAM token, scoped to the discovery user (must match UPWIND_DSPM_DB_USER).
      {
        Sid      = "DspmRdsDbConnect"
        Effect   = "Allow"
        Action   = ["rds-db:connect"]
        Resource = "arn:${data.aws_partition.current.partition}:rds-db:*:${data.aws_caller_identity.current.account_id}:dbuser:*/upwind_scanner"
      },
      {
        Sid      = "RdsLinkedRoleCreatePolicy"
        Effect   = "Allow"
        Action   = ["iam:CreateServiceLinkedRole"]
        Resource = ["arn:${data.aws_partition.current.partition}:iam::*:role/aws-service-role/rds.amazonaws.com/AWSServiceRoleForRDS*"]
        Condition = {
          StringLike = { "iam:AWSServiceName" = "rds.amazonaws.com" }
        }
      }
    ]
  })
}

resource "aws_iam_policy" "cloudscanner_dspm_rds_execution" {
  count = local.dspm_rds_enabled && length(module.cloudscanner_execution_role) > 0 ? 1 : 0

  name        = local.cloudscanner_dspm_rds_execution_policy_name
  path        = (var.iam_role_path != "/") ? var.iam_role_path : null
  description = "Upwind DSPM RDS scanning permissions: create, copy, restore, share, and delete Upwind-tagged RDS snapshots and scan copies, perform the KMS re-encryption, and log in to discover databases."

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      # RDS describes take no resource or tag scoping.
      {
        Sid    = "DspmRdsDescribe"
        Effect = "Allow"
        Action = [
          "rds:DescribeDBInstances",
          "rds:DescribeDBClusters",
          "rds:DescribeDBSnapshots",
          "rds:DescribeDBClusterSnapshots"
        ]
        Resource = "*"
      },
      {
        Sid    = "DspmRdsCreateSnapshots"
        Effect = "Allow"
        Action = [
          "rds:CreateDBSnapshot",
          "rds:CreateDBClusterSnapshot"
        ]
        Resource = [
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:db:*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:cluster:*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:snapshot:*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:cluster-snapshot:*"
        ]
        Condition = {
          StringEquals = { "aws:RequestTag/UpwindComponent" = "CloudScanner" }
        }
      },
      # Copy (re-encryption), as for EBS snapshots: the source snapshot must already be tagged, and the
      # new copy must be created with the same tag.
      {
        Sid    = "DspmRdsCopyTaggedSnapshotsExistingSnapshot"
        Effect = "Allow"
        Action = [
          "rds:CopyDBSnapshot",
          "rds:CopyDBClusterSnapshot"
        ]
        Resource = [
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:snapshot:*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:cluster-snapshot:*"
        ]
        Condition = {
          StringEquals = { "aws:ResourceTag/UpwindComponent" = "CloudScanner" }
        }
      },
      {
        Sid    = "DspmRdsCopyTaggedSnapshotToNewSnapshot"
        Effect = "Allow"
        Action = [
          "rds:CopyDBSnapshot",
          "rds:CopyDBClusterSnapshot"
        ]
        Resource = [
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:snapshot:*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:cluster-snapshot:*"
        ]
        Condition = {
          StringEquals = { "aws:RequestTag/UpwindComponent" = "CloudScanner" }
        }
      },
      {
        Sid    = "DspmRdsTagOnCreate"
        Effect = "Allow"
        Action = ["rds:AddTagsToResource"]
        Resource = [
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:snapshot:cloudscanner-dspm-*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:cluster-snapshot:cloudscanner-dspm-*"
        ]
        Condition = {
          StringEquals = { "aws:RequestTag/UpwindComponent" = "CloudScanner" }
        }
      },
      {
        Sid    = "DspmRdsShareSnapshots"
        Effect = "Allow"
        Action = [
          "rds:ModifyDBSnapshotAttribute",
          "rds:ModifyDBClusterSnapshotAttribute"
        ]
        Resource = [
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:snapshot:*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:cluster-snapshot:*"
        ]
        Condition = {
          StringEquals = { "aws:ResourceTag/UpwindComponent" = "CloudScanner" }
        }
      },
      {
        Sid    = "DspmRdsDeleteOwn"
        Effect = "Allow"
        Action = [
          "rds:DeleteDBSnapshot",
          "rds:DeleteDBClusterSnapshot"
        ]
        Resource = [
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:snapshot:*",
          "arn:${data.aws_partition.current.partition}:rds:*:${data.aws_caller_identity.current.account_id}:cluster-snapshot:*"
        ]
        Condition = {
          StringEquals = { "aws:ResourceTag/UpwindComponent" = "CloudScanner" }
        }
      },
      # KMS for the re-encryption copy, used by RDS via kms:ViaService.
      {
        Sid    = "DspmRdsKms"
        Effect = "Allow"
        Action = [
          "kms:DescribeKey",
          "kms:CreateGrant",
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*"
        ]
        Resource = "*"
        Condition = {
          StringLike = { "kms:ViaService" = "rds.*.${data.aws_partition.current.dns_suffix}" }
        }
      }
    ]
  })
}

# Attach the least-privilege execution policy to the execution role (member-side ops via cross-account assume).
resource "aws_iam_role_policy_attachment" "cloudscanner_execution_role_dspm_rds" {
  count = local.dspm_rds_enabled && length(module.cloudscanner_execution_role) > 0 ? 1 : 0

  role       = module.cloudscanner_execution_role[0].iam_role.name
  policy_arn = aws_iam_policy.cloudscanner_dspm_rds_execution[0].arn
}

# Attach the DSPM RDS policy to the administration role (the executor lambda runs as it).
resource "aws_iam_role_policy_attachment" "cloudscanner_admin_role_dspm_rds" {
  count = local.dspm_rds_enabled && length(module.cloudscanner_admin_role) > 0 ? 1 : 0

  role       = module.cloudscanner_admin_role[0].iam_role.name
  policy_arn = aws_iam_policy.cloudscanner_dspm_rds[0].arn
}

# Attach the VPC ENI policy to the administration role only (only it runs the in-VPC executor lambda).
# The onboarding settings (JSON) in each orchestrator account, default and additional. Upwind reads them
# through the Account Service role.
resource "aws_ssm_parameter" "cloudscanner_settings" {
  count = local.condition_is_any_orchestrator_account ? 1 : 0

  name = join("", [
    local.ssm_parameter_prefix,
    "/settings1"
  ])
  description    = "Upwind CloudScanner Onboarded Settings Parameter 1 (json)"
  type           = "String"
  insecure_value = "{\"version\":1,\"releaseVersion\":\"${local.upwind_version}\",\"secretARN\":\"${local.condition_create_cloudscanner_secret ? one(module.cloudscanner_secret[*].secret.arn) : local.given_cloudscanner_secret_arn}\",\"executionRoleName\":\"${var.iam_role_path}${local.cloudscanner_execution_role_name}\", \"instanceProfile\":\"${local.condition_create_orchestration_account_resources ? one(module.cloudscanner_admin_role[*].instance_profile.arn) : ""}\",\"adminRoleId\":\"${local.condition_create_orchestration_account_resources ? one(module.cloudscanner_admin_role[*].iam_role.unique_id) : ""}\",\"adminRoleName\":\"${local.condition_create_orchestration_account_resources ? join("", [var.iam_role_path, local.cloudscanner_admin_role_name]) : ""}\", \"additionalOrchestratorAccountIds\":${(join("", var.additional_orchestrator_account_ids) != "") ? join("", ["[\"", join("\",\"", var.additional_orchestrator_account_ids), "\"]"]) : "[]"},\"outpostOnlyAccountIds\":${(join("", var.outpost_only_account_ids) != "") ? join("", ["[\"", join("\",\"", var.outpost_only_account_ids), "\"]"]) : "[]"}, \"features\":{\"dspm\":${(local.condition_has_orchestrator_account_id && local.dspm_enabled) ? "true" : "false"},\"dspmRds\":${(local.condition_has_orchestrator_account_id && local.dspm_rds_enabled) ? "true" : "false"},\"csAutomation\":${(local.condition_create_orchestration_account_resources && var.upwind_cloudscanner_management_enabled) ? "true" : "false"},\"csNetwork\":${(local.condition_create_orchestration_account_resources && var.upwind_cloudscanner_management_enabled && var.upwind_include_ec2_network_management_permissions) ? "true" : "false"},\"byok\":${var.upwind_enable_self_managed_kms_key ? "true" : "false"}}}"

  tags = merge(
    var.custom_tags,
    {
      "upwind:aws:Component"      = "Onboarding"
      "UpwindComponent"           = "CloudScanner"
      "upwind:aws:ReleaseVersion" = local.upwind_version
    }
  )
}

# Create the CloudScanner secret in the orchestrator account or 
# in target account if using single account onboarding lambda if not using a provided ARN.
# If the orchestrator account is the management account, only create the secret if the install roles
# has been configured
module "cloudscanner_secret" {
  count = local.condition_create_cloudscanner_secret ? 1 : 0

  source = "./modules/cloudscanner_auth_secret"

  secret_name       = local.cloudscanner_secret_name
  auth_client_id    = var.upwind_cloudscanner_auth_client_id
  auth_secret_value = var.upwind_cloudscanner_auth_secret_value
  custom_tags       = var.custom_tags
}

# In SaaS mode, create the customer assume role in the orchestrator account.
# Upwind's SaaS account assumes this role to perform scanning operations.
module "cloudscanner_saas_customer_assume_role" {
  count = local.condition_create_customer_assume_role ? 1 : 0

  source = "./modules/iam_cloudscanner_saas_customer_assume_role"

  iam_role_path                    = var.iam_role_path
  role_name                        = local.cloudscanner_saas_customer_assume_role_name
  saas_trusted_account_id          = local.saas_trusted_account_id
  external_id                      = var.external_id
  cloudscanner_execution_role_name = local.cloudscanner_execution_role_name
  custom_tags                      = var.custom_tags
  outpost_only_account_ids         = var.outpost_only_account_ids
  permissions_boundary             = var.cloudscanner_saas_customer_assume_role_permissions_boundary
  dspm_enabled                     = local.dspm_enabled
  dspm_rds_enabled                 = local.dspm_rds_enabled
}

# For virtual organizations, each account onboards itself: a one-shot Lambda registers the account
# with Upwind using the client credentials stored in the secret created by this module.
module "single_account_onboarding" {
  count = local.condition_create_single_account_onboarding_lambda ? 1 : 0

  source = "./modules/single_account_onboarding"

  cloud_organization_id           = var.upwind_cloud_organization_id
  upwind_serverless_bucket_prefix = var.upwind_serverless_bucket_prefix
  upwind_dev_environment          = var.upwind_dev_environment
  deployment_region               = var.deployment_region
  role_name_suffix                = var.role_name_suffix != null ? var.role_name_suffix : ""
  iam_role_path                   = var.iam_role_path
  permissions_boundary            = var.single_account_onboarding_role_permissions_boundary
  custom_tags                     = var.custom_tags
  credentials_secret_name_prefix  = var.credentials_secret_name_prefix
  # the Lambda's own secret (snake_case keys), unless an existing secret is given
  upwind_client_credentials_secret_arn = local.condition_cloudscanner_use_arn ? local.given_cloudscanner_secret_arn : null
  upwind_client_id                     = var.upwind_cloudscanner_auth_client_id
  upwind_client_secret                 = var.upwind_cloudscanner_auth_secret_value

  # Run the virtual organization preconditions before any resource in this module is planned.
  depends_on = [null_resource.validate_virtual_organization]
}

# Using a null resource so that we can avail of the precondition rules to
# perform extra validation when installing into the management account
resource "null_resource" "validate_management_account" {
  count = (local.condition_is_management_account) ? 1 : 0
  lifecycle {
    precondition {
      condition     = (local.condition_is_any_orchestrator_account && var.install_roles_in_management_account) || !local.condition_is_any_orchestrator_account
      error_message = "When using the Management account as an Orchestrator account, the option to install the additional roles must be enabled."
    }
  }
}

# management_account_id must be supplied for AWS Organizationzal onboarding. 
# This value is not required for virtual organizations.
resource "null_resource" "validate_management_account_is_set_for_aws_organization" {
  lifecycle {
    precondition {
      condition     = var.management_account_id != null || var.is_virtual_organization
      error_message = "management_account_id is required for AWS Organization deployment"
    }
  }
}

resource "null_resource" "validate_cloudscanner_auth" {
  lifecycle {

    # Only validate if orchestrator is provided AND not in SaaS mode (in SaaS mode, only in the additional
    # orchestrator accounts, which get the CloudScanner admin role and secret)
    precondition {
      condition = (
        (local.condition_is_saas_mode && !local.condition_create_orchestration_account_resources) ||
        !local.condition_has_orchestrator_account_id ||
        local.condition_cloudscanner_has_any_secret_config
      )
      error_message = "CloudScanner auth is required when an orchestrator account is provided. Provide either a secret ARN or client_id and client_secret."
    }

    # If NOT using ARN → client_id must exist when secret exists
    precondition {
      condition = (
        (local.condition_is_saas_mode && !local.condition_create_orchestration_account_resources) ||
        !local.condition_has_orchestrator_account_id ||
        local.condition_cloudscanner_use_arn ||
        !local.condition_cloudscanner_secret_value_provided ||
        local.condition_cloudscanner_client_id_provided
      )
      error_message = "CloudScanner auth: client_id is missing. Client Secret and ID must be provided."
    }

    # If NOT using ARN → client_secret must exist when client_id exists
    precondition {
      condition = (
        (local.condition_is_saas_mode && !local.condition_create_orchestration_account_resources) ||
        !local.condition_has_orchestrator_account_id ||
        local.condition_cloudscanner_use_arn ||
        !local.condition_cloudscanner_client_id_provided ||
        local.condition_cloudscanner_secret_value_provided
      )
      error_message = "CloudScanner auth: client_secret is missing. Client Secret and ID must be provided."
    }

    # Cannot provide both ARN and inline
    precondition {
      condition = (
        (local.condition_is_saas_mode && !local.condition_create_orchestration_account_resources) ||
        !local.condition_has_orchestrator_account_id ||
        !local.condition_cloudscanner_invalid_both_provided
      )
      error_message = "CloudScanner auth: provide either a secret ARN OR client_id/client_secret, not both."
    }

    # Prevent partial inline ONLY when not using ARN
    precondition {
      condition = (
        (local.condition_is_saas_mode && !local.condition_create_orchestration_account_resources) ||
        !local.condition_has_orchestrator_account_id ||
        local.condition_cloudscanner_use_arn ||
        !local.condition_cloudscanner_partial_inline
      )
      error_message = "CloudScanner auth: both client_id and client_secret must be provided together."
    }
  }
}

resource "null_resource" "validate_saas_config" {
  lifecycle {
    precondition {
      condition     = !local.condition_is_saas_mode || var.orchestrator_account_id != null
      error_message = "orchestrator_account_id is required when is_saas = true."
    }
    precondition {
      condition     = !local.condition_is_saas_mode || var.cloudscanner_saas_trusted_account_id != null
      error_message = "cloudscanner_saas_trusted_account_id (the Upwind SaaS account ID) is required when is_saas = true."
    }
  }
}

resource "null_resource" "validate_orchestrator_accounts" {
  lifecycle {
    precondition {
      condition     = length(var.additional_orchestrator_account_ids) == 0 || var.orchestrator_account_id != null
      error_message = "additional_orchestrator_account_ids requires orchestrator_account_id - the additional orchestrator accounts augment the default orchestrator account."
    }
  }
}

resource "null_resource" "validate_cloudscanner_secret" {
  lifecycle {
    precondition {
      condition     = length(var.additional_orchestrator_account_ids) == 0 || !can(regex("^arn:", var.upwind_cloudscanner_auth_secret_arn))
      error_message = "With additional_orchestrator_account_ids, upwind_cloudscanner_auth_secret_arn must be a secret name (the secret of that name in each orchestrator account), not an ARN, which names a secret in one account only."
    }
  }
}

resource "null_resource" "validate_virtual_organization" {
  count = var.is_virtual_organization ? 1 : 0

  lifecycle {
    precondition {
      condition     = !local.condition_create_single_account_onboarding_lambda || (var.upwind_cloud_organization_id != null && var.upwind_cloud_organization_id != "")
      error_message = "upwind_cloud_organization_id is required when is_virtual_organization = true and upwind_single_account_onboarding_lambda_enabled = true."
    }
    precondition {
      condition     = local.condition_cloudscanner_has_any_secret_config || !local.condition_create_single_account_onboarding_lambda
      error_message = "upwind_cloudscanner_auth_secret_arn or upwind_cloudscanner_auth_client_id and upwind_cloudscanner_auth_secret_value are required when upwind_single_account_onboarding_lambda_enabled = true"
    }
    # Prevent partial inline credentials ONLY when not using ARN
    precondition {
      condition = (
        !local.condition_create_single_account_onboarding_lambda ||
        local.condition_cloudscanner_use_arn ||
        !local.condition_cloudscanner_partial_inline
      )
      error_message = "Single account onboarding: both upwind_cloudscanner_auth_client_id and upwind_cloudscanner_auth_secret_value must be provided together."
    }
    # Cannot provide both ARN and inline credentials
    precondition {
      condition = (
        !local.condition_create_single_account_onboarding_lambda ||
        !local.condition_cloudscanner_invalid_both_provided
      )
      error_message = "Single account onboarding: provide either upwind_cloudscanner_auth_secret_arn OR upwind_cloudscanner_auth_client_id/upwind_cloudscanner_auth_secret_value, not both."
    }
  }
}
