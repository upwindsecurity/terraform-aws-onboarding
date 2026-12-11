
#######################################################################################
# The deployment
#######################################################################################
variable "management_account_id" {
  description = "The account ID of the AWS Organization management account. Apply the module in this account, or in a delegated administrator account (see is_delegated_admin_account)."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.management_account_id))
    error_message = "The value for the AWS management account must be a 12-digit AWS account ID."
  }
}

variable "is_delegated_admin_account" {
  description = "Is delegated Admin account - to be configured when using and Delegated Admin account. Not used when the Permission Model is SELF_MANAGED, which always creates the Stack Instances as the account running the stack. This option is passed to the StackSet so that it can create the Stack Instances using the delegate admin user rather than the user creating the Stack. Set to 'Yes' if using a delegate admin account, otherwise leave as the default 'No' when using the management account. From a delegated admin account, InstallRolesInManagementAccount is not used: the StackSets deploy to it like any other member account, so it must be in the OrganizationalUnitIds and selected by TargetAccounts. The template parameter IsDelegatedAdminAccount; when null, its default applies (false)."
  type        = bool
  default     = null
}

variable "stack_name" {
  description = "The name of the CloudFormation stack. Defaults to UpwindOrgOnboarding, followed by -<role_name_suffix> when one is set."
  type        = string
  default     = null
}

variable "timeout_in_minutes" {
  description = "The time the CloudFormation stack may take to create or update before it fails."
  type        = number
  default     = 60
}

variable "custom_tags" {
  description = "Custom tags for the CloudFormation stack, which CloudFormation applies to the resources it creates."
  type        = map(string)
  default     = {}
}

variable "upwind_dev_environment" {
  # For the majority of use cases this should be left as the default.
  description = "Deploy for the Upwind dev environment: the template is taken from the dev environment's bucket for the AWS partition being deployed to, instead of production's."
  type        = bool
  default     = false
}

variable "cloudformation_template_url" {
  description = "Optional. The URL of your own copy of the combined CloudFormation template (v3/upwind-combined-org-onboarding.yaml), instead of the one this module version deploys from Upwind's bucket. Its child templates are set separately (account_service_roles_template_url, orchestrator_account_roles_template_url)."
  type        = string
  default     = null
}

variable "account_service_roles_template_url" {
  description = "Optional. The URL of your own copy of the account roles template (v3/upwind-all-account-roles.yaml), which the StackSet (and, in the management account, a nested stack) deploys. The template parameter AccountServiceRolesTemplateURL; when null, the template published with the combined template is used."
  type        = string
  default     = null
}

variable "orchestrator_account_roles_template_url" {
  description = "Optional. The URL of your own copy of the orchestrator account template (v3/upwind-orchestrator-account-resources.yaml), which the StackSet (and, in the management account, a nested stack) deploys. The template parameter OrchestratorAccountRolesTemplateURL; when null, the template published with the combined template is used."
  type        = string
  default     = null
}

#######################################################################################
# Upwind
#######################################################################################
variable "external_id" {
  description = "The external ID for secure cross-account role assumption. This is included in the trusted identity of each role that can be assumed from the Upwind SaaS. The template parameter ExternalId."
  type        = string
}

variable "upwind_trusted_account_id" {
  # For the majority of use cases this should be left as the default.
  description = "The account id to be configured as the trusted principal: the account Upwind will assume the roles from. The template parameter TrustedAccount; when null, its default applies (Upwind's account for the environment the template is published for)."
  type        = string
  default     = null

  validation {
    condition     = var.upwind_trusted_account_id == null || can(regex("^[0-9]{12}$", var.upwind_trusted_account_id))
    error_message = "The value for the Upwind trusted account id must be a 12-digit AWS account ID."
  }
}

