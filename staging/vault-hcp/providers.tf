terraform {
  required_version = "~> 1.14" # terraform_required_version
  required_providers {
    hcp = {
      source  = "hashicorp/hcp"
      version = "= 0.111.0" # required_providers version
    }
    aws = {
      source  = "hashicorp/aws"
      version = "= 6.33.0" # required_providers version
    }
  }
}

provider "aws" {
  region = "eu-west-1"
  default_tags {
    tags = {
      Owner           = var.aws_tag_owner
      Environment     = "dev"
      ApplicationCode = var.aws_app_code
      SubProject      = var.aws_app_code
      Criticity       = var.aws_criticity
      Note            = var.aws_note
      BU              = var.aws_bu_name
      Support         = var.aws_tag_support
      Creator         = var.aws_creator
      DateTimeTag     = "nodef"
      Terraform       = true
      Team            = "usilo"
    }
  }
}

provider "hcp" {
  project_id    = jsondecode(data.aws_secretsmanager_secret_version.hcp_secrets.secret_string)["HCP_PROJECT_ID"]
  client_id     = jsondecode(data.aws_secretsmanager_secret_version.hcp_secrets.secret_string)["HCP_CLIENT_ID"]
  client_secret = jsondecode(data.aws_secretsmanager_secret_version.hcp_secrets.secret_string)["HCP_CLIENT_SECRET"]
}
