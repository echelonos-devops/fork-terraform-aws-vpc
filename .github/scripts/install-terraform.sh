#!/usr/bin/env bash
set -euo pipefail

version="${1:?Terraform version is required}"
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$ ]]; then
  echo "Invalid Terraform version: $version" >&2
  exit 1
fi

work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT
cd "$work_dir"

archive="terraform_${version}_linux_amd64.zip"
sums="terraform_${version}_SHA256SUMS"
signature="${sums}.sig"
base_url="https://releases.hashicorp.com/terraform/${version}"

curl --retry 3 --retry-all-errors --retry-delay 3 -fsSLO "${base_url}/${archive}"
curl --retry 3 --retry-all-errors --retry-delay 3 -fsSLO "${base_url}/${sums}"
curl --retry 3 --retry-all-errors --retry-delay 3 -fsSLO "${base_url}/${signature}"
curl --retry 3 --retry-all-errors --retry-delay 3 -fsSL https://www.hashicorp.com/.well-known/pgp-key.txt -o hashicorp.asc

expected_fingerprint="C874011F0AB405110D02105534365D9472D7468F"
actual_fingerprint=$(gpg --batch --with-colons --import-options show-only --import hashicorp.asc 2>/dev/null | awk -F: '/^fpr:/ {print $10; exit}')
if [[ "$actual_fingerprint" != "$expected_fingerprint" ]]; then
  echo "Unexpected HashiCorp signing key fingerprint: $actual_fingerprint" >&2
  exit 1
fi

mkdir -m 0700 gnupg
export GNUPGHOME="$work_dir/gnupg"
gpg --batch --quiet --import hashicorp.asc
gpg --batch --verify "$signature" "$sums"

grep "  ${archive}\$" "$sums" | sha256sum -c -
unzip -qq "$archive" terraform
sudo install -m 0755 terraform /usr/local/bin/terraform
/usr/local/bin/terraform version