variable "orchestrator_account_id" {
  description = "The account ID of the default Upwind orchestrator account. The orchestrator account is considered a \"special\" account where the CloudScanners will be installed and managed. If specified, additional roles and permissions will be created in this account to allow for the installation and management of the CloudScanners. The template parameter OrchestratorAccountId; when null, its default applies (\"\")."
  type        = string
  default     = null

  validation {
    condition     = var.orchestrator_account_id == null || can(regex("^[0-9]{12}$", var.orchestrator_account_id))
    error_message = "The value for the orchestrator account id must be a 12-digit AWS account ID."
  }
}

variable "additional_orchestrator_account_ids" {
  description = "A list of up to 15 12-digit account IDs to treat as additional Upwind orchestrator accounts, alongside the default orchestrator account. The CloudScanners are installed and managed in each orchestrator account. The orchestrator resources are deployed to these accounts, the CloudScanner Execution role in every account trusts their CloudScanner Administration role, and the list is recorded in the onboarding settings and in a tag on the Organization (discovery) role so that Upwind can find them; the tag's length limit sets the maximum. Leave empty to use only the default orchestrator account. The template parameter AdditionalOrchestratorAccountIds; when null, its default applies (\"\")."
  type        = list(string)
  default     = null

  validation {
    condition     = var.additional_orchestrator_account_ids == null || alltrue([for id in coalesce(var.additional_orchestrator_account_ids, []) : can(regex("^[0-9]{12}$", id))])
    error_message = "Each additional orchestrator account id must be a 12-digit AWS account ID."
  }
  validation {
    condition     = length(coalesce(var.additional_orchestrator_account_ids, [])) <= 15
    error_message = "At most 15 additional orchestrator accounts are supported."
  }
}

variable "outpost_only_account_ids" {
  description = "A list of 12-digit account IDs that must not be scanned using CloudScanner SaaS, because they use an Outpost (customer-hosted) CloudScanner deployment. Only relevant when CloudScanner SaaS is enabled: in these accounts the CloudScanner SaaS Customer Assume role is explicitly denied from assuming the CloudScanner Execution role. The list is also recorded in the onboarding settings. It applies to individual accounts only, not to OUs. Leave empty if no accounts are Outpost-only. The template parameter OutpostOnlyAccountIds; when null, its default applies ([])."
  type        = list(string)
  default     = null
}

variable "install_roles_in_management_account" {
  description = "Controls whether roles, in addition to the Org Discovery role, are created in the management account. If disabled, Upwind is unable to perform audits or scans in the Org Management account. The template parameter InstallRolesInManagementAccount; when null, its default applies (true)."
  type        = bool
  default     = null
}

variable "upwind_cloudscanner_auth_client_id" {
  description = "The CloudScanner client ID for Upwind Security authentication. The template parameter UpwindClientId."
  type        = string
  sensitive   = true
  default     = null
}

variable "upwind_cloudscanner_auth_secret_value" {
  description = "The CloudScanner client secret for Upwind Security authentication. The template parameter UpwindClientSecret."
  type        = string
  sensitive   = true
  default     = null
}

variable "upwind_cloudscanner_auth_secret_arn" {
  description = "An existing secret holding the Upwind client credentials, as an alternative to the client ID and client secret: its ARN, or its name. If provided, no secret is created. A name refers to the secret of that name in the account and region each stack is deployed in, so with additional orchestrator accounts (AdditionalOrchestratorAccountIds) give a name, and create the secret in each orchestrator account: an ARN refers to a secret in one account only. A name must not end in a hyphen followed by six characters, which Secrets Manager reads as an ARN's random suffix. The template parameter UpwindClientSecretARN; when null, its default applies (\"\")."
  type        = string
  default     = null
}

variable "credentials_secret_name_prefix" {
  description = "The prefix for the AWS Secrets Manager secret name storing Upwind client credentials. Used to create the secret if the client ID and client secret are provided. The template parameter CredentialsSecretNamePrefix; when null, its default applies (\"/upwind\")."
  type        = string
  default     = null
}

