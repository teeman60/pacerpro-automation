import boto3
import os


def sumo_trigger_lambda(event, context):
    INSTANCE_ID = os.environ("AWS_INSTANCE_ID")
    SNS_NOTIFICATION_ID = os.environ("SNS_NOTIFICATION_ID")


    ec2_client = boto3.client('ec2')
    sns_client = boto3.client('sns')


    ec2_client.restart_instances(Instance_ids=[INSTANCE_ID])

    sns_message = {
        sumo_event: event,
        action: "Stopping EC2 machines",


    }


    sns_client.publish({
        Topic: "EC2 server restart based on sumo alert trigger",
        message: sns_message,
        id: SNS_NOTIFICATION_ID
    })

    print("SNS notification sent to users")

    return 200




# testing Lambda function:
# A cli command that just queries the AWS API for the presence of the lambda