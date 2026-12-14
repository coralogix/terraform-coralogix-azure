# Changelog

## v3.1.0
#### **eventhub**
### 💡 Enhancements 💡
- Bumped **eventhub** function package to v3.9.0
- New optional **eventhub** variable `EventhubStartPosition` (`earliest` or `latest`, default `earliest`), matching the ARM template parameter added in EventHub v3.9.0. It sets where a partition with no checkpoint starts reading: `earliest` sends all events retained in the Event Hub (the existing behavior), `latest` sends only new events. Partitions with a checkpoint always resume from it. With `latest`, events can be skipped until each partition has its first checkpoint

## v3.0.0
#### **eventhub**, **blobtootel**
### ⚠️ Breaking Change ⚠️
- Republishes v2.5.0 as a major version. v2.5.0 introduced a breaking change (both modules now require the `azapi` provider, `Azure/azapi ~> 2.3`, and a `provider "azapi" {}` block) but was released as a minor version because the release rules did not treat breaking changes as major. No module code changes compared to v2.5.0
- **Upgrading from v2.x:** add the `azapi` provider and a `provider "azapi" {}` block (with the same credentials as `azurerm` if those are set explicitly in the provider block), then run `terraform init -upgrade`. Inputs are unchanged and function apps are updated in place, with a one-time restart. See "Upgrading from v2.x to v3.0" in the README
### 🧰 Other changes 🧰
- Release rules now treat breaking changes (`!` or `BREAKING CHANGE`) as major releases, and changes to `.releaserc.json` trigger the release workflow
- Root README examples: use module version `~> 3.0` instead of `1.0.13`, and `CoralogixRegion = "EU1"` instead of `"Europe"` (which the `eventhub` module rejects)

## v2.5.0
#### **eventhub**, **blobtootel**
### ⚠️ Breaking Change ⚠️
- Both modules now require the `azapi` provider (`Azure/azapi ~> 2.3`) in addition to `azurerm`. Add a `provider "azapi" {}` block to your root configuration
### 🐛 Bug Fixes 🐛
- Fixed `WEBSITE_RUN_FROM_PACKAGE` failing to apply when the function app is created on a Linux Consumption plan, because the pinned package URL redirects (GitHub release assets 302 to a signed host) and Azure refuses app creation when this setting points at a redirecting URL. It is now applied after the function app exists via `azapi_update_resource`, merged into the existing app settings (read with the `config/appsettings/list` action, since the write replaces the whole collection), mirroring the equivalent fix already shipped in `coralogix-azure-serverless`'s EventHub ARM template (v3.8.4)
- Fixed **blobtootel** function failing to start (`'%EVENT_HUB_CONSUMER_GROUP%' does not resolve to a value`): the module created an Event Hub consumer group but never passed it to the function, which reads it from `EVENT_HUB_CONSUMER_GROUP` since BlobToOtel v3. The app setting is now set to the module's consumer group
### 💡 Enhancements 💡
- Bumped **eventhub** function package to v3.8.6: failed exports to Coralogix are no longer dropped silently. A failed export fails the invocation and the Event Hub retry policy holds the checkpoint until delivery succeeds
- Bumped **blobtootel** function package to v3.1.2
- New optional **eventhub** variables `OtelLogLevel` (default `"warn"`) and `MaxInFlightExports` (default `64`), matching the ARM template parameters added in EventHub v3.8.6

## v2.4.0
#### **blobstorage**, **diagnosticdata**, **eventhub**, **storagequeue**
### 💡 Enhancements 💡
- Updated the Coralogix ingress endpoints to the new regional domains (`coralogix.com` → `eu1.coralogix.com`, `coralogix.in` → `ap1.coralogix.com`, `coralogixsg.com` → `ap2.coralogix.com`, `coralogix.us` → `us1.coralogix.com`, `cx498.coralogix.com` → `us2.coralogix.com`)
- Added the new region names `EU1`, `EU2`, `US1`, `US2`, `US3`, `AP1`, `AP2`, `AP3` to `CoralogixRegion` in **diagnosticdata** and **storagequeue**, aligning them with **eventhub**
- Added support for the `US3` region across **blobstorage**, **diagnosticdata**, **eventhub** and **storagequeue**
- Added support for the `AP3` region in **diagnosticdata** and **storagequeue**
- The legacy region names `Europe`, `Europe2`, `India`, `Singapore`, `US` and `US2` remain accepted in **diagnosticdata** and **storagequeue**, and now resolve to the new domains, so existing configurations continue to work unchanged

