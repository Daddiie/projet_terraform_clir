# envs/prod/backend.tf
terraform {
  backend "s3" {
    bucket       = "medilab-tfstate-cli"
    key          = "medilab-infra/envs/prod/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
