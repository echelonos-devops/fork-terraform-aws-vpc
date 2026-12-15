#!/usr/bin/env bash
set -euo pipefail

python3 -m venv ~/.venv
~/.venv/bin/pip install -q pre-commit==4.2.0

curl --retry 3 --retry-all-errors --retry-delay 3 -fsSLo terraform-docs.tar.gz \
  "https://github.com/terraform-docs/terraform-docs/releases/download/${TERRAFORM_DOCS_VERSION}/terraform-docs-${TERRAFORM_DOCS_VERSION}-linux-amd64.tar.gz"
echo "${TERRAFORM_DOCS_SHA256}  terraform-docs.tar.gz" | sha256sum -c -
sudo tar -xzf terraform-docs.tar.gz -C /usr/bin terraform-docs
rm terraform-docs.tar.gz

curl --retry 3 --retry-all-errors --retry-delay 3 -fsSLo tflint.zip \
  "https://github.com/terraform-linters/tflint/releases/download/${TFLINT_VERSION}/tflint_linux_amd64.zip"
echo "${TFLINT_SHA256}  tflint.zip" | sha256sum -c -
sudo unzip -qq tflint.zip tflint -d /usr/bin
rm tflint.zip

curl --retry 3 --retry-all-errors --retry-delay 3 -fsSLo hcledit.tar.gz \
  "https://github.com/minamijoyo/hcledit/releases/download/${HCLEDIT_VERSION}/hcledit_${HCLEDIT_VERSION#v}_linux_amd64.tar.gz"
echo "${HCLEDIT_SHA256}  hcledit.tar.gz" | sha256sum -c -
sudo tar -xzf hcledit.tar.gz -C /usr/bin hcledit
rm hcledit.tar.gz
