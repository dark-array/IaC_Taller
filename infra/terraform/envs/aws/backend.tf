terraform {
  backend "local" {
    path = "terraform.tfstate"
  }

  # Taller remoto:
  # backend "s3" {
  #   bucket         = "tfstate-placeholder"
  #   key            = "aws/platform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "terraform-locks"
  #   encrypt        = true
  # }
}
