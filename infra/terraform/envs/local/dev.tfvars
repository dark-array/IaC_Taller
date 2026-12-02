project_name            = "asistencia"
environment             = "dev"
region                  = "us-east-1"
image_tag               = "local"
min_replicas            = 1
max_replicas            = 1
cpu                     = 0.5
memory                  = "512M"
db_mode                 = "shared"
enable_cloudflare       = false
cloudflare_zone         = "universidad.example"
owner                   = "equipo-iac"
local_connection_string = "Server=sqlserver,1433;Database=Asistencia;User Id=sa;Password=PLACEHOLDER_SOLO_TALLER;TrustServerCertificate=True;"
