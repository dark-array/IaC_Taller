data "cloudflare_zone" "main" {
  name = var.zone_name
}

locals {
  # Cloudflare espera host o IP, no una URL.
  origin = split("/", replace(replace(var.api_url, "https://", ""), "http://", ""))[0]
}

resource "cloudflare_record" "api" {
  zone_id = data.cloudflare_zone.main.id
  name    = var.record_name
  type    = var.record_type
  value   = local.origin
  proxied = true
  ttl     = 1
}

resource "cloudflare_zone_settings_override" "ssl" {
  count = var.enable_strict_ssl ? 1 : 0

  zone_id = data.cloudflare_zone.main.id

  settings {
    ssl = "strict"
  }
}
