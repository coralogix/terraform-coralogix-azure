variable "CoralogixRegion" {
  description = "The Coralogix location region, possible options are [EU1, EU2, US1, US2, US3, AP1, AP2, AP3]"
  type        = string
  validation {
    condition     = contains(["EU1", "EU2", "US1", "US2", "US3", "AP1", "AP2", "AP3", "Custom"], var.CoralogixRegion)
    error_message = "The coralogix region must be one of these values: [EU1, EU2, US1, US2, US3, AP1, AP2, AP3, Custom]."
  }
}

variable "CustomDomain" {
  description = "Your Custom OTLP endpoint for the Coralogix account. Ignore unless you have a custom endpoint. Format: hostname:port (e.g., ingress.customsubdomain.coralogix.com:443)"
  type        = string
  default     = "ingress.customsubdomain.coralogix.com:443"
}

variable "CoralogixPrivateKey" {
  description = "The Coralogix private key which is used to validate your authenticity"
  type        = string
  sensitive   = true
}

variable "CoralogixApplication" {
  description = "The name of your application"
  type        = string
}

variable "CoralogixSubsystem" {
  description = "The subsystem name of your application"
  type        = string
}

variable "FunctionResourceGroupName" {
  description = "The name of the resource group into which to deploy the Function App"
  type        = string
}

variable "FunctionStorageAccountName" {
  description = "The name of the storage account that the Function App will use"
  type        = string
}

variable "FunctionAppServicePlanType" {
  description = "The type of the App Service Plan to use for the Function App"
  type        = string
  default     = "Consumption"
  validation {
    condition     = contains(["Consumption", "Premium"], var.FunctionAppServicePlanType)
    error_message = "The function app service plan type must be on of these values: [Consumption, Premium]."
  }
}

variable "EventhubResourceGroupName" {
  description = "The name of the resource group that the eventhub belong to"
  type        = string
}

variable "EventhubNamespace" {
  description = "The name of the EventHub Namespace."
  type        = string
}

variable "EventhubInstanceName" {
  description = "The name of the EventHub Instance."
  type        = string
}

variable "EventhubConsumerGroup" {
  description = "The name of the EventHub Consumer Group."
  type        = string
  default     = "$Default"
}

variable "EventhubStartPosition" {
  description = "Optional: Where to start reading a partition that has no checkpoint, e.g. on a new deployment: 'earliest' (default) sends all events retained in the Event Hub, 'latest' sends only new events. Partitions with a checkpoint always resume from it. With 'latest', events can be skipped until each partition has its first checkpoint."
  type        = string
  default     = "earliest"
  validation {
    condition     = contains(["earliest", "latest"], var.EventhubStartPosition)
    error_message = "EventhubStartPosition must be one of: earliest, latest."
  }
}

variable "FunctionAppName" {
  description = "Optional: Custom name for the Azure Function. If not provided, a name will be auto-generated."
  type        = string
  default     = ""
}

variable "NewlinePattern" {
  description = "Optional: Regex pattern to split multi-line text logs into separate entries. Example: '\\n' to split on newlines."
  type        = string
  default     = ""
}

variable "BlockingPattern" {
  description = "Optional: Regex pattern to filter/block logs. Logs matching this pattern will not be sent to Coralogix. Example: '\\[DEBUG\\]'"
  type        = string
  default     = ""
}

variable "CoralogixApplicationSelector" {
  description = "Optional: Dynamic application name selector. Supports template syntax '{{ $.field }}' for JSON logs or regex '/pattern/' for plain text. Falls back to CoralogixApplication when selector doesn't match."
  type        = string
  default     = ""
}

variable "CoralogixSubsystemSelector" {
  description = "Optional: Dynamic subsystem name selector. Supports template syntax '{{ $.field }}' for JSON logs or regex '/pattern/' for plain text. Falls back to CoralogixSubsystem when selector doesn't match."
  type        = string
  default     = ""
}

variable "IncludeMetadata" {
  description = "Optional: When true, attaches additional OTel attributes to each log record: threadId, message.index, azure.subscription_id, azure.resource_group, and azure.provider. function.name is always included. Default: false."
  type        = bool
  default     = false
}

variable "OtelLogLevel" {
  description = "Optional: Level of OpenTelemetry diagnostic messages written to the function logs: none, error, warn, info, debug or verbose. The default, warn, includes warnings for records that Coralogix rejects in a partial-success response. Failed exports are always logged as errors."
  type        = string
  default     = "warn"
  validation {
    condition     = contains(["none", "error", "warn", "info", "debug", "verbose"], var.OtelLogLevel)
    error_message = "OtelLogLevel must be one of: none, error, warn, info, debug, verbose."
  }
}

variable "MaxInFlightExports" {
  description = "Optional: Maximum number of export requests to Coralogix in flight at once, per Node worker process. The default (64) keeps memory within the Consumption plan limit; raise it only with enough memory (e.g. Premium) and after load testing."
  type        = number
  default     = 64
  validation {
    condition     = var.MaxInFlightExports == floor(var.MaxInFlightExports) && var.MaxInFlightExports >= 1 && var.MaxInFlightExports <= 1024
    error_message = "MaxInFlightExports must be a whole number from 1 to 1024."
  }
}
