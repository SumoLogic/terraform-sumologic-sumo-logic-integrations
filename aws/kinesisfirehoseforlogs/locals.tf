locals {

  aws_account_id = data.aws_caller_identity.current.account_id

  aws_region = data.aws_region.current.region

  # Sumo Logic AWS account ids, by AWS partition. Sumo Logic assumes the IAM role from this account for S3 auto replay.
  sumo_account_ids = {
    aws        = "926226587429" # Commercial AWS account
    aws-us-gov = "926226587429" # GovCloud account
    aws-cn     = "926226587429" # China account
    aws-eusc   = "052162193518" # EU Sovereign account
  }

  # S3 auto replay: the role is created by this module unless an existing one is provided.
  create_replay_iam_role = var.enable_s3_auto_replay && var.iam_details.create_iam_role
  replay_iam_role_arn    = var.enable_s3_auto_replay ? (var.iam_details.create_iam_role ? aws_iam_role.sumologic_replay_role["sumologic_replay_role"].arn : var.iam_details.iam_role_arn) : null

  # create bucket if flag is set to true.
  create_bucket = var.create_bucket

  # bucket name should be dependent of the default value or provided one.
  bucket_name = local.create_bucket && var.bucket_details.bucket_name == "sumologic-kinesis-firehose-logs-random-id" ? "sumologic-kinesis-firehose-logs-${random_string.aws_random.id}" : var.bucket_details.bucket_name

  # Get the default collector name if no collector name is provided.
  collector_name = var.collector_details.collector_name == "SumoLogic Kinesis Firehose for Logs Collector <Random ID>" ? "SumoLogic Kinesis Firehose for Logs Collector ${random_string.aws_random.id}" : var.collector_details.collector_name

  # Auto enable should be called if input is anything other than None.
  auto_enable_logs_subscription = var.auto_enable_logs_subscription != "None" ? true : false

  # Existing
  auto_enable_existing = var.auto_enable_logs_subscription == "Existing" || var.auto_enable_logs_subscription == "Both" ? true : false
}