variable "role_name_suffix" {
  description = "A suffix that will be appended to the role names to ensure they are unique. The template parameter RoleNameSuffix; when null, its default applies (\"\")."
  type        = string
  default     = null
}

variable "iam_role_path" {
  description = "The common IAM Role Path to be used with all IAM role and policies. This maps straight through to the IAM Path property on the IAM roles and policies - i.e. it must begin and end with a forward slash `/` - eg `/security/upwind/`. The template parameter IAMRolePath; when null, its default applies (\"/\")."
  type        = string
  default     = null
}

#######################################################################################
# Features
#######################################################################################
variable "upwind_feature_dspm_enabled" {
  description = "Enable the creation of roles to enable DSPM scanning. This includes permissions to access the contents of S3 buckets. The template parameter EnableDSPM; when null, its default applies (true)."
  type        = bool
  default     = null
}

variable "upwind_feature_dspm_rds_enabled" {
  description = "Enable DSPM scanning of RDS databases. This includes the permissions required to snapshot and restore RDS databases so their contents can be scanned. The template parameter EnableDSPMRDS; when null, its default applies (false)."
  type        = bool
  default     = null
}

variable "upwind_cloudscanner_management_enabled" {
  description = "Enable the permissions necessary to support automated CloudScanner deployment and management. If disabled the CloudScanner stacks will need to be installed manually. The template parameter EnableCloudScannerManagement; when null, its default applies (true)."
  type        = bool
  default     = null
}

variable "upwind_include_ec2_network_management_permissions" {
  description = "Include the permissions necessary to create and manage EC2 network resources. If providing custom networking configuration from the start, this can be omitted. Note: CloudScanners will not be installed until the necessary network configuration has been provided. The template parameter IncludeEC2NetworkPermissions; when null, its default applies (true)."
  type        = bool
  default     = null
}

variable "upwind_agentless_k8s_access_entries_enabled" {
  description = "Enable the creation of the policy for agentless Kubernetes resource fetching using EKS access entries as the authentication method. The template parameter EnableAgentlessK8sAccessEntries; when null, its default applies (false)."
  type        = bool
  default     = null
}

variable "upwind_agentless_k8s_ssm_enabled" {
  description = "Enable the creation of the policy for agentless Kubernetes resource fetching from private EKS clusters via SSM tunnels. The template parameter EnableAgentlessK8sSSM; when null, its default applies (false)."
  type        = bool
  default     = null
}

variable "upwind_agentless_k8s_eks_admin_view_policy_enabled" {
  description = "Allow the role to associate AmazonEKSAdminViewPolicy (in addition to AmazonEKSViewPolicy) on Upwind-created EKS access entries. Only takes effect when agentless Kubernetes resource fetching using access entries is turned on. The template parameter EnableEKSAdminViewPolicy; when null, its default applies (true)."
  type        = bool
  default     = null
}

variable "upwind_enable_self_managed_kms_key" {
  description = "Specify whether to use your own KMS customer managed key (CMK) or an Upwind managed KMS key. The template parameter EnableSelfManagedKMSKey; when null, its default applies (false)."
  type        = bool
  default     = null
}

variable "enable_securityhub_integration" {
  description = "Allow the Account Service role to publish Upwind findings into this account's AWS Security Hub (securityhub:BatchImportFindings). The template parameter EnableSecurityHubIntegration; when null, its default applies (false)."
  type        = bool
  default     = null
}

variable "enable_deployment_inspection" {
  description = "Grant the Org Discovery role read-only permissions to inspect this onboarding deployment - the onboarding stack (and its resources/events) and the role-deployment StackSet (and its instances). Upwind uses this to surface installation status and failures. When disabled, these permissions are omitted and the onboarding stack id tag is not added to the role. The template parameter EnableDeploymentInspection; when null, its default applies (true)."
  type        = bool
  default     = null
}

