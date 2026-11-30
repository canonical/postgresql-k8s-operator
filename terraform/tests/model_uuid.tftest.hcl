mock_provider "juju" {}

run "model_uuid_is_used_by_application_and_offer" {
  command = plan

  variables {
    model_uuid = "11111111-2222-4333-8444-555555555555"
  }

  assert {
    condition     = juju_application.k8s_postgresql.model_uuid == var.model_uuid && juju_offer.postgresql_database_offer.model_uuid == var.model_uuid
    error_message = "the application and offer must use model_uuid"
  }
}

run "legacy_juju_model_is_used_by_application_and_offer" {
  command = plan

  variables {
    juju_model = "11111111-2222-4333-8444-555555555555"
  }

  assert {
    condition     = juju_application.k8s_postgresql.model_uuid == var.juju_model && juju_offer.postgresql_database_offer.model_uuid == var.juju_model
    error_message = "the application and offer must remain compatible with juju_model"
  }
}

run "matching_model_inputs_are_accepted" {
  command = plan

  variables {
    model_uuid = "11111111-2222-4333-8444-555555555555"
    juju_model = "11111111-2222-4333-8444-555555555555"
  }

  assert {
    condition     = juju_offer.postgresql_database_offer.model_uuid == var.model_uuid
    error_message = "matching model inputs must be accepted"
  }
}

run "conflicting_model_inputs_are_rejected" {
  command = plan

  variables {
    model_uuid = "11111111-2222-4333-8444-555555555555"
    juju_model = "aaaaaaaa-bbbb-4ccc-8ddd-eeeeeeeeeeee"
  }

  expect_failures = [juju_application.k8s_postgresql]
}

run "missing_model_input_is_rejected" {
  command = plan

  expect_failures = [juju_application.k8s_postgresql]
}
