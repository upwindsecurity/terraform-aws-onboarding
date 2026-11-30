provider "aws" {
  # set this to your desired region
  region = "us-east-1"
}

# Example usage of the CloudFormation StackSets submodule.
# Apply it once, in the AWS Organizations management account (or a delegated administrator account, with
# is_delegated_admin_account = true). Terraform creates one CloudFormation stack from Upwind's released template, and
# the stack's StackSets create the roles in the organization's accounts, including accounts that join later.
module "upwind_cloudformation_org_onboarding" {
  source = "upwindsecurity/onboarding/aws//modules/cloudformation_org_onboarding"
  # Get versions from https://registry.terraform.io/modules/upwindsecurity/onboarding/aws/latest
  version = "~> 5.0"

  # The external ID is provided by Upwind as part of the onboarding process.
  external_id                         = "F083B753-06B5-40B2-BE41-4035D6A7B6C7"
  management_account_id               = "098765432109"
  install_roles_in_management_account = true

  # The role name suffix is a random set of characters that will be appended to each resource id to ensure uniqueness.
  role_name_suffix = "abcd1234"

  # optional. for cloudscanner installation only
  orchestrator_account_id               = "123456789012"
  upwind_cloudscanner_auth_client_id    = "<<cloudscanner-client-id>>"
  upwind_cloudscanner_auth_secret_value = "<<cloudscanner-client-secret>>"

  # optional. the StackSets deploy to the organization root (every account) by default
  organizational_unit_ids = ["ou-abcd-12345678"]
}
