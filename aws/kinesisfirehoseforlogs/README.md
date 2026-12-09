# SumoLogic-AWS-KinesisFirehoseForLogs

This module is used to create the SumoLogic AWS Kinesis Firehose for Logs source. Features include
- Create an AWS S3 bucket for storing failed logs. Existing bucket can also be used.
- Create AWS resources to setup Kinesis Stream in AWS which includes AWS IAM role, Log Groups, Log Streams, Delivery streams.
- Create Sumo Logic hosted collector. Existing collector can also be used.
- Create Sumo Logic AWS Kinesis Firehose for logs source.
- Configure S3 auto replay on the source (`enable_s3_auto_replay`, on by default), so that Sumo Logic ingests the logs that Kinesis Firehose failed to deliver and stored in the S3 bucket (under `http-endpoint-failed/`). The module creates an IAM role that Sumo Logic assumes to read the bucket, or you can provide an existing role with `iam_details`. The failed objects are not deleted from the bucket after they are ingested.
- Auto enable logs subscription for Existing and New log groups after installing the module.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.7 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.16.2, < 7.0.0 |
| <a name="requirement_random"></a> [random](#requirement\_random) | >= 3.1.0 |
| <a name="requirement_sumologic"></a> [sumologic](#requirement\_sumologic) | >= 3.3.0, < 4.0.0 |
| <a name="requirement_time"></a> [time](#requirement\_time) | >= 0.11.1 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 5.16.2, < 7.0.0 |
| <a name="provider_random"></a> [random](#provider\_random) | >= 3.1.0 |
| <a name="provider_sumologic"></a> [sumologic](#provider\_sumologic) | >= 3.3.0, < 4.0.0 |
| <a name="provider_time"></a> [time](#provider\_time) | >= 0.11.1 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_loggroup_auto_enable_module"></a> [loggroup\_auto\_enable\_module](#module\_loggroup\_auto\_enable\_module) | SumoLogic/sumo-logic-integrations/sumologic//aws/autoenable/modules/loggroup | 3.0.0 |

## Resources

| Name | Type |
|------|------|
| [aws_cloudwatch_log_group.log_group](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_group) | resource |
| [aws_cloudwatch_log_stream.http_log_stream](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_stream) | resource |
| [aws_cloudwatch_log_stream.s3_log_stream](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_stream) | resource |
| [aws_cloudwatch_log_subscription_filter.delivery_stream_subscription](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_subscription_filter) | resource |
| [aws_iam_policy.firehose_delivery_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.firehose_s3_upload_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.logs_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.sumologic_replay_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_role.firehose_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.logs_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.sumologic_replay_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy_attachment.firehose_policy_attach](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.firehose_s3_policy_attach](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.logs_policy_attach](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.sumologic_replay_policy_attach](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_kinesis_firehose_delivery_stream.logs_delivery_stream](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kinesis_firehose_delivery_stream) | resource |
| [aws_s3_bucket.s3_bucket](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_public_access_block.s3_bucket_access_block](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_public_access_block) | resource |
| [random_string.aws_random](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/string) | resource |
| [sumologic_collector.collector](https://registry.terraform.io/providers/SumoLogic/sumologic/latest/docs/resources/collector) | resource |
| [sumologic_kinesis_log_source.source](https://registry.terraform.io/providers/SumoLogic/sumologic/latest/docs/resources/kinesis_log_source) | resource |
| [time_sleep.wait_for_iam_role](https://registry.terraform.io/providers/hashicorp/time/latest/docs/resources/sleep) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/partition) | data source |
| [aws_region.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/region) | data source |
| [sumologic_caller_identity.current](https://registry.terraform.io/providers/SumoLogic/sumologic/latest/docs/data-sources/caller_identity) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_app_semantic_version"></a> [app\_semantic\_version](#input\_app\_semantic\_version) | Terraform Provide the version of 'loggroup-auto-enable'. | `string` | `"1.0.15"` | no |
| <a name="input_auto_enable_logs_subscription"></a> [auto\_enable\_logs\_subscription](#input\_auto\_enable\_logs\_subscription) | New - Automatically subscribes new log groups to send logs to Sumo Logic.<br/>				Existing - Automatically subscribes existing log groups to send logs to Sumo Logic.<br/>				Both - Automatically subscribes new and existing log groups.<br/>				None - Skips Automatic subscription. | `string` | `"Both"` | no |
| <a name="input_auto_enable_logs_subscription_options"></a> [auto\_enable\_logs\_subscription\_options](#input\_auto\_enable\_logs\_subscription\_options) | filter - Enter regex for matching logGroups. Regex will check for the name.<br/>        tags\_filter - Enter comma separated key value pairs for filtering logGroups using tags. Ex KeyName1=string,KeyName2=string. This is optional leave it blank if tag based filtering is not needed.<br/>        Visit https://help.sumologic.com/docs/send-data/collect-from-other-data-sources/autosubscribe-arn-destination/#configuringparameters | <pre>object({<br/>    filter      = string<br/>    tags_filter = string<br/>  })</pre> | <pre>{<br/>  "filter": "apigateway|lambda|rds",<br/>  "tags_filter": null<br/>}</pre> | no |
| <a name="input_aws_cli_profile"></a> [aws\_cli\_profile](#input\_aws\_cli\_profile) | AWS profile to use for Lambda invocation. If empty, uses the default credential chain. | `string` | `""` | no |
| <a name="input_aws_resource_tags"></a> [aws\_resource\_tags](#input\_aws\_resource\_tags) | Map of tags to apply to all AWS resources provisioned through the Module | `map(string)` | `{}` | no |
| <a name="input_bucket_details"></a> [bucket\_details](#input\_bucket\_details) | Provide details for the AWS S3 bucket. If not provided, existing will be used. | <pre>object({<br/>    bucket_name          = string<br/>    force_destroy_bucket = bool<br/>  })</pre> | <pre>{<br/>  "bucket_name": "sumologic-kinesis-firehose-logs-random-id",<br/>  "force_destroy_bucket": true<br/>}</pre> | no |
| <a name="input_collector_details"></a> [collector\_details](#input\_collector\_details) | Provide details for the Sumo Logic collector. If not provided, then defaults will be used. | <pre>object({<br/>    collector_name = string<br/>    description    = string<br/>    fields         = map(string)<br/>  })</pre> | <pre>{<br/>  "collector_name": "SumoLogic Kinesis Firehose for Logs Collector <Random ID>",<br/>  "description": "This collector is created using Sumo Logic terraform AWS Kinesis Firehose for logs module to collect AWS cloudwatch logs.",<br/>  "fields": {}<br/>}</pre> | no |
| <a name="input_create_bucket"></a> [create\_bucket](#input\_create\_bucket) | Provide "true" if you would like to create AWS S3 bucket to store logs. Provide "bucket\_details" if set to "false". | `bool` | `true` | no |
| <a name="input_create_collector"></a> [create\_collector](#input\_create\_collector) | Provide "true" if you would like to create the Sumo Logic Collector. | `bool` | n/a | yes |
| <a name="input_enable_s3_auto_replay"></a> [enable\_s3\_auto\_replay](#input\_enable\_s3\_auto\_replay) | Provide "true" to configure S3 auto replay on the Sumo Logic Kinesis Firehose for Logs source.<br/>    Amazon Kinesis Data Firehose writes the logs that it fails to deliver to Sumo Logic into the S3 bucket (under http-endpoint-failed/).<br/>    With this option on, Sumo Logic reads them from the bucket and ingests them, using an IAM role that it assumes.<br/>    Failed objects are not deleted from the bucket after they are ingested. | `bool` | `true` | no |
| <a name="input_iam_details"></a> [iam\_details](#input\_iam\_details) | IAM role that Sumo Logic assumes to read the failed logs from the S3 bucket (used only when enable\_s3\_auto\_replay is true).<br/>    create\_iam\_role - Provide "true" to create the role. Provide "false" to use an existing role. The role needs s3:GetObject, s3:GetObjectVersion, s3:ListBucket and s3:ListBucketVersions on the bucket, and must trust the Sumo Logic AWS account with the external id <deployment>:<organization id>.<br/>    iam\_role\_arn - ARN of the existing role. Required when create\_iam\_role is false. | <pre>object({<br/>    create_iam_role = bool<br/>    iam_role_arn    = string<br/>  })</pre> | <pre>{<br/>  "create_iam_role": true,<br/>  "iam_role_arn": ""<br/>}</pre> | no |
| <a name="input_scan_interval"></a> [scan\_interval](#input\_scan\_interval) | How often, in milliseconds, Sumo Logic scans the bucket for failed logs (S3 auto replay). Used only when enable\_s3\_auto\_replay is true. | `number` | `300000` | no |
| <a name="input_source_details"></a> [source\_details](#input\_source\_details) | Provide details for the Sumo Logic Kinesis Firehose for Logs source. If not provided, then defaults will be used. | <pre>object({<br/>    source_name     = string<br/>    source_category = string<br/>    collector_id    = string<br/>    description     = string<br/>    fields          = map(string)<br/>  })</pre> | <pre>{<br/>  "collector_id": "",<br/>  "description": "This source is created using Sumo Logic terraform AWS Kinesis Firehose for logs module to collect AWS Cloudwatch logs.",<br/>  "fields": {},<br/>  "source_category": "Labs/aws/cloudwatch/logs",<br/>  "source_name": "Kinesis Firehose for Logs Source"<br/>}</pre> | no |
| <a name="input_sumologic_organization_id"></a> [sumologic\_organization\_id](#input\_sumologic\_organization\_id) | Appears on the Account Overview page that displays information about your Sumo Logic organization. Used for the IAM role that Sumo Logic assumes to read the failed logs (S3 auto replay). Required when enable\_s3\_auto\_replay is true. | `string` | `""` | no |
| <a name="input_wait_for_seconds"></a> [wait\_for\_seconds](#input\_wait\_for\_seconds) | wait\_for\_seconds is used to delay the Sumo Logic source creation when the module creates the IAM role for S3 auto replay.<br/>    Sumo Logic checks that it can assume the role when the source is created, and a new IAM role can take a short time to become available in AWS.<br/>    Default value is 180 seconds. It is not used when enable\_s3\_auto\_replay is false or when an existing IAM role is provided. | `number` | `180` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_aws_cloudwatch_log_group"></a> [aws\_cloudwatch\_log\_group](#output\_aws\_cloudwatch\_log\_group) | AWS Log group created to attach to delivery stream. |
| <a name="output_aws_cloudwatch_log_stream"></a> [aws\_cloudwatch\_log\_stream](#output\_aws\_cloudwatch\_log\_stream) | AWS Log stream created to attach to log group. |
| <a name="output_aws_iam_role"></a> [aws\_iam\_role](#output\_aws\_iam\_role) | AWS IAM roles created by this module: the roles to setup kinesis firehose logs and, when S3 auto replay is enabled with create\_iam\_role, the role that Sumo Logic assumes to read the failed logs. |
| <a name="output_aws_kinesis_firehose_delivery_stream"></a> [aws\_kinesis\_firehose\_delivery\_stream](#output\_aws\_kinesis\_firehose\_delivery\_stream) | AWS Kinesis firehose delivery stream to send logs to Sumo Logic. |
| <a name="output_aws_s3_bucket"></a> [aws\_s3\_bucket](#output\_aws\_s3\_bucket) | AWS S3 Bucket name created to Store the Failed data. |
| <a name="output_random_string"></a> [random\_string](#output\_random\_string) | Random String value created. |
| <a name="output_sumologic_collector"></a> [sumologic\_collector](#output\_sumologic\_collector) | Sumo Logic hosted collector. |
| <a name="output_sumologic_source"></a> [sumologic\_source](#output\_sumologic\_source) | Sumo Logic AWS Kinesis Firehose for Logs source. |
