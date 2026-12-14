#!/bin/bash
set -euo pipefail

: "${TF_LAB_OWNER:?Set TF_LAB_OWNER to your existing resource-owner suffix}"
: "${TF_STATE_BUCKET:?Set TF_STATE_BUCKET to your existing state bucket}"
: "${TF_STATE_REGION:?Set TF_STATE_REGION to your existing backend region}"

[[ "$TF_LAB_OWNER" =~ ^[A-Za-z0-9._-]+$ ]] || { echo "Invalid owner value." >&2; exit 1; }
[[ "$TF_STATE_BUCKET" =~ ^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$ ]] || { echo "Invalid bucket name." >&2; exit 1; }
[[ "$TF_STATE_REGION" =~ ^[a-z]{2}(-[a-z]+)+-[0-9]+$ ]] || { echo "Invalid region." >&2; exit 1; }
[[ -f main.tf && -f variables.tf && -f s3.tf ]] || { echo "Run this script from your Terraform project folder." >&2; exit 1; }

LAB_ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
aws s3api head-bucket --bucket "$TF_STATE_BUCKET" --region "$TF_STATE_REGION" --expected-bucket-owner "$LAB_ACCOUNT" >/dev/null

cat > terraform.tfvars <<EOV
aws_owner = "$TF_LAB_OWNER"
EOV

cat > backend.tf <<EOT
terraform {
  backend "s3" {
    bucket       = "$TF_STATE_BUCKET"
    key          = "devops.school"
    region       = "$TF_STATE_REGION"
    encrypt      = true
    use_lockfile = true
  }
}
EOT

cat > state-bucket.generated.tf <<EOL
locals {
  state_bucket_name = "$TF_STATE_BUCKET"
}
EOL

printf 'Generated backend.tf, terraform.tfvars, and state-bucket.generated.tf
'
printf 'Verified existing state bucket: %s
' "$TF_STATE_BUCKET"
printf 'Backend region: %s
' "$TF_STATE_REGION"
