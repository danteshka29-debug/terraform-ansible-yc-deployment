#!/bin/bash
set -e

TERRAFORM_DIR="terraform"

info() {
    echo -e "\033[34m[INFO]\033[0m $1"
}

success() {
    echo -e "\033[32m[SUCCESS]\033[0m $1"
}

info "Destroying infrastructure..."
cd "$TERRAFORM_DIR"

info "Getting Yandex.Cloud IAM token..."
YC_TOKEN=$(yc iam create-token)

terraform destroy -auto-approve -var="yc_token=$YC_TOKEN" -var-file="terraform.tfvars"

success "Infrastructure destroyed."