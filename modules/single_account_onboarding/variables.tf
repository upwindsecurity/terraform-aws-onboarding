variable "cloud_organization_id" {
  description = "The ID of the cloud organization that Upwind generates."
  type        = string
}

variable "upwind_lambda_execution_role_name" {
  description = "The name of the onboarding Lambda's execution role."
  type        = string
  default     = "UpwindOnboardingLambdaExecutionRole"
}

variable "deployment_region" {
  description = "Upwind SaaS region the account is onboarded to (ap, au, ca, dev, dev-eu, eu, pdc02, us). Selects the Upwind auth and API endpoints."
  type        = string
  validation {
    condition     = contains(["ap", "au", "ca", "dev", "dev-eu", "eu", "pdc02", "us"], var.deployment_region)
    error_message = "deployment_region must be one of ap, au, ca, dev, dev-eu, eu, pdc02, us."
  }
}

variable "iam_role_path" {
  description = "The IAM path applied to the Lambda execution role. Must begin and end with a forward slash (/). Defaults to \"/\" (the AWS default)."
  type        = string
  default     = "/"
}

variable "permissions_boundary" {
  description = "Optional. A pre-existing IAM permissions boundary policy to attach to the single account onboarding Lambda's execution role, which is created only when the onboarding Lambda is enabled. This constrains the maximum permissions the role can have and does not grant any permissions itself - the boundary policy must already exist in the account. You may provide either the full policy ARN (e.g. `arn:aws:iam::123456789012:policy/MyBoundary`) or just the policy name including any path but WITHOUT a leading slash (e.g. `MyBoundary` or `team/security/MyBoundary`), in which case the ARN is formed as `arn:<partition>:iam::<account-id>:policy/<value>`. Leave empty to create the role without a permissions boundary."
  type        = string
  default     = null
}

variable "role_name_suffix" {
  type = string
}

variable "custom_tags" {
  type    = map(string)
  default = {}
}

variable "upwind_dev_environment" {
  description = "Use the Upwind dev environment's values for the partition instead of production."
  type        = bool
  default     = false
}

variable "upwind_serverless_bucket_prefix" {
  description = "Optional. Replaces the partition's Lambda code buckets (<prefix>-<region>)."
  type        = string
  default     = null
}

variable "credentials_secret_name_prefix" {
  description = "The prefix for the AWS Secrets Manager secret name storing Upwind client credentials. Used to create the secret if the client ID and client secret are provided."
  type        = string
}

variable "upwind_client_credentials_secret_arn" {
  description = "An existing secret with the Upwind client credentials. When null, the module creates one from upwind_client_id and upwind_client_secret."
  type        = string
  default     = null
}

variable "upwind_client_id" {
  type    = string
  default = null
}

variable "upwind_client_secret" {
  type      = string
  default   = null
  sensitive = true
}
