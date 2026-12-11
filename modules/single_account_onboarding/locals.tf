data "aws_partition" "current" {}
data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

locals {
  # The upwind_version is stamped by scripts/inject-version.sh as part of the release process.
  upwind_version = "VERSION_UNDEFINED"
}
