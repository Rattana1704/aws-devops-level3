#!/bin/bash
set -euo pipefail

MY_EC2=$(terraform output -raw ec2_public_dns_name)
[[ "$MY_EC2" =~ ^[A-Za-z0-9.-]+$ ]] || { echo "Terraform did not return a valid public DNS name." >&2; exit 1; }
printf 'Checking http://%s/
' "$MY_EC2"

if ! PAGE=$(curl -fsS --connect-timeout 10 --max-time 30 "http://$MY_EC2/"); then
  echo "FAIL: the website could not be reached." >&2
  exit 1
fi

if grep -qiF 'Hey me!' <<< "$PAGE"; then
  echo "YES: the deployed webpage contains Hey me!"
else
  echo "FAIL: the expected webpage text was not found." >&2
  exit 1
fi
