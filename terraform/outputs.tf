output "application_name" {
  value = juju_application.k8s_postgresql.name
}


output "offers" {
  description = "URLs of the Juju offers for cross-model integrations."
  value = {
    database = juju_offer.postgresql_database_offer.url
  }
}

output "provides" {
  value = {
    database                  = "database"
    metrics_endpoint          = "metrics-endpoint"
    grafana_dashboard         = "grafana-dashboard"
    replication_offer         = "replication-offer"
    logical_replication_offer = "logical-replication-offer"
  }
}

output "requires" {
  value = {
    replication         = "replication"
    logical_replication = "logical-replication"
    peer_certificates   = "peer-certificates"
    client_certificates = "client-certificates"
    receive_ca_cert     = "receive-ca-cert"
    s3_parameters       = "s3-parameters"
    ldap                = "ldap"
    logging             = "logging"
    tracing             = "tracing"
  }
}