#######################################################################################
# SaaS deployment mode
#######################################################################################
variable "is_saas" {
  description = "Enable CloudScanner SaaS mode, where Upwind runs the CloudScanners. The default orchestrator account then gets the CloudScanner SaaS Customer Assume role, which the Upwind SaaS assumes, instead of the CloudScanner Administration role and credentials secret; additional orchestrator accounts still get the Administration role and secret. The template parameter CloudScannerSaaSDeploymentMode; when null, its default applies (false)."
  type        = bool
  default     = null
}

variable "cloudscanner_saas_trusted_account_id" {
  description = "The Upwind SaaS account ID that will be configured as the trust principal for the Customer Assume role. Required when deploying with CloudScanner SaaS. The template parameter CloudScannerSaaSTrustedAccountId; when null, its default applies (\"\")."
  type        = string
  default     = null

  validation {
    condition     = var.cloudscanner_saas_trusted_account_id == null || can(regex("^[0-9]{12}$", var.cloudscanner_saas_trusted_account_id))
    error_message = "cloudscanner_saas_trusted_account_id must be a 12-digit AWS account ID."
  }
}

variable "cloudscanner_saas_customer_assume_role_name" {
  description = "The name of the CloudScanner Customer Assume IAM role to be created, used by the Upwind SaaS to assume roles in the Customer orchestrator account. The template parameter CloudScannerSaaSCustomerAssumeRoleName; when null, its default applies (\"UpwindCloudScannerCustomerAssumeRole\")."
  type        = string
  default     = null
}

#######################################################################################
# Role and policy names
#######################################################################################
variable "organization_role_name" {
  description = "The name to be given to the Org Discovery IAM role. The Org Discovery role is created in the management account and grants permissions to discover the Organization account structure. The template parameter OrganizationRoleName; when null, its default applies (\"UpwindOrganizationServiceRole\")."
  type        = string
  default     = null
}

variable "account_service_role_name" {
  description = "The name to be given to the Account Service IAM role. The Account Service role is created in each account to be connected and is generally used for account auditing purposes. The template parameter AccountServiceRoleName; when null, its default applies (\"UpwindAccountServiceRole\")."
  type        = string
  default     = null
}

variable "account_service_cloudformation_policy_name" {
  description = "The base name to be used when creating the CloudFormation Policy for the Account Service role. The template parameter AccountServiceCloudFormationPolicyName; when null, its default applies (\"UpwindAccountServiceCloudFormationPolicy\")."
  type        = string
  default     = null
}

variable "account_service_cloudscanner_ec2_policy_name" {
  description = "The base name to be used when creating the CloudScanner EC2 Access Policy for the Account Service role. The template parameter AccountServiceCloudScannerEC2AccessPolicyName; when null, its default applies (\"UpwindAccountServiceCloudScannerEC2Policy\")."
  type        = string
  default     = null
}

variable "account_service_cloudscanner_policy_name" {
  description = "The base name to be used when creating the CloudScanner Access Policy for the Account Service role. The template parameter AccountServiceCloudScannerAccessPolicyName; when null, its default applies (\"UpwindAccountServiceCloudScannerPolicy\")."
  type        = string
  default     = null
}

variable "account_service_cloudscanner_ec2_network_policy_name" {
  description = "The base name to be used when creating the CloudScanner EC2 Network Policy for the Account Service role. This policy contains permissions to create and manage EC2 network resources which can be omitted if you intend to provide the network stack configuration. The template parameter AccountServiceCloudScannerEC2NetworkPolicyName; when null, its default applies (\"UpwindAccountServiceCloudScannerEC2NetworkPolicy\")."
  type        = string
  default     = null
}

variable "account_service_agentless_k8s_access_entries_policy_name" {
  description = "The base name to be used when creating the Agentless Kubernetes Access Entries Policy for the Account Service role. The template parameter AccountServiceAgentlessK8sAccessEntriesPolicyName; when null, its default applies (\"UpwindAccountServiceAgentlessK8sAEPolicy\")."
  type        = string
  default     = null
}

