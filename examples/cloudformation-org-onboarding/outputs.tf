output "organization_discovery_role_arn" {
  description = "The ARN of the IAM role created for account discovery purposes. This ARN should be entered in to the Upwind Console."
  value       = module.upwind_cloudformation_org_onboarding.organization_discovery_role_arn
}

output "organization_discovery_role_name" {
  description = "The Name of the IAM role created for account discovery purposes."
  value       = module.upwind_cloudformation_org_onboarding.organization_discovery_role_name
}

output "stack_id" {
  description = "The ID of the CloudFormation stack."
  value       = module.upwind_cloudformation_org_onboarding.stack_id
}

output "upwind_release_version" {
  description = "The release version tag assigned to the deployment. For version visibility."
  value       = module.upwind_cloudformation_org_onboarding.upwind_release_version
}

output "cloudformation_release_version" {
  description = "The CloudFormation template release the stack deploys."
  value       = module.upwind_cloudformation_org_onboarding.cloudformation_release_version
}
