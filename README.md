# Terraform Provider AWS Utils

Terraform provider for tasks that the official
[AWS provider](https://github.com/hashicorp/terraform-provider-aws) does not perform, such as deleting the default
VPC of a Region.

This is a maintained fork of
[cloudposse/terraform-provider-awsutils](https://github.com/cloudposse/terraform-provider-awsutils). It differs in
three ways:

- It is built on the Terraform Plugin Framework, the AWS SDK for Go v2 and current dependencies.
- Every resource takes a `region` and an `account`, so one provider configuration manages every Region and, with a
  role to assume, every AWS account.
- It is published as `viliampucik/awsutils`.

## Usage

```hcl
terraform {
  required_providers {
    awsutils = {
      source = "viliampucik/awsutils"
    }
  }
}

provider "awsutils" {
  region = "us-east-2"

  # The role to assume for resources that set `account` to another AWS account.
  assume_role_in_account {
    role_name = "terraform"
  }
}

resource "awsutils_default_vpc_deletion" "default" {
  for_each = toset(["us-east-2", "eu-west-1"])

  region  = each.value
  account = "222222222222"
}
```

See the [docs](./docs) for every resource and data source, and
[Managing several Regions and accounts with one provider configuration](./docs/guides/per-resource-region-and-account.md)
for the `region` and `account` arguments.

Authentication works as in the
[AWS provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs#authentication-and-configuration).

## Resources and data sources

| Name | Purpose |
|---|---|
| `awsutils_default_vpc_deletion` | Deletes the default VPC of a Region. |
| `awsutils_expiring_iam_access_key` | An IAM access key that is replaced after a maximum age. |
| `awsutils_guardduty_organization_settings` | Enables existing organization accounts as GuardDuty members. Deprecated. |
| `awsutils_macie2_organization_settings` | Enables existing organization accounts as Macie members. |
| `awsutils_security_hub_control_disablement` | Disables a Security Hub control. |
| `awsutils_security_hub_organization_settings` | Enables existing organization accounts as Security Hub members. |
| `awsutils_arn` (data source) | Parses an ARN. |
| `awsutils_caller_identity` (data source) | The identity of the credentials, with the IAM role ARN of an assumed role. |
| `awsutils_ec2_client_vpn_export_client_config` (data source) | Exports the client configuration of a Client VPN endpoint. |

## Moving from `cloudposse/awsutils`

State written by `cloudposse/awsutils` 0.20.1 plans without changes. To switch an existing state to this provider:

1. Change `source` in `required_providers` to `viliampucik/awsutils`.
2. Point the state at the new address:

   ```sh
   terraform state replace-provider cloudposse/awsutils viliampucik/awsutils
   ```

3. Run `terraform init -upgrade` to install the provider, then `terraform plan`.

What changes:

- Terraform 1.0 or later is required.
- The `aws_arn` data source is `awsutils_arn`.
- The `endpoints` block accepts only the services the provider uses: `ec2`, `guardduty`, `iam`, `macie2`,
  `securityhub` and `sts`.
- The deprecated `AWS_EC2_ENDPOINT`, `AWS_IAM_ENDPOINT` and `AWS_STS_ENDPOINT` environment variables still work, as do
  their `TF_AWS_` forms. Prefer `AWS_ENDPOINT_URL_<SERVICE>`, which the AWS SDK reads.
- `forbidden_account_ids` is enforced. Earlier versions accepted it and never rejected an account.
- `default_tags`, `ignore_tags`, `s3_use_path_style`, `s3_force_path_style` and `skip_get_ec2_platforms` never had an
  effect on the resources of this provider. They are deprecated.
- `awsutils_guardduty_organization_settings` is deprecated in favor of `aws_guardduty_organization_configuration` of
  the AWS provider.

## Development

```sh
make build              # build the provider
make test               # run the tests
make testacc            # also check state written by cloudposse/awsutils 0.20.1
make lint               # golangci-lint
make docs               # regenerate docs/
make validate-examples  # terraform validate every example
```

The tests run the provider against a fake of the AWS APIs. They need the `terraform` CLI, no AWS account, and create
no real resources. See [docs/developer.md](./docs/developer.md) for running a local build with Terraform.

The Go module path is still `github.com/cloudposse/terraform-provider-awsutils`, to keep the fork easy to compare
and merge with upstream.

## Releasing

Pushing a tag `v*` runs [GoReleaser](./.goreleaser.yml), which builds, signs and publishes a GitHub release in the
layout the Terraform Registry expects. The tests run first. The tag must be a version above `v0.20.1`, the last
upstream release, whose tags this repository carries.

One-time setup:

- Enable GitHub Actions and Dependabot for the repository. Both are off by default in a fork.
- Add the repository secrets `GPG_PRIVATE_KEY`, an ASCII-armored private key, and `PASSPHRASE`.
- Sign in to the [Terraform Registry](https://registry.terraform.io), add the public key of that GPG key under
  signing keys, and publish this repository as a provider.

## License

[MPL-2.0](./LICENSE). Copyright Cloud Posse, LLC and contributors.