variable "account_service_agentless_k8s_ssm_policy_name" {
  description = "The base name to be used when creating the Agentless Kubernetes SSM Policy for the Account Service role. The template parameter AccountServiceAgentlessK8sSSMPolicyName; when null, its default applies (\"UpwindAccountServiceAgentlessK8sSSMPolicy\")."
  type        = string
  default     = null
}

variable "cloudscanner_administration_role_name" {
  description = "The name to be given to the CloudScanner Administration IAM role. This role will only be created in the Orchestrator account if configured, and grants the operational permissions for the CloudScanners to run. The template parameter CloudScannerAdministrationRoleName; when null, its default applies (\"UpwindCloudScannerAdministrationRole\")."
  type        = string
  default     = null
}

variable "cloudscanner_administration_role_profile_name" {
  description = "The name of the EC2 Instance profile that will be associated with the CloudScanner Admin role. The template parameter CloudScannerAdministrationRoleProfileName; when null, its default applies (\"UpwindCloudScannerAdministrationRoleProfile\")."
  type        = string
  default     = null
}

variable "cloudscanner_execution_role_name" {
  description = "The name to be given to the CloudScanner Execution IAM role. This role will be created in each account onboarded, and grants permissions to allow the CloudScanners to perform cross-account scanning. The template parameter CloudScannerExecutionRoleName; when null, its default applies (\"UpwindCloudScannerExecutionRole\")."
  type        = string
  default     = null
}

variable "cloudscanner_dspm_rds_execution_policy_name" {
  description = "The base name to be used when creating the CloudScanner DSPM RDS Policy attached to the CloudScanner Execution role. Must differ from the DSPM RDS Policy name. The template parameter CloudScannerDspmRdsExecutionPolicyName; when null, its default applies (\"UpwindCloudScannerDspmRdsExecutionPolicy\")."
  type        = string
  default     = null
}

variable "cloudscanner_dspm_rds_policy_name" {
  description = "The base name to be used when creating the CloudScanner DSPM RDS Policy attached to the CloudScanner Administration role. Must differ from the DSPM RDS Execution Policy name. The template parameter CloudScannerDspmRdsPolicyName; when null, its default applies (\"UpwindCloudScannerDspmRdsPolicy\")."
  type        = string
  default     = null
}

#######################################################################################
# Permissions boundaries: a full policy ARN, or a policy name/path without a leading slash.
#######################################################################################
variable "organization_role_permissions_boundary" {
  description = "Optional. A pre-existing IAM permissions boundary policy to attach to the Organization (discovery) role, which is created in the management account. This constrains the maximum permissions the role can have and does not grant any permissions itself - the boundary policy must already exist in that account and must allow the AWS Organizations and CloudFormation permissions the role needs. You may provide either the full policy ARN (e.g. `arn:aws:iam::123456789012:policy/MyBoundary`) or just the policy name including any path but WITHOUT a leading slash (e.g. `MyBoundary` or `team/security/MyBoundary`), in which case the ARN is formed as `arn:<partition>:iam::<this-account-id>:policy/<value>`. Leave unset to create the role without a permissions boundary. The template parameter OrganizationRolePermissionsBoundary; when null, its default applies (\"\")."
  type        = string
  default     = null
}

variable "account_service_role_permissions_boundary" {
  description = "Optional. A pre-existing IAM permissions boundary policy to attach to the Account Service (read-only) role, in every account where the role is created (the management account and each onboarded account). This constrains the maximum permissions the role can have and does not grant any permissions itself - the boundary policy must already exist in each of those accounts. You may provide either the full policy ARN (e.g. `arn:aws:iam::123456789012:policy/MyBoundary`) or just the policy name including any path but WITHOUT a leading slash (e.g. `MyBoundary` or `team/security/MyBoundary`), in which case the ARN is formed per-account as `arn:<partition>:iam::<that-account-id>:policy/<value>`. Because a bare ARN is account-specific, prefer the name/path form for org-wide deployments so each account resolves its own local policy. Leave unset to create the role without a permissions boundary. The template parameter AccountServiceRolePermissionsBoundary; when null, its default applies (\"\")."
  type        = string
  default     = null
}

