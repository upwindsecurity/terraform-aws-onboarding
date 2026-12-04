output "organization_discovery_role_arn" {
  description = "The ARN of the Organization Discovery role. Enter it in the Upwind console to complete the onboarding."
  value       = try(aws_cloudformation_stack.this.outputs["OrganizationServiceRoleArn"], null)
}

output "organization_discovery_role_name" {
  description = "The name of the Organization Discovery role."
  value       = try(aws_cloudformation_stack.this.outputs["OrganizationServiceRoleName"], null)
}

output "stack_id" {
  description = "The ID of the Upwind onboarding CloudFormation stack."
  value       = aws_cloudformation_stack.this.id
}

output "stack_outputs" {
  description = "All the outputs of the Upwind onboarding CloudFormation stack."
  value       = aws_cloudformation_stack.this.outputs
}

output "upwind_release_version" {
  description = "The release version of this module."
  value       = local.upwind_version
}

output "cloudformation_release_version" {
  description = "The CloudFormation release this module deploys; null for the latest published template."
  value       = local.cfn_release_version
}
