locals {
  # The upwind_version is stamped by scripts/inject-version.sh as part of the release process (the registry version).
  upwind_version = "VERSION_UNDEFINED"

  # The CloudFormation release this module version deploys (null: the latest published template).
  cfn_release_version = "v1.72.4"
}