variable "cloudscanner_administration_role_permissions_boundary" {
  description = "Optional. A pre-existing IAM permissions boundary policy to attach to the CloudScanner Administration role, which is created only in the orchestrator account. This constrains the maximum permissions the role can have and does not grant any permissions itself - the boundary policy must already exist in that account. You may provide either the full policy ARN (e.g. `arn:aws:iam::123456789012:policy/MyBoundary`) or just the policy name including any path but WITHOUT a leading slash (e.g. `MyBoundary` or `team/security/MyBoundary`), in which case the ARN is formed as `arn:<partition>:iam::<account-id>:policy/<value>`. Leave unset to create the role without a permissions boundary. The template parameter CloudScannerAdministrationRolePermissionsBoundary; when null, its default applies (\"\")."
  type        = string
  default     = null
}

variable "cloudscanner_execution_role_permissions_boundary" {
  description = "Optional. A pre-existing IAM permissions boundary policy to attach to the CloudScanner Execution role, in every account where the role is created (the management account and each onboarded account). This constrains the maximum permissions the role can have and does not grant any permissions itself - the boundary policy must already exist in each of those accounts. You may provide either the full policy ARN (e.g. `arn:aws:iam::123456789012:policy/MyBoundary`) or just the policy name including any path but WITHOUT a leading slash (e.g. `MyBoundary` or `team/security/MyBoundary`), in which case the ARN is formed per-account as `arn:<partition>:iam::<that-account-id>:policy/<value>`. Because a bare ARN is account-specific, prefer the name/path form for org-wide deployments so each account resolves its own local policy. Leave unset to create the role without a permissions boundary. The template parameter CloudScannerExecutionRolePermissionsBoundary; when null, its default applies (\"\")."
  type        = string
  default     = null
}

variable "cloudscanner_saas_customer_assume_role_permissions_boundary" {
  description = "Optional. A pre-existing IAM permissions boundary policy to attach to the CloudScanner SaaS Customer Assume role, which is created only in the orchestrator account for SaaS deployments. This constrains the maximum permissions the role can have and does not grant any permissions itself - the boundary policy must already exist in that account. You may provide either the full policy ARN (e.g. `arn:aws:iam::123456789012:policy/MyBoundary`) or just the policy name including any path but WITHOUT a leading slash (e.g. `MyBoundary` or `team/security/MyBoundary`), in which case the ARN is formed as `arn:<partition>:iam::<account-id>:policy/<value>`. Leave unset to create the role without a permissions boundary. The template parameter CloudScannerSaaSCustomerAssumeRolePermissionsBoundary; when null, its default applies (\"\")."
  type        = string
  default     = null
}

#######################################################################################
# The StackSets
#######################################################################################
variable "organizational_unit_ids" {
  description = "The organizational unit IDs the StackSets deploy to, with a SERVICE_MANAGED permission model. Defaults to the organization root (every account). The template parameter OrganizationalUnitIds."
  type        = list(string)
  default     = null
}

variable "target_accounts" {
  description = "A list of specific account IDs into which the roles will be created. When the Permission Model is SERVICE_MANAGED, this list is treated as a filter which will be applied the the accounts in the provided OUs as described in the following filter. When it is SELF_MANAGED, this is the list of accounts the StackSet is deployed to, and it is required. The accounts must exist in the AWS Org being onboarded, otherwise the request to create the StackSet will fail. The maximum size of a Cloudformation parameter means this option is limited to approx 300 accounts. IMPORTANT: Under SERVICE_MANAGED, don't include the management account, which a SERVICE_MANAGED StackSet can't deploy to. The orchestrator accounts must be among the accounts this list selects, as the orchestrator resources need the roles the StackSet deploys. The template parameter TargetAccounts; when null, its default applies ([])."
  type        = list(string)
  default     = null
}

