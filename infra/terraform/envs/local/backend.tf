terraform {
  backend "local" {
    path = "terraform.tfstate"
  }

  # Alternativa remota para el taller:
  # backend "s3" {
  #   bucket         = "tfstate-placeholder"
  #   key            = "local/platform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "terraform-locks"
  #   encrypt        = true
  # }
}
