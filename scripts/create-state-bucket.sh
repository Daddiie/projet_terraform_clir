#!/usr/bin/env bash
# Crée le bucket de state Terraform du collègue, avec versionnement.
set -euo pipefail

TRIGRAMME="${1:?Usage : $0 cli}"
BUCKET="medilab-tfstate-${TRIGRAMME,,}"
REGION="us-east-1"

if aws s3api head-bucket --bucket "$BUCKET" 2>/dev/null; then
  echo "Le bucket $BUCKET existe déjà."
else
  echo "Création de $BUCKET..."
  aws s3api create-bucket --bucket "$BUCKET" --region "$REGION"
fi

echo "Activation du versionnement..."
aws s3api put-bucket-versioning --bucket "$BUCKET" \
  --versioning-configuration Status=Enabled

aws s3api get-bucket-versioning --bucket "$BUCKET"
