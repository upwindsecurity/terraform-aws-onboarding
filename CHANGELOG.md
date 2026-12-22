# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).


## [5.0.2](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v5.0.1...v5.0.2) (2026-12-22)

### Bug Fixes

* **UP-19661:** grant agent-registry:GetRegistryRecord in onboarding ([558f882](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/558f88229018387fd8c22c278b131bcf0252bd4c))

## [5.0.1](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v5.0.0...v5.0.1) (2026-12-17)

### Bug Fixes

* **UP-19559:** make management_account_id optional for virtual organziations ([#81](https://github.com/upwindsecurity/terraform-aws-onboarding/issues/81)) ([29a28a1](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/29a28a1dc3cdf9bba71e9bbf3ec0f5a44bb7350f))

## [5.0.0](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v4.12.0...v5.0.0) (2026-12-07)

### ⚠ BREAKING CHANGES

* **UP-16733:** the AWS provider requirement is now >= 6.0.0 (was >= 5.32.0),
and the upwind_cfn_bucket variable is removed; use upwind_dev_environment
for the Upwind dev environment.

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>

### Features

* **UP-16733:** generate the module from the Upwind CloudFormation templates ([cab5baf](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/cab5baf0a4edcddccd869869ade309d45bc5904a))
* **UP-17344:** remove self deleting permission from single account onboarding lambda ([#76](https://github.com/upwindsecurity/terraform-aws-onboarding/issues/76)) ([28fc76e](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/28fc76e77c6f1d8b0e903e11fc044a0827c07965))

## [4.12.0](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v4.11.0...v4.12.0) (2026-11-23)

### Features

* **UP-14366:** remove securityhub:BatchImportFindings from account service roles by default ([05f129b](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/05f129b3bac79bd063b9bd73c8f5779c3096619d))

## [4.11.0](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v4.10.0...v4.11.0) (2026-11-12)

### Features

* add support for virtual organization onboarding with updated module and example configurations ([85e9f98](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/85e9f986871b569787cfef01ec1dc7d34f8068e9))
* **UP-13616:** add single account onboarding module ([da91d85](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/da91d857986be5e4fbcb2b077b893f9b5f09a69b))

### Bug Fixes

* correct s3_bucket region reference in single account onboarding module ([3e8f96b](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/3e8f96b19c537c2ef1b64380629065fb492ac1da))
* downgrade AWS provider version and update Lambda runtime to Python 3.13 ([420f448](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/420f448f17fb014463ed556abdafe5e1cdf74801))
* remove precondition checks for onboarding Lambda secret ARN in single account onboarding ([b7fb20c](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/b7fb20c7203f2df09ec46fe5dbfff360c3d29800))
* update AWS region reference in function ARN and S3 bucket name ([e207eb3](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/e207eb3261555a964eb406585e69fe92acbb3893))
* update cloud_organization_id to be non-nullable and adjust AWS provider version ([b6f59c0](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/b6f59c0842b5aec0a1dfd242ced8ff7ac83fcb2a))
* update CloudScanner secret creation logic and enhance variable validation for single account onboarding ([7145cc4](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/7145cc419912046b7fbf099de0efaca2881aea90))
* update deployment region options to include 'au' instead of 'me' ([d1497bb](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/d1497bb3f46f2f083b5378efe5075041fb9e88a2))

## [4.10.0](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v4.9.1...v4.10.0) (2026-11-11)

### Features

* **UP-11252:** let the CloudScanner admin role read tagged artifact registry secrets ([fc5cce6](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/fc5cce618536b243b3a57595876844b2fe226693))

## [4.9.1](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v4.9.0...v4.9.1) (2026-11-05)

### Bug Fixes

* **UP-11226:** apply required tags for SaaS Virtual Org onboarding ([77fe8fd](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/77fe8fde8bd69e0a59ba8202ac86a574a517a8b4))
* **UP-11226:** apply required tags for SaaS Virtual Org onboarding ([f0f3502](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/f0f35025756e838c91271f275f6d949173afa3d9))

## [4.9.0](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v4.8.0...v4.9.0) (2026-11-03)

### Features

* **UP-2489:** add configurable IAM path to onboarding roles and policies ([#68](https://github.com/upwindsecurity/terraform-aws-onboarding/issues/68)) ([269614b](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/269614b2bfb08a5dca668b7c9498cb7f545bbef3))

## [4.8.0](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v4.7.0...v4.8.0) (2026-10-28)

### Features

* **UP-9715:** add is_virtual_organization variable to account service role module ([3f72bf4](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/3f72bf48eef81d23a3c16059b2079f607e983054))
* **UP-9715:** add orchestrator_account_id to account service role module ([619abda](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/619abda71448259ac5b96b4c6e6cc3c9e940fe07))
* **UP-9715:** add support for virtual organizations ([327819a](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/327819aecc0b00c598b0fcab0f1ecede2c71502d))

## [4.7.0](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v4.6.0...v4.7.0) (2026-10-26)

### Features

* **UP-10975:** enable kms key rotation ([c1eca32](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/c1eca32277dd61db01ba551e94c3311313ac8f42))

## [4.6.0](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v4.5.0...v4.6.0) (2026-09-15)

### Features

* **UP-7323:** adding variables to allow dev testing ([#65](https://github.com/upwindsecurity/terraform-aws-onboarding/issues/65)) ([2e0b78d](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/2e0b78d055699f9d3e0056762caf593c8f6d598f))

## [4.5.0](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v4.4.0...v4.5.0) (2026-09-11)

### Features

* **UP-6452:** Adding creation of Instance Profile ([d541bd6](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/d541bd694afcfc24f70986547f902f7a0f3a7914))

### Bug Fixes

* **UP-6777:** fix partition issues ([06dff42](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/06dff42f3bceb1b91adf35f0fa35f482e5b86703))

## [4.4.0](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v4.3.0...v4.4.0) (2026-09-10)

### Features

* **UP-4128:** limit snap orchestrator ([#62](https://github.com/upwindsecurity/terraform-aws-onboarding/issues/62)) ([4bbb063](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/4bbb063659bafed886ccd876ac17af379bdb4efc))

## [4.3.0](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v4.2.2...v4.3.0) (2026-09-08)

### Features

* **UP-4131:** add parameters to allow connecting a boundry permission to an IAM role ([#53](https://github.com/upwindsecurity/terraform-aws-onboarding/issues/53)) ([de1343e](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/de1343e64907c4508a882da3baec62c381dff552))

## [4.2.2](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v4.2.1...v4.2.2) (2026-09-07)

### Bug Fixes

* **UP-6777:** fix AWS partition issues ([9d003c2](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/9d003c26ca9ce3eac4bbaaeeebef9d5417e865df))

## [4.2.1](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v4.2.0...v4.2.1) (2026-09-01)

### Bug Fixes

* **UP-6302:** fix typo in cloudscanner execution role module ([27ec097](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/27ec097d34fa4c10d664f4e7d96fc5fdb6e25824))

## [4.2.0](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v4.1.2...v4.2.0) (2026-08-27)

### Features

* **UP-6200:** add support for self-managed KMS key configuration ([5167e71](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/5167e718d2a82aa573d3642d17cc51c6703973d9))

### Bug Fixes

* correct condition for self-managed KMS key access in IAM policy ([79ededa](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/79ededa86cff64439d66366eed12f397ad160249))

## [4.1.1](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v4.1.0...v4.1.1) (2026-08-11)

### Bug Fixes

* **AG-0:** add aws_region.name as fallback for users using provider version 5.x ([9fcf652](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/9fcf652a67e28566d2cab9e5e6839e7d4b551259))

## [4.1.0](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v4.0.2...v4.1.0) (2026-08-06)

### Features

* **UP-4641:** let the account service role find and delete the DSPM RDS scan databases ([#51](https://github.com/upwindsecurity/terraform-aws-onboarding/issues/51)) ([8c1bb8b](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/8c1bb8bebe8ea4492d21552cc183b06fa0915d1f))

## [4.0.2](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v4.0.1...v4.0.2) (2026-08-05)

### Documentation

* **UP-2430:** note the DSPM RDS policy is gated by the feature flag ([24e4034](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/24e4034b2b66e8a41af0161353ca916353a6740f))

## [4.0.1](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v4.0.0...v4.0.1) (2026-07-29)

### Bug Fixes

* **AG-0:** add subnet and security-group resources for vpc endpoint creation ([d87f31a](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/d87f31a2c14e8d138b74166531606866d7730e42))

## [4.0.0](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v3.0.1...v4.0.0) (2026-07-24)

### ⚠ BREAKING CHANGES

* **UP-3933:** the module source is now the registry root
(upwindsecurity/onboarding/aws) instead of the
//modules/aws-org-onboarding submodule path. The standalone release
artifact is renamed from terraform-aws-onboarding-aws-org-onboarding-<ver>.tar.gz
to terraform-aws-onboarding-<ver>.tar.gz. 2.x/3.x versions keep their old
paths.

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>

### Features

* **UP-3933:** promote aws-org-onboarding to the repository root module ([4f640b6](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/4f640b605d6d02b14fae5ab5a6c2f35a32044efa))

## [3.0.1](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v3.0.0...v3.0.1) (2026-07-24)

### Documentation

* **UP-3933:** add terraform usage snippet to example README ([b80f1f1](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/b80f1f1f01f318bca6bc78a031111482a4be2194))

## [3.0.0](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v2.1.15...v3.0.0) (2026-07-24)

### ⚠ BREAKING CHANGES

* **UP-3933:** the submodule source path changed from
upwindsecurity/onboarding/aws//modules/main/aws-org-onboarding to
upwindsecurity/onboarding/aws//modules/aws-org-onboarding. Consumers must
update their module source when upgrading to 3.x; 2.x versions keep the
old path.

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>

### Features

* **UP-3933:** flatten module layout to modules/aws-org-onboarding ([88bbbb0](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/88bbbb0351df55e5555ea4b39b8a9eb8cb32ca31))

### Bug Fixes

* **UP-3933:** fixing broken tar build in ci ([9c31d55](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/9c31d557c603626ad8bacb7f50a78a1c977c7ed1))
* **UP-3933:** fixing examples, ci and removing dead vars ([3f49bb3](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/3f49bb3ab31ab3adf68eeaee9248f872e170d661))

## [2.1.17](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v2.1.16...v2.1.17) (2026-07-24)

### Bug Fixes

* **UP-3933:** fixing broken tar build in ci ([9c31d55](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/9c31d557c603626ad8bacb7f50a78a1c977c7ed1))

## [2.1.16](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v2.1.15...v2.1.16) (2026-07-24)

### Bug Fixes

* **UP-3933:** fixing examples, ci and removing dead vars ([3f49bb3](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/3f49bb3ab31ab3adf68eeaee9248f872e170d661))

## [2.1.13](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v2.1.12...v2.1.13) (2026-07-15)

### Bug Fixes

* **UP-3091:** adding additional version injection to replace version undefined ([#39](https://github.com/upwindsecurity/terraform-aws-onboarding/issues/39)) ([d990e58](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/d990e58ce59238c8b68b35e9379dc575d157c1d8))

## [2.1.12](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v2.1.11...v2.1.12) (2026-06-25)

### Bug Fixes

* **AG-2798:** Remove Discovery role registration ([8c873c7](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/8c873c7642a2e6e5d2cae00e486d45e3e682bd54))
* **AG-2798:** Remove Org role registration configurations and related resources ([6dadb23](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/6dadb23acd644f49fc0da3ab980c66a01c9f4cbc))
* **AG-2798:** Remove Org role registration module and related resources ([60c8dd9](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/60c8dd9960eaafb6d4ad016dbee0b2c3857756c0))
* Remove organization role registration configurations and related resources ([801bdc1](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/801bdc160073841e8c473db469a01997c7abac0d))
* Remove unnecessary blank line in variables.tf ([61dd199](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/61dd19929c2cc69bbf849907d1dc0979fc15f0e8))

### Code Refactoring

* Clean up org registration related code and documentation ([de867c3](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/de867c32ca0063a0a53aaad267ada80347c52432))

## [2.1.11](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v2.1.10...v2.1.11) (2026-06-22)

### Bug Fixes

* **UP-2416:** ap region ([#37](https://github.com/upwindsecurity/terraform-aws-onboarding/issues/37)) ([afe631d](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/afe631d71b7773222819dd3a92c767e3ccc1ea20))

## [2.1.10](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v2.1.9...v2.1.10) (2026-06-19)

### Bug Fixes

* **AG-5732:** module consolidation ([#36](https://github.com/upwindsecurity/terraform-aws-onboarding/issues/36)) ([7a24799](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/7a247999962844efed96012046c3f5d5dff913c5))

## [2.1.9](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v2.1.8...v2.1.9) (2026-06-18)

### Bug Fixes

* **UP-463:** fixing asg permission tag issues ([#35](https://github.com/upwindsecurity/terraform-aws-onboarding/issues/35)) ([8f826a7](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/8f826a77b7db9158091f251761157960e5bbf81a))

## [2.1.8](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v2.1.7...v2.1.8) (2026-06-16)

### Bug Fixes

* **AG-5732:** module consolidation ([#34](https://github.com/upwindsecurity/terraform-aws-onboarding/issues/34)) ([70ebcc8](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/70ebcc852633ea62e5da4c6f642072499c197238))

## [2.1.7](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v2.1.6...v2.1.7) (2026-06-09)

### Bug Fixes

* **AG-0:** removing unnecessary pr step ([#32](https://github.com/upwindsecurity/terraform-aws-onboarding/issues/32)) ([b3ec09e](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/b3ec09ec278eb44ad2e00e32bd6eb338dada94a8))

## [2.1.6](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v2.1.5...v2.1.6) (2026-06-09)

### Bug Fixes

* **AG-0:** adding versioning ([#31](https://github.com/upwindsecurity/terraform-aws-onboarding/issues/31)) ([fec41c7](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/fec41c7d4cafe26d9100642923b11b5fdc05ec40))

## [2.1.5](https://github.com/upwindsecurity/terraform-aws-onboarding/compare/v2.1.4...v2.1.5) (2026-06-09)

### Bug Fixes

* **AG-0:** rollback to v2.1.0 ([#29](https://github.com/upwindsecurity/terraform-aws-onboarding/issues/29)) ([4837c3e](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/4837c3e5a77b9e6cca0cdb64e2b31d1dcc62f523)), closes [#26](https://github.com/upwindsecurity/terraform-aws-onboarding/issues/26) [#24](https://github.com/upwindsecurity/terraform-aws-onboarding/issues/24) [#22](https://github.com/upwindsecurity/terraform-aws-onboarding/issues/22) [#20](https://github.com/upwindsecurity/terraform-aws-onboarding/issues/20)

## 1.0.0 (2026-04-13)

### Bug Fixes

* **AG-5732:** Remove superfluous steps ([a8a7f1c](https://github.com/upwindsecurity/terraform-aws-onboarding/commit/a8a7f1c368e314d62a11d6aa98b1b5a42dc6a168))

## [1.4.6](https://github.com/upwindsecurity/terraform-module-template/compare/v1.4.5...v1.4.6) (2025-06-16)

### Bug Fixes

* enable draft releases with draftRelease option ([#24](https://github.com/upwindsecurity/terraform-module-template/issues/24)) ([c28f0ea](https://github.com/upwindsecurity/terraform-module-template/commit/c28f0eac96986aa12ad9b554a82b05ba36455580))

## [1.4.5](https://github.com/upwindsecurity/terraform-module-template/compare/v1.4.4...v1.4.5) (2025-06-16)

### Bug Fixes

* add missing conventional-changelog-conventionalcommits dependency ([#22](https://github.com/upwindsecurity/terraform-module-template/issues/22)) ([acb87e1](https://github.com/upwindsecurity/terraform-module-template/commit/acb87e1cf91465a4335d3cbc4e5aacf823e5efa4))
* configure release workflow to create draft releases ([#21](https://github.com/upwindsecurity/terraform-module-template/issues/21)) ([147c6ed](https://github.com/upwindsecurity/terraform-module-template/commit/147c6ed6d7103ad376474df7eff76b3043a31be5))

## [1.4.4](https://github.com/upwindsecurity/terraform-module-template/compare/v1.4.3...v1.4.4) (2025-06-16)

## [1.4.3](https://github.com/upwindsecurity/terraform-module-template/compare/v1.4.2...v1.4.3) (2025-06-16)

### Bug Fixes

* add issues write permission for PR label management ([#17](https://github.com/upwindsecurity/terraform-module-template/issues/17)) ([cc64007](https://github.com/upwindsecurity/terraform-module-template/commit/cc640073277295446423d74ec3d14a86e78630df))

## [1.3.0](https://github.com/upwindsecurity/terraform-module-template/compare/v1.2.0...v1.3.0) (2025-06-16)

### Features

* update release workflow to use main branch and create release PRs ([#6](https://github.com/upwindsecurity/terraform-module-template/issues/6)) ([b0fa525](https://github.com/upwindsecurity/terraform-module-template/commit/b0fa525f6dc74185acbd0df54fb5d2f069ca8e6a))

## [1.2.0](https://github.com/upwindsecurity/terraform-module-template/compare/v1.1.1...v1.2.0) (2025-06-09)

### Features

* update configuration files for improved tooling and CI/CD ([#5](https://github.com/upwindsecurity/terraform-module-template/issues/5)) ([ef63741](https://github.com/upwindsecurity/terraform-module-template/commit/ef637412d4e21ea6be9b9e56c81e9cf1fb431162))

## [1.1.1](https://github.com/upwindsecurity/terraform-module-template/compare/v1.1.0...v1.1.1) (2025-06-09)

## [1.1.0](https://github.com/upwindsecurity/terraform-module-template/compare/v1.0.2...v1.1.0) (2025-06-09)

### Features

* update Makefile with improved functionality ([#3](https://github.com/upwindsecurity/terraform-module-template/issues/3)) ([dbb9856](https://github.com/upwindsecurity/terraform-module-template/commit/dbb98565069316ff7244734c932390581aaf1213))

## [1.0.2](https://github.com/upwindsecurity/terraform-module-template/compare/v1.0.1...v1.0.2) (2025-06-09)

### Bug Fixes

* correct changelog structure and exclude from linting ([#2](https://github.com/upwindsecurity/terraform-module-template/issues/2)) ([8d35b43](https://github.com/upwindsecurity/terraform-module-template/commit/8d35b43c839de220b3558556cc4fc471130972cb))

## [1.0.1](https://github.com/upwindsecurity/terraform-module-template/compare/v1.0.0...v1.0.1) (2025-06-09)

### Code Refactoring

* remove unused random_id resource from basic example ([#1](https://github.com/upwindsecurity/terraform-module-template/issues/1)) ([52d3861](https://github.com/upwindsecurity/terraform-module-template/commit/52d3861fc08fea39b577b4c9b74aa76575a711ce))

## 1.0.0 (2025-06-09)
