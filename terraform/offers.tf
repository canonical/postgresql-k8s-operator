resource "juju_offer" "postgresql_database_offer" {
  name             = "postgresql-database-offer"
  model_uuid       = local.model_uuid
  application_name = juju_application.k8s_postgresql.name
  endpoints        = ["database"]
}
