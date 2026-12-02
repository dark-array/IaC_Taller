# La API y SQL Server se ejecutan con Docker Compose.
module "platform" {
  source = "../../modules/local"

  project_name            = var.project_name
  environment             = var.environment
  region                  = var.region
  image_tag               = var.image_tag
  min_replicas            = var.min_replicas
  max_replicas            = var.max_replicas
  cpu                     = var.cpu
  memory                  = var.memory
  db_mode                 = var.db_mode
  owner                   = var.owner
  deployed_at             = timestamp()
  local_connection_string = var.local_connection_string
}
