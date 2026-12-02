terraform {
  backend "local" {
    path = "terraform.tfstate"
  }

  # Taller remoto:
  # backend "azurerm" {
  #   resource_group_name  = "rg-tfstate"
  #   storage_account_name = "sttfstateplaceholder"
  #   container_name       = "tfstate"
  #   key                  = "azure/platform.tfstate"
  # }
}
