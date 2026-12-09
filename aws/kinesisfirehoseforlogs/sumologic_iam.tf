# *************** IAM role that Sumo Logic assumes to read the failed logs (S3 auto replay) *************** #
# 1. Role that trusts the Sumo Logic AWS account, with the external id <deployment>:<organization id>.
# 2. Read-only policy on the bucket that holds the failed logs.
# 3. Attach the policy to the role.
# Created only when enable_s3_auto_replay is true and iam_details.create_iam_role is true.

resource "aws_iam_role" "sumologic_replay_role" {
  for_each = toset(local.create_replay_iam_role ? ["sumologic_replay_role"] : [])

  name = "SumoLogic-Terraform-KinesisFirehoseLogs-Replay-${random_string.aws_random.id}"
  path = "/"

  lifecycle {
    precondition {
      condition     = var.sumologic_organization_id != ""
      error_message = "sumologic_organization_id is required when enable_s3_auto_replay is true and the IAM role is created by this module."
    }
  }

  assume_role_policy = templatefile("${path.module}/templates/sumologic_assume_role.tmpl", {
    SUMO_LOGIC_ACCOUNT_ID = local.sumo_account_ids[data.aws_partition.current.partition]
    ENVIRONMENT           = data.sumologic_caller_identity.current.environment
    SUMO_LOGIC_ORG_ID     = var.sumologic_organization_id
    AWS_PARTITION         = data.aws_partition.current.partition
  })
  tags = var.aws_resource_tags
}

resource "aws_iam_policy" "sumologic_replay_policy" {
  for_each = toset(local.create_replay_iam_role ? ["sumologic_replay_policy"] : [])

  name = "SumoLogicKinesisFirehoseLogsReplay-${random_string.aws_random.id}"
  policy = templatefile("${path.module}/templates/sumologic_source_policy.tmpl", {
    BUCKET_NAME   = local.bucket_name
    AWS_PARTITION = data.aws_partition.current.partition
  })
  tags = var.aws_resource_tags
}

resource "aws_iam_role_policy_attachment" "sumologic_replay_policy_attach" {
  for_each = toset(local.create_replay_iam_role ? ["sumologic_replay_policy_attach"] : [])

  role       = aws_iam_role.sumologic_replay_role["sumologic_replay_role"].name
  policy_arn = aws_iam_policy.sumologic_replay_policy["sumologic_replay_policy"].arn
}

# A new IAM role can take a short time to become available. Sumo Logic checks that it can assume the role when the
# source is created, so wait before creating the source (only needed when this module creates the role).
resource "time_sleep" "wait_for_iam_role" {
  for_each = toset(local.create_replay_iam_role ? ["wait_for_iam_role"] : [])

  depends_on      = [aws_iam_role_policy_attachment.sumologic_replay_policy_attach]
  create_duration = "${var.wait_for_seconds}s"
}