variable "target_account_filter_type" {
  description = "The type of target account filter for deploying the target accounts. Only used when the Permission Model is SERVICE_MANAGED. The Cloudformation StackSet will derive a base set of accounts (\"base list\"), to which it applies the `TargetAccounts` as a filter using one of two methods. When using the INTERSECTION filter if the account is in both the \"base list\" and the Target Account list, the StackSet will create a stack instance in that account. The DIFFERENCE filter starts with the \"base list\" and removes the `TargetAccounts` - providing a simple method to exclude specific accounts if necessary. The template parameter TargetAccountFilterType; when null, its default applies (\"INTERSECTION\")."
  type        = string
  default     = null
}

variable "permission_model" {
  description = "The permission model to use for the stack set. Use SERVICE_MANAGED (the default) when deploying from the AWS Organizations management account or a delegated administrator. Use SELF_MANAGED only when that access is not available - this requires the StackSet administration and execution roles to already exist (see the AWS StackSet prerequisites for self-managed permissions). Under SELF_MANAGED, InstallRolesInManagementAccount is not used: to deploy the roles to this account, include it in TargetAccounts and create the StackSet execution role in it too. The template parameter PermissionModel; when null, its default applies (\"SERVICE_MANAGED\")."
  type        = string
  default     = null

  validation {
    condition     = var.permission_model == null || contains(["SERVICE_MANAGED", "SELF_MANAGED"], coalesce(var.permission_model, "SERVICE_MANAGED"))
    error_message = "permission_model must be SERVICE_MANAGED or SELF_MANAGED."
  }
}

variable "stackset_name" {
  description = "The name to be given to the StackSet during deployment. The CloudFormation stack creates a nested StackSet as part of its deployment - the StackSet will be given the name provided here. Changing this once installed may remove the existing StackSet and roles etc. The template parameter StackSetName; when null, its default applies (\"UpwindAccountServiceRoles\")."
  type        = string
  default     = null
}

variable "target_region" {
  description = "The AWS region where the stack instances will be deployed (If left blank defaults to current region). The template parameter TargetRegion; when null, its default applies (\"\")."
  type        = string
  default     = null
}

variable "auto_deployment_enabled" {
  description = "Specifies whether auto-deployment is enabled. When enabled, the StackSet will be automatically applied to new accounts created in the configured OUs. Only used when the Permission Model is SERVICE_MANAGED. The template parameter AutoDeploymentEnabled; when null, its default applies (true)."
  type        = bool
  default     = null
}

variable "retain_stacks_on_account_removal" {
  description = "Retain stacks when they are removed from the target account. Only used when the Permission Model is SERVICE_MANAGED. The template parameter RetainStacksOnAccountRemoval; when null, its default applies (false)."
  type        = bool
  default     = null
}

variable "rollback_on_failure" {
  description = "Rollback created resources upon StackSet failure. This only applies to the Stacks created by the StackSet. Not rolling back allows for a partial onboarding for successful accounts and leaves the failed resources in place making it easier to resolve any issues. The template parameter RollbackOnFailure; when null, its default applies (false)."
  type        = bool
  default     = null
}

variable "aws_administration_role_arn" {
  description = "The ARN of the IAM administration role used by the StackSet when Permission Model is SELF_MANAGED. Leave empty to use the CloudFormation default, AWSCloudFormationStackSetAdministrationRole, in the account running this stack. The template parameter AWSAdministrationRoleARN; when null, its default applies (\"\")."
  type        = string
  default     = null
}

variable "aws_execution_role_name" {
  description = "The name of the IAM execution role, required if Permission Model is SELF_MANAGED. This is the name of the custom role created in the target accounts. The template parameter AWSExecutionRoleName; when null, its default applies (\"AWSCloudFormationStackSetExecutionRole\")."
  type        = string
  default     = null
}
