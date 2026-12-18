variable "create_bucket" {
  type        = bool
  description = "Provide \"true\" if you would like to create AWS S3 bucket to store logs. Provide \"bucket_details\" if set to \"false\"."
  default     = true
}

variable "bucket_details" {
  type = object({
    bucket_name          = string
    force_destroy_bucket = bool
  })
  description = "Provide details for the AWS S3 bucket. If not provided, existing will be used."
  default = {
    bucket_name          = "sumologic-kinesis-firehose-logs-random-id"
    force_destroy_bucket = true
  }
}

variable "create_collector" {
  type        = bool
  description = "Provide \"true\" if you would like to create the Sumo Logic Collector."
}

variable "collector_details" {
  type = object({
    collector_name = string
    description    = string
    fields         = map(string)
  })
  description = "Provide details for the Sumo Logic collector. If not provided, then defaults will be used."
  default = {
    collector_name = "SumoLogic Kinesis Firehose for Logs Collector <Random ID>"
    description    = "This collector is created using Sumo Logic terraform AWS Kinesis Firehose for logs module to collect AWS cloudwatch logs."
    fields         = {}
  }
}

variable "source_details" {
  type = object({
    source_name     = string
    source_category = string
    collector_id    = string
    description     = string
    fields          = map(string)
  })
  description = "Provide details for the Sumo Logic Kinesis Firehose for Logs source. If not provided, then defaults will be used."
  default = {
    source_name     = "Kinesis Firehose for Logs Source"
    source_category = "Labs/aws/cloudwatch/logs"
    description     = "This source is created using Sumo Logic terraform AWS Kinesis Firehose for logs module to collect AWS Cloudwatch logs."
    collector_id    = ""
    fields          = {}
  }
}

variable "app_semantic_version" {
  type        = string
  description = "Terraform Provide the version of 'loggroup-auto-enable'."
  default     = "1.0.15"
}

variable "auto_enable_logs_subscription" {
  type        = string
  description = <<EOT
				New - Automatically subscribes new log groups to send logs to Sumo Logic.
				Existing - Automatically subscribes existing log groups to send logs to Sumo Logic.
				Both - Automatically subscribes new and existing log groups.
				None - Skips Automatic subscription.
		  EOT
  validation {
    condition = contains([
      "New",
      "Existing",
      "Both",
    "None", ], var.auto_enable_logs_subscription)
    error_message = "The value must be one of New, Existing, Both and None."
  }
  default = "Both"
}

variable "auto_enable_logs_subscription_options" {
  type = object({
    filter      = string
    tags_filter = string
  })

  description = <<EOT
		filter - Enter regex for matching logGroups. Regex will check for the name.
        tags_filter - Enter comma separated key value pairs for filtering logGroups using tags. Ex KeyName1=string,KeyName2=string. This is optional leave it blank if tag based filtering is not needed.
        Visit https://help.sumologic.com/docs/send-data/collect-from-other-data-sources/autosubscribe-arn-destination/#configuringparameters
	EOT

  default = {
    filter      = "apigateway|lambda|rds"
    tags_filter = null
  }
}

variable "aws_resource_tags" {
  description = "Map of tags to apply to all AWS resources provisioned through the Module"
  type        = map(string)
  default     = {}
}

variable "aws_cli_profile" {
  description = "AWS profile to use for Lambda invocation. If empty, uses the default credential chain."
  type        = string
  default     = ""
}


variable "sumologic_organization_id" {
  type        = string
  description = "Appears on the Account Overview page that displays information about your Sumo Logic organization. Used for the IAM role that Sumo Logic assumes to read the failed logs (S3 auto replay). Required when enable_s3_auto_replay is true."
  default     = ""

  validation {
    condition     = var.sumologic_organization_id == "" || can(regex("\\w+", var.sumologic_organization_id))
    error_message = "The organization ID must contain valid characters."
  }
}

variable "enable_s3_auto_replay" {
  type        = bool
  description = <<EOT
    Provide "true" to configure S3 auto replay on the Sumo Logic Kinesis Firehose for Logs source.
    Amazon Kinesis Data Firehose writes the logs that it fails to deliver to Sumo Logic into the S3 bucket (under http-endpoint-failed/).
    With this option on, Sumo Logic reads them from the bucket and ingests them, using an IAM role that it assumes.
    Failed objects are not deleted from the bucket after they are ingested.
  EOT
  default     = true
}

variable "iam_details" {
  type = object({
    create_iam_role = bool
    iam_role_arn    = string
  })
  description = <<EOT
    IAM role that Sumo Logic assumes to read the failed logs from the S3 bucket (used only when enable_s3_auto_replay is true).
    create_iam_role - Provide "true" to create the role. Provide "false" to use an existing role. The role needs s3:GetObject, s3:GetObjectVersion, s3:ListBucket and s3:ListBucketVersions on the bucket, and must trust the Sumo Logic AWS account with the external id <deployment>:<organization id>.
    iam_role_arn - ARN of the existing role. Required when create_iam_role is false.
  EOT
  default = {
    create_iam_role = true
    iam_role_arn    = ""
  }

  validation {
    condition     = var.iam_details.create_iam_role || var.iam_details.iam_role_arn != ""
    error_message = "iam_role_arn is required when create_iam_role is false."
  }
}

variable "scan_interval" {
  type        = number
  description = "How often, in milliseconds, Sumo Logic scans the bucket for failed logs (S3 auto replay). Used only when enable_s3_auto_replay is true."
  default     = 300000
}

variable "wait_for_seconds" {
  type        = number
  description = <<EOT
    wait_for_seconds is used to delay the Sumo Logic source creation when the module creates the IAM role for S3 auto replay.
    Sumo Logic checks that it can assume the role when the source is created, and a new IAM role can take a short time to become available in AWS.
    Default value is 180 seconds. It is not used when enable_s3_auto_replay is false or when an existing IAM role is provided.
  EOT
  default     = 180
}
