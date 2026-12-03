module "platform" {
  source = "../../modules/aws"

  project_name      = var.project_name
  environment       = var.environment
  region            = var.region
  image_tag         = var.image_tag
  min_replicas      = var.min_replicas
  max_replicas      = var.max_replicas
  cpu               = var.cpu
  memory            = var.memory
  db_mode           = var.db_mode
  owner             = var.owner
  db_admin_password = var.db_admin_password
  deployed_at       = timestamp()
}

module "cloudflare" {
  count  = var.enable_cloudflare ? 1 : 0
  source = "../../modules/cloudflare"

  zone_name         = var.cloudflare_zone
  api_url           = module.platform.api_url
  record_name       = var.cloudflare_record_name
  enable_strict_ssl = false
}
