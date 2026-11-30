mock_provider "juju" {}

variables {
  model_uuid = "11111111-2222-4333-8444-555555555555"
}

run "database_offer_is_configured" {
  command = plan

  assert {
    condition     = juju_offer.postgresql_database_offer.name == "postgresql-database-offer"
    error_message = "the database offer must have a stable name"
  }

  assert {
    condition     = juju_offer.postgresql_database_offer.model_uuid == var.model_uuid
    error_message = "the offer must use the configured model UUID"
  }

  assert {
    condition     = juju_offer.postgresql_database_offer.application_name == juju_application.k8s_postgresql.name
    error_message = "the offer must expose the deployed application"
  }

  assert {
    condition     = toset(juju_offer.postgresql_database_offer.endpoints) == toset(["database"])
    error_message = "the offer must expose the database endpoint"
  }
}

run "database_offer_follows_custom_application_name" {
  command = plan

  variables {
    app_name = "pg-custom"
  }

  assert {
    condition     = juju_offer.postgresql_database_offer.application_name == "pg-custom"
    error_message = "the offer must respect app_name"
  }
}

run "database_offer_url_is_published" {
  command = apply

  override_resource {
    target = juju_offer.postgresql_database_offer
    values = {
      url = "admin/testing.postgresql-database-offer"
    }
  }

  assert {
    condition     = output.offers.database == "admin/testing.postgresql-database-offer"
    error_message = "offers.database must publish the offer URL"
  }
}
