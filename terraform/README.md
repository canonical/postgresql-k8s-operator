<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.6.6 |
| <a name="requirement_juju"></a> [juju](#requirement\_juju) | >= 1.0, < 3.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_juju"></a> [juju](#provider\_juju) | >= 1.0, < 3.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [juju_application.k8s_postgresql](https://registry.terraform.io/providers/juju/juju/latest/docs/resources/application) | resource |
| [juju_offer.postgresql_database_offer](https://registry.terraform.io/providers/juju/juju/latest/docs/resources/offer) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_app_name"></a> [app\_name](#input\_app\_name) | Name of the application in the Juju model. | `string` | `"postgresql-k8s"` | no |
| <a name="input_base"></a> [base](#input\_base) | Application base | `string` | `"ubuntu@24.04"` | no |
| <a name="input_channel"></a> [channel](#input\_channel) | Charm channel to use when deploying | `string` | `"16/stable"` | no |
| <a name="input_config"></a> [config](#input\_config) | Application configuration. Details at https://charmhub.io/postgresql-k8s/configurations | `map(string)` | `{}` | no |
| <a name="input_constraints"></a> [constraints](#input\_constraints) | Juju constraints to apply for this application. | `string` | `"arch=amd64"` | no |
| <a name="input_juju_model"></a> [juju\_model](#input\_juju\_model) | Deprecated alias for model_uuid. | `string` | `null` | no |
| <a name="input_model_uuid"></a> [model\_uuid](#input\_model\_uuid) | UUID of the Juju model to deploy into. | `string` | `null` | no |
| <a name="input_resources"></a> [resources](#input\_resources) | Resources to use with the application | `map(string)` | `{}` | no |
| <a name="input_revision"></a> [revision](#input\_revision) | Revision number to deploy charm | `number` | `null` | no |
| <a name="input_storage_directives"></a> [storage\_directives](#input\_storage\_directives) | Storage directives to apply for this application | `map(string)` | `{}` | no |
| <a name="input_units"></a> [units](#input\_units) | Number of units to deploy | `number` | `1` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_application_name"></a> [application\_name](#output\_application\_name) | n/a |
| <a name="output_offers"></a> [offers](#output\_offers) | URLs of the Juju offers for cross-model integrations. |
| <a name="output_provides"></a> [provides](#output\_provides) | n/a |
| <a name="output_requires"></a> [requires](#output\_requires) | n/a |
<!-- END_TF_DOCS -->

## Usage

Create the Juju model to deploy into, then capture its UUID — the module's
`model_uuid` input is the model **UUID**, not its name. The deprecated
`juju_model` input remains supported. Set at least one of these inputs; if both
are set, their values must match:

```
juju add-model welcome
MODEL_UUID=$(juju show-model welcome --format json | jq -r '.welcome."model-uuid"')
```

To deploy Charmed PostgreSQL into the model, run:
```
terraform apply -var="model_uuid=$MODEL_UUID" -auto-approve
```

By default, this Terraform module will deploy PostgreSQL with `1` unit only.
To configure the module to deploy `3` units, run:
```
terraform apply -var="model_uuid=$MODEL_UUID" -var='units=3' -auto-approve
```

The storage directives example:
```
terraform apply -var="model_uuid=$MODEL_UUID" -auto-approve \
  -var='storage_directives={data="10G", archive="2G", logs="3G", temp="2G"}'
```

The juju constraints example:
```
terraform apply -var="model_uuid=$MODEL_UUID" -auto-approve \
  -var='constraints=arch=amd64 cores=4 mem=4096M virt-type=virtual-machine'
```

## Cross-model database integrations

The module automatically creates `postgresql-database-offer`, exposing the
`database` endpoint of the deployed application, including when `app_name` is
customized. To retrieve the offer URL after applying the module directly:

```shell
terraform output -json offers | jq -r '.database'
```

When using this module as a child module, access the URL with:

```hcl
module.postgresql.offers.database
```

In the client application's model, consume and integrate the offer, replacing
all `<...>` placeholders with your values:

```shell
juju consume <offer-url> external-postgresql
juju integrate <client-application>:<postgresql-endpoint> external-postgresql:database
```

The consuming user must have access to the offer. The offer name is fixed, so
only one instance of this module can create it in a given Juju model.

