data "aws_partition" "current" {}
data "aws_caller_identity" "current" {}

# The organization root: a service-managed StackSet's default deployment target.
data "aws_organizations_organization" "current" {
  count = local.default_to_organization_root ? 1 : 0
}

locals {
  service_managed              = var.permission_model == null || var.permission_model == "SERVICE_MANAGED"
  default_to_organization_root = local.service_managed && var.organizational_unit_ids == null
  organizational_unit_ids = (
    local.default_to_organization_root ? [data.aws_organizations_organization.current[0].roots[0].id] : var.organizational_unit_ids
  )

  stack_name = coalesce(
    var.stack_name,
    var.role_name_suffix == null || var.role_name_suffix == "" ? "UpwindOrgOnboarding" : "UpwindOrgOnboarding-${var.role_name_suffix}"
  )

  # Only the parameters set are passed: the others take the template's defaults.
  parameters = merge(
    {
      for name, value in {
        AWSAdministrationRoleARN                              = var.aws_administration_role_arn
        AWSExecutionRoleName                                  = var.aws_execution_role_name
        AccountServiceAgentlessK8sAccessEntriesPolicyName     = var.account_service_agentless_k8s_access_entries_policy_name
        AccountServiceAgentlessK8sSSMPolicyName               = var.account_service_agentless_k8s_ssm_policy_name
        AccountServiceCloudFormationPolicyName                = var.account_service_cloudformation_policy_name
        AccountServiceCloudScannerAccessPolicyName            = var.account_service_cloudscanner_policy_name
        AccountServiceCloudScannerEC2AccessPolicyName         = var.account_service_cloudscanner_ec2_policy_name
        AccountServiceCloudScannerEC2NetworkPolicyName        = var.account_service_cloudscanner_ec2_network_policy_name
        AccountServiceRoleName                                = var.account_service_role_name
        AccountServiceRolePermissionsBoundary                 = var.account_service_role_permissions_boundary
        AccountServiceRolesTemplateURL                        = var.account_service_roles_template_url
        AdditionalOrchestratorAccountIds                      = var.additional_orchestrator_account_ids == null ? null : join(",", var.additional_orchestrator_account_ids)
        AutoDeploymentEnabled                                 = var.auto_deployment_enabled == null ? null : (var.auto_deployment_enabled ? "true" : "false")
        CloudScannerAdministrationRoleName                    = var.cloudscanner_administration_role_name
        CloudScannerAdministrationRolePermissionsBoundary     = var.cloudscanner_administration_role_permissions_boundary
        CloudScannerAdministrationRoleProfileName             = var.cloudscanner_administration_role_profile_name
        CloudScannerDspmRdsExecutionPolicyName                = var.cloudscanner_dspm_rds_execution_policy_name
        CloudScannerDspmRdsPolicyName                         = var.cloudscanner_dspm_rds_policy_name
        CloudScannerExecutionRoleName                         = var.cloudscanner_execution_role_name
        CloudScannerExecutionRolePermissionsBoundary          = var.cloudscanner_execution_role_permissions_boundary
        CloudScannerSaaSCustomerAssumeRoleName                = var.cloudscanner_saas_customer_assume_role_name
        CloudScannerSaaSCustomerAssumeRolePermissionsBoundary = var.cloudscanner_saas_customer_assume_role_permissions_boundary
        CloudScannerSaaSDeploymentMode                        = var.is_saas == null ? null : (var.is_saas ? "Enabled" : "Disabled")
        CloudScannerSaaSTrustedAccountId                      = var.cloudscanner_saas_trusted_account_id
        CredentialsSecretNamePrefix                           = var.credentials_secret_name_prefix
        EnableAgentlessK8sAccessEntries                       = var.upwind_agentless_k8s_access_entries_enabled == null ? null : (var.upwind_agentless_k8s_access_entries_enabled ? "Yes" : "No")
        EnableAgentlessK8sSSM                                 = var.upwind_agentless_k8s_ssm_enabled == null ? null : (var.upwind_agentless_k8s_ssm_enabled ? "Yes" : "No")
        EnableCloudScannerManagement                          = var.upwind_cloudscanner_management_enabled == null ? null : (var.upwind_cloudscanner_management_enabled ? "Yes" : "No")
        EnableDSPM                                            = var.upwind_feature_dspm_enabled == null ? null : (var.upwind_feature_dspm_enabled ? "Yes" : "No")
        EnableDSPMRDS                                         = var.upwind_feature_dspm_rds_enabled == null ? null : (var.upwind_feature_dspm_rds_enabled ? "Yes" : "No")
        EnableDeploymentInspection                            = var.enable_deployment_inspection == null ? null : (var.enable_deployment_inspection ? "Yes" : "No")
        EnableEKSAdminViewPolicy                              = var.upwind_agentless_k8s_eks_admin_view_policy_enabled == null ? null : (var.upwind_agentless_k8s_eks_admin_view_policy_enabled ? "Yes" : "No")
        EnableSecurityHubIntegration                          = var.enable_securityhub_integration == null ? null : (var.enable_securityhub_integration ? "Yes" : "No")
        EnableSelfManagedKMSKey                               = var.upwind_enable_self_managed_kms_key == null ? null : (var.upwind_enable_self_managed_kms_key ? "Yes" : "No")
        ExternalId                                            = var.external_id
        IAMRolePath                                           = var.iam_role_path
        IncludeEC2NetworkPermissions                          = var.upwind_include_ec2_network_management_permissions == null ? null : (var.upwind_include_ec2_network_management_permissions ? "Yes" : "No")
        InstallRolesInManagementAccount                       = var.install_roles_in_management_account == null ? null : (var.install_roles_in_management_account ? "Yes" : "No")
        IsDelegatedAdminAccount                               = var.is_delegated_admin_account == null ? null : (var.is_delegated_admin_account ? "Yes" : "No")
        OrchestratorAccountId                                 = var.orchestrator_account_id
        OrchestratorAccountRolesTemplateURL                   = var.orchestrator_account_roles_template_url
        OrganizationRoleName                                  = var.organization_role_name
        OrganizationRolePermissionsBoundary                   = var.organization_role_permissions_boundary
        OrganizationalUnitIds                                 = local.organizational_unit_ids == null ? null : join(",", local.organizational_unit_ids)
        OutpostOnlyAccountIds                                 = var.outpost_only_account_ids == null ? null : join(",", var.outpost_only_account_ids)
        PermissionModel                                       = var.permission_model
        RetainStacksOnAccountRemoval                          = var.retain_stacks_on_account_removal == null ? null : (var.retain_stacks_on_account_removal ? "true" : "false")
        RoleNameSuffix                                        = var.role_name_suffix
        RollbackOnFailure                                     = var.rollback_on_failure == null ? null : (var.rollback_on_failure ? "Yes" : "No")
        StackSetName                                          = var.stackset_name
        TargetAccountFilterType                               = var.target_account_filter_type
        TargetAccounts                                        = var.target_accounts == null ? null : join(",", var.target_accounts)
        TargetRegion                                          = var.target_region
        TrustedAccount                                        = var.upwind_trusted_account_id
        UpwindClientSecretARN                                 = var.upwind_cloudscanner_auth_secret_arn
      } : name => value if value != null
    },
    # the sensitive variables: their values stay sensitive, whether they are set does not
    {
      for name, value in {
        UpwindClientId     = var.upwind_cloudscanner_auth_client_id
        UpwindClientSecret = var.upwind_cloudscanner_auth_secret_value
      } : name => value if nonsensitive(value != null)
    },
  )
}

resource "aws_cloudformation_stack" "this" {
  name               = local.stack_name
  template_url       = local.template_url
  parameters         = local.parameters
  capabilities       = ["CAPABILITY_NAMED_IAM", "CAPABILITY_AUTO_EXPAND"]
  timeout_in_minutes = var.timeout_in_minutes
  tags               = var.custom_tags

  lifecycle {
    precondition {
      condition = (
        coalesce(var.is_delegated_admin_account, false)
        ? data.aws_caller_identity.current.account_id != var.management_account_id
        : data.aws_caller_identity.current.account_id == var.management_account_id
      )
      error_message = "Apply this module in the management account (management_account_id), or in a delegated administrator account with is_delegated_admin_account = true."
    }
  }
}
