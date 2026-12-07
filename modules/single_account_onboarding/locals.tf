data "aws_partition" "current" {}
data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

locals {
  # The upwind_version is stamped by scripts/inject-version.sh as part of the release process.
  upwind_version = "TF-4.12.0"

  # Upwind's endpoints per SaaS deployment region; deployment_region selects one (us, eu, ap, au, dev).
  upwind_region_endpoints = {
    "US" = {
      upwind_auth_url      = "https://oauth.upwind.io/oauth/token"
      upwind_api_url       = "https://integration.upwind.io/api/v1"
      upwind_auth_audience = "https://agent.upwind.io"
    }
    "EU" = {
      upwind_auth_url      = "https://oauth.eu.upwind.io/oauth/token"
      upwind_api_url       = "https://integration.eu.upwind.io/api/v1"
      upwind_auth_audience = "https://agent.eu.upwind.io"
    }
    "AP" = {
      upwind_auth_url      = "https://oauth.ap.upwind.io/oauth/token"
      upwind_api_url       = "https://integration.ap.upwind.io/api/v1"
      upwind_auth_audience = "https://agent.ap.upwind.io"
    }
    "AU" = {
      upwind_auth_url      = "https://oauth.au.upwind.io/oauth/token"
      upwind_api_url       = "https://integration.au.upwind.io/api/v1"
      upwind_auth_audience = "https://agent.au.upwind.io"
    }
    "DEV" = {
      upwind_auth_url      = "https://oauth.upwind.dev/oauth/token"
      upwind_api_url       = "https://integration.upwind.dev/api/v1"
      upwind_auth_audience = "https://agent.upwind.dev"
    }
  }
  upwind_region_endpoint = local.upwind_region_endpoints[upper(var.deployment_region)]
}
