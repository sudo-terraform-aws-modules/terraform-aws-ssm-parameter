# Changelog

All notable changes to this module are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the module uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [1.0.0] - 2026-12-27

### Added

- Initial release of the SSM Parameter Store wrapper.
- Typed `parameters` map input accepting String, StringList and SecureString with per-entry tier, data_type, allowed_pattern and tags.
- KMS enforcement: SecureString entries must supply `key_id`, rejected at plan time with an actionable error.
- Allowlist validation for `type`, `tier` and `data_type`; name validation for the SSM character set and reserved prefixes (`aws`, `ssm`).
- `default_tags` input merged under each parameter's own tags.
- `create` guard that produces an empty plan when set to false.
- Examples in [examples/minimal](examples/minimal) and [examples/complete](examples/complete).
- Unit test suite under [tests/unit.tftest.hcl](tests/unit.tftest.hcl) covering every validation and the acceptance path.

[1.0.0]: https://github.com/sudo-terraform-aws-modules/terraform-aws-ssm-parameter/releases/tag/v1.0.0
