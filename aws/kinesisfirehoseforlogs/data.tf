data "aws_region" "current" {}

data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}


# Used to build the trust policy of the IAM role that Sumo Logic assumes to read the failed logs (S3 auto replay).
data "sumologic_caller_identity" "current" {}
