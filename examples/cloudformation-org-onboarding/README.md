# AWS Organization Onboarding with CloudFormation StackSets Example

This example demonstrates how to use the
[`cloudformation_org_onboarding`](../../modules/cloudformation_org_onboarding)
submodule of [terraform-aws-onboarding](https://github.com/upwindsecurity/terraform-aws-onboarding)
to onboard an AWS Organization with Upwind's CloudFormation template instead
of creating the resources with Terraform.

The submodule is applied once, in the AWS Organizations management account (or
a delegated administrator account, with `is_delegated_admin_account = true`).
Terraform creates a single CloudFormation stack from the released Upwind
template, and the stack's StackSets create the roles in the organization's
accounts, including accounts that join the organization later
(auto-deployment):

- **Management account**: the Organization Discovery role, and optionally the
  Account Service and CloudScanner Execution roles
  (`install_roles_in_management_account`).
- **Orchestrator account** (`orchestrator_account_id`): the CloudScanner
  roles and credentials secret, deployed by a StackSet.
- **All other accounts in the targeted organizational units**: the Account
  Service and CloudScanner Execution roles, deployed by a StackSet.

## Example

See [`main.tf`](./main.tf) in this directory. Settings shared with the native
module use the same variable names; see the
[submodule's README](../../modules/cloudformation_org_onboarding/README.md) for
every input.

## Usage

Replace the placeholder values in `main.tf` with the values provided during the
Upwind onboarding process (external ID and CloudScanner credentials) and your
own account and organizational unit IDs, then run in the management account:

```shell
terraform init
terraform plan
terraform apply
```

Enter the ARN reported by the `organization_discovery_role_arn` output into
the Upwind console to complete the onboarding process.
