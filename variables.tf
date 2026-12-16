variable "data_protection_backup_policy_kubernetes_clusters" {
  description = <<EOT
Map of data_protection_backup_policy_kubernetes_clusters, attributes below
Required:
    - backup_repeating_time_intervals
    - name
    - resource_group_name
    - vault_name
    - default_retention_rule (block):
        - life_cycle (required, block):
            - data_store_type (required)
            - duration (required)
Optional:
    - time_zone
    - retention_rule (block):
        - criteria (required, block):
            - absolute_criteria (optional)
            - days_of_week (optional)
            - months_of_year (optional)
            - scheduled_backup_times (optional)
            - weeks_of_month (optional)
        - life_cycle (required, block):
            - data_store_type (required)
            - duration (required)
        - name (required)
        - priority (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
EOT

  type = map(object({
    backup_repeating_time_intervals = list(string)
    name                            = string
    resource_group_name             = string
    vault_name                      = string
    time_zone                       = optional(string)
    default_retention_rule = object({
      life_cycle = list(object({
        data_store_type = string
        duration        = string
      }))
    })
    retention_rule = optional(list(object({
      criteria = object({
        absolute_criteria      = optional(string)
        days_of_week           = optional(set(string))
        months_of_year         = optional(set(string))
        scheduled_backup_times = optional(set(string))
        weeks_of_month         = optional(set(string))
      })
      life_cycle = list(object({
        data_store_type = string
        duration        = string
      }))
      name     = string
      priority = number
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_kubernetes_clusters : (
        length(v.default_retention_rule.life_cycle) >= 1
      )
    ])
    error_message = "Each life_cycle list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_kubernetes_clusters : (
        v.retention_rule == null || alltrue([for item in v.retention_rule : (length(item.life_cycle) >= 1)])
      )
    ])
    error_message = "Each life_cycle list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_kubernetes_clusters : (
        can(regex("^[-a-zA-Z0-9]{3,150}$", v.name))
      )
    ])
    error_message = "DataProtection BackupPolicy name must be 3 - 150 characters long, contain only letters, numbers and hyphens."
  }
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_kubernetes_clusters : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_kubernetes_clusters : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_kubernetes_clusters : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_kubernetes_clusters : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_kubernetes_clusters : (
        alltrue([for item in v.default_retention_rule.life_cycle : (contains(["OperationalStore"], item.data_store_type))])
      )
    ])
    error_message = "must be one of: \"OperationalStore\""
  }
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_kubernetes_clusters : (
        v.retention_rule == null || alltrue([for item in v.retention_rule : (item.criteria.absolute_criteria == null || (contains(["AllBackup", "FirstOfDay", "FirstOfMonth", "FirstOfWeek", "FirstOfYear"], item.criteria.absolute_criteria)))])
      )
    ])
    error_message = "must be one of: \"AllBackup\", \"FirstOfDay\", \"FirstOfMonth\", \"FirstOfWeek\", \"FirstOfYear\""
  }
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_kubernetes_clusters : (
        v.retention_rule == null || alltrue([for item in v.retention_rule : (item.criteria.weeks_of_month == null || (alltrue([for x in item.criteria.weeks_of_month : contains(["First", "Fourth", "Last", "Second", "Third"], x)])))])
      )
    ])
    error_message = "must be one of: \"First\", \"Fourth\", \"Last\", \"Second\", \"Third\""
  }
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_kubernetes_clusters : (
        v.retention_rule == null || alltrue([for item in v.retention_rule : (alltrue([for item in item.life_cycle : (contains(["OperationalStore"], item.data_store_type))]))])
      )
    ])
    error_message = "must be one of: \"OperationalStore\""
  }
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_kubernetes_clusters : (
        v.time_zone == null || (length(v.time_zone) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 7 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

