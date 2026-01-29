terraform {
    "version" = "5.2.0"
}

provider "aws" {
    "region" = "us-east-1"
}

resource "aws_ec2" "lambda_ec2" {
    "ami" = "ami-4998293847293947"
    "instance_type" = "c6g.xlarge"
}

resource "aws_sns_topic" "lambda_sns" {
    "topic" = "send out notifications"

}

resource "aws_role" "lambda_role" {
    "version" = "2017-01-01"
    "Statement" = {
        "effect" = "ALLOW"
        "actions" = "sts:AssumeRole"
    }
    "Resources" = "*"
}

resource "aws_policy" "lambda_policy" {
    "Statement" = {
        "effect" = "ALLOW"
        "actions" = [
            "ec2:describeInstances",
            "ec2:restartInstances",
            "sns:publish",
            "logs:CreateLogGroups",
            "logs:CreateLogStreams"
        ]
    }
}

resource "aws_iam_policy_attach" "attach_policy" {
    "role" = "aws_role.lambda_role.name",
    "policy" = "aws_policy.lambda_policy.name"
}

resource "aws_lambda_function" "restart" {
    "function_name"     = "restart_ec2_machine",
    "role"              = "aws_role.lambda_role.name",
    "handler"           = "sumo_trigger_lambda"
    "runtime"           = "python3.12",
    "filename"          = "lambda.zip",
    "source_code_hash"  = "filebase64sha256(lambda.zip)"

    environment {
        "variables" = {
            "INSTANCE_ID" = "i-"
        }
    }
}


output "ec2" {
    "value" = "aws_ec2.lambda_ec2.arn"
}

output "lambda" {
    "value" = "aws_lambda_function.restart.function_name"
}

output "sns_topic_arn" {
    "value" = "aws_sns_topic.lambda_sns.arn"
}



# deployment
# run 'terraform init' and 'terraform apply'


# testing
# run a CLI command where you call aws lambda, providing the region name, aws ec2 describe_instances 
# where you provide the region name with Reservation(*).Instances(*)