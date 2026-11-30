locals {
  model_uuid = var.model_uuid != null ? var.model_uuid : var.juju_model
}

resource "juju_application" "k8s_postgresql" {
  name  = var.app_name
  trust = true

  charm {
    name     = "postgresql-k8s"
    channel  = var.channel
    revision = var.revision
    base     = var.base
  }

  storage_directives = var.storage_directives

  units       = var.units
  constraints = var.constraints
  config      = var.config
  resources   = var.resources
  model_uuid  = local.model_uuid

  lifecycle {
    precondition {
      condition     = local.model_uuid != null && local.model_uuid != ""
      error_message = "Set model_uuid (or the deprecated juju_model input) to the Juju model UUID."
    }
    precondition {
      condition     = var.model_uuid == null || var.juju_model == null || var.model_uuid == var.juju_model
      error_message = "model_uuid and juju_model must match when both are set."
    }
  }
}
