output "cluster_id" {
  description = "PostgreSQL cluster ID"
  value       = yandex_mdb_postgresql_cluster.db_cluster.id
}

output "cluster_name" {
  description = "PostgreSQL cluster name"
  value       = yandex_mdb_postgresql_cluster.db_cluster.name
}

output "cluster_host_fqdn" {
  description = "PostgreSQL cluster host FQDN"
  value       = yandex_mdb_postgresql_cluster.db_cluster.host[0].fqdn
}

output "database_name" {
  description = "Database name"
  value       = yandex_mdb_postgresql_database.db.name
}

output "db_user_name" {
  description = "Database user name"
  value       = yandex_mdb_postgresql_user.db_user.name
}

output "connection_string" {
  description = "PostgreSQL connection string"
  value       = "postgresql://${yandex_mdb_postgresql_user.db_user.name}:***@${yandex_mdb_postgresql_cluster.db_cluster.host[0].fqdn}:6432/${yandex_mdb_postgresql_database.db.name}"
}
