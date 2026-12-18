output "random_string" {
  value       = random_string.aws_random
  description = "Random String value created."
}

output "aws_s3_bucket" {
  value = local.create_bucket ? {
    for k, v in aws_s3_bucket.s3_bucket : k => {
      id     = v.id
      arn    = v.arn
      bucket = v.bucket
    }
  } : {}
  description = "AWS S3 Bucket name created to Store the Failed data."
}

output "aws_cloudwatch_log_group" {
  value       = aws_cloudwatch_log_group.log_group
  description = "AWS Log group created to attach to delivery stream."
}

output "aws_cloudwatch_log_stream" {
  value       = tomap({ "http_log_stream" = aws_cloudwatch_log_stream.http_log_stream, "s3_log_stream" = aws_cloudwatch_log_stream.s3_log_stream })
  description = "AWS Log stream created to attach to log group."
}

output "aws_iam_role" {
  value = merge(
    { "logs_role" = aws_iam_role.logs_role, "firehose_role" = aws_iam_role.firehose_role },
    # The role that Sumo Logic assumes to read the failed logs (S3 auto replay), when this module creates it.
    local.create_replay_iam_role ? { "replay_role" = aws_iam_role.sumologic_replay_role["sumologic_replay_role"] } : {}
  )
  description = "AWS IAM roles created by this module: the roles to setup kinesis firehose logs and, when S3 auto replay is enabled with create_iam_role, the role that Sumo Logic assumes to read the failed logs."
}

output "sumologic_collector" {
  value       = var.create_collector ? sumologic_collector.collector : {}
  description = "Sumo Logic hosted collector."
}

output "sumologic_source" {
  value       = sumologic_kinesis_log_source.source
  description = "Sumo Logic AWS Kinesis Firehose for Logs source."
}

output "aws_kinesis_firehose_delivery_stream" {
  value       = aws_kinesis_firehose_delivery_stream.logs_delivery_stream
  sensitive   = true
  description = "AWS Kinesis firehose delivery stream to send logs to Sumo Logic."
}