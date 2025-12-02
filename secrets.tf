resource "random_password" "postgres_password" {
  count   = var.postgres_password == "" ? 1 : 0
  length  = 32
  special = false
}

resource "random_password" "jwt_secret" {
  count   = var.jwt_secret == "" ? 1 : 0
  length  = 64
  special = false
}

resource "random_password" "secret_key_base" {
  length  = 64
  special = false
}

resource "random_bytes" "vault_enc_key" {
  length = 32
}

locals {
  postgres_password = var.postgres_password != "" ? var.postgres_password : random_password.postgres_password[0].result
  jwt_secret        = var.jwt_secret != "" ? var.jwt_secret : random_password.jwt_secret[0].result
  secret_key_base   = random_password.secret_key_base.result
  vault_enc_key     = random_bytes.vault_enc_key.base64
}
