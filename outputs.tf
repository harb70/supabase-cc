output "supabase_url" {
  description = "Public Supabase API URL (Kong gateway)"
  value       = module.kong.public_url
}

output "supabase_anon_key" {
  description = "Supabase anonymous key for client-side usage"
  value       = var.anon_key
  sensitive   = true
}

output "supabase_service_role_key" {
  description = "Supabase service role key (admin access)"
  value       = var.service_role_key
  sensitive   = true
}

output "postgres_connection_string" {
  description = "PostgreSQL connection string"
  value       = module.postgresql.connection_string
  sensitive   = true
}

output "postgres_pooled_connection_string" {
  description = "PostgreSQL pooled connection string via Supavisor"
  value       = module.supavisor.pooled_connection_string
  sensitive   = true
}

output "storage_endpoint" {
  description = "Storage API endpoint"
  value       = var.enable_storage ? module.storage[0].public_url : null
}

output "kong_app_id" {
  description = "Kong application ID on Clever Cloud"
  value       = module.kong.app_id
}

output "postgresql_addon_id" {
  description = "PostgreSQL addon ID on Clever Cloud"
  value       = module.postgresql.addon_id
}

output "gotrue_app_id" {
  description = "GoTrue application ID on Clever Cloud"
  value       = module.gotrue.app_id
}

output "postgrest_app_id" {
  description = "PostgREST application ID on Clever Cloud"
  value       = module.postgrest.app_id
}

output "realtime_app_id" {
  description = "Realtime application ID on Clever Cloud"
  value       = module.realtime.app_id
}

output "supavisor_app_id" {
  description = "Supavisor application ID on Clever Cloud"
  value       = module.supavisor.app_id
}

output "storage_app_id" {
  description = "Storage application ID on Clever Cloud"
  value       = var.enable_storage ? module.storage[0].app_id : null
}

output "cellar_host" {
  description = "Cellar S3 endpoint"
  value       = module.config.cellar_host
}

output "internal_urls" {
  description = "Internal service URLs for debugging"
  value = {
    gotrue    = module.gotrue.internal_url
    postgrest = module.postgrest.internal_url
    realtime  = module.realtime.internal_url
    supavisor = module.supavisor.internal_url
    storage   = var.enable_storage ? module.storage[0].internal_url : null
    functions = var.enable_functions ? module.edge_functions[0].internal_url : null
    pg_meta   = var.enable_studio ? module.pg_meta[0].internal_url : null
    studio    = var.enable_studio ? module.studio[0].internal_url : null
  }
  sensitive = true
}

output "pg_meta_app_id" {
  description = "pg-meta application ID on Clever Cloud"
  value       = var.enable_studio ? module.pg_meta[0].app_id : null
}

output "studio_url" {
  description = "Supabase Studio dashboard URL"
  value       = var.enable_studio ? module.studio[0].internal_url : null
}

output "studio_app_id" {
  description = "Studio application ID on Clever Cloud"
  value       = var.enable_studio ? module.studio[0].app_id : null
}

output "functions_app_id" {
  description = "Edge Functions application ID on Clever Cloud"
  value       = var.enable_functions ? module.edge_functions[0].app_id : null
}

output "functions_url" {
  description = "Edge Functions URL"
  value       = var.enable_functions ? module.edge_functions[0].public_url : null
}