## v2.3.0
#### **eventhub**
### 💡 Enhancements 💡
- Upgrade to EventHub v3.8.0 Function App with optional metadata attributes support
- Added `IncludeMetadata` variable (default: `false`) - When enabled, attaches additional OTel attributes per log record: `threadId`, `message.index`, `azure.subscription_id`, `azure.resource_group`, and `azure.provider`
- `function.name` is always included regardless of the setting

## v2.2.0
#### **eventhub**
### 💡 Enhancements 💡
- Upgrade to EventHub v3.6.0 Function App with dynamic Application/Subsystem selector support
- Added `CoralogixApplicationSelector` variable - Dynamic application name selector with template `{{ $.field }}` or regex `/pattern/` syntax
- Added `CoralogixSubsystemSelector` variable - Dynamic subsystem name selector with template `{{ $.field }}` or regex `/pattern/` syntax
- Selectors support fallback expressions with `||` operator (e.g., `{{ $.category || $.metricName }}`)
- Falls back to static `CoralogixApplication`/`CoralogixSubsystem` when selector doesn't match
- Updated Function App package to v3.6.1

## v2.1.0
#### **eventhub**
### 💡 Enhancements 💡
- Upgrade to EventHub v3.5.0 Function App with dynamic app/subsystem name and log filtering support
- Added `NewlinePattern` variable - Regex pattern to split multi-line text logs into separate entries
- Added `BlockingPattern` variable - Regex pattern to filter/block logs (e.g., `\[DEBUG\]` to block debug logs)
- Updated Function App package to v3.5.0

## v2.0.0
#### **eventhub**
### ⚠️ Breaking Change ⚠️
- Upgrade to EventHub v3.0.0 Function App with BREAKING CHANGES:
  - Updated Node.js runtime from 18 to 22
  - Updated Azure provider requirement to ~> 4.0 for Node.js 22 support (requires explicit subscription_id in provider configuration)
  - Migrated from S3 bucket deployment to GitHub releases
  - Replaced REST API with OpenTelemetry (OTLP) protocol for log ingestion
  - Updated region naming convention (Europe → EU1, Europe2 → EU2, India → AP1, Singapore → AP2, US → US1)
  - Added new regions: US2 (Oregon) and AP3 (Jakarta)
  - Added EventHub Consumer Group support with configurable consumer group variable
  - Added Function App Name customization support (optional, auto-generated if not provided)
  - Changed default function name pattern to match ARM template: `coralogix-eventhub-func-{uniqueId}`
  - Updated environment variables to use OTEL format (OTEL_EXPORTER_OTLP_ENDPOINT, OTEL_EXPORTER_OTLP_HEADERS)
  - Changed variable names: CORALOGIX_APP_NAME → CORALOGIX_APPLICATION, CORALOGIX_SUB_SYSTEM → CORALOGIX_SUBSYSTEM

## v1.0.14
#### **Multiple Modules**
### 🔧 Maintenance 🔧
- ci: add terraform validate steps

## v1.0.13
#### **blobstorage**
### 💡 Enhancements 💡
- CDS-2391 rewrite the function to otel-logs-sdk

## v1.0.12
#### **blobstorage**
### 💡 Enhancements 💡
- Add EnableBlobMetadata variable to enable logging metadata including the blob name and path.

## v1.0.11
#### **blobstorage**
### 💡 Enhancements 💡
- Add DebugEnabled variable to enable debug logging in the Function App.

## v1.0.10
#### **blobstorage**, **diagnosticdata**, **eventhub**, **storagequeue**
### ⚠️ Breaking Change ⚠️
- Replacing "Classic" Application Insights with Workspace-Based Application Insights.

#### **diagnosticdata**
### 💡 Enhancements 💡
- Add missing FunctionAppServicePlanType to variables.tf

## v1.0.0
#### **blobtootel**
### 🚀 New components 🚀
- Initial release.
