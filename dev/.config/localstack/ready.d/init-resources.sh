#!/bin/bash
# Localstack init script - idempotently creates S3 buckets, DynamoDB tables, SQS queues, and SNS topics
set -e

echo "=== Creating S3 buckets ===" >&2

__bucket_name=local-bucket-example
awslocal s3 mb s3://$__bucket_name 2>/dev/null || true
awslocal s3api put-bucket-encryption \
    --bucket $__bucket_name \
    --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'


echo "=== Creating DynamoDB tables ===" >&2

__table_name=local-table-example
if awslocal dynamodb describe-table --table-name $__table_name >/dev/null 2>&1; then
    echo "  Table '$__table_name' already exists, skipping creation" >&2
else
    awslocal dynamodb create-table \
        --table-name $__table_name \
        --attribute-definitions AttributeName=id,AttributeType=S \
        --key-schema AttributeName=id,KeyType=HASH \
        --billing-mode PAY_PER_REQUEST

    awslocal dynamodb update-tome-to-live \
        --table-name $__table_name \
        --time-to-live-specification "Enabled=true,AttributeName=ttl"
fi


echo "=== Creating SQS queues ===" >&2

__queue_name=local-queue-example
awslocal sqs create-queue \
    --queue-name $__queue_name \
    --attributes '{"SqsManagedSseEnabled": "true"}' 2>/dev/null || true


echo "=== Creating SNS topic ===" >&2
__topic_name=local-topic-name
awslocal sns create-topic --name $__topic_name 2>/dev/null || true


echo "=== Verifying resources ===" >&2

echo "  S3 buckets:" >&2
awslocal s3 ls

echo "  SQS queues:" >&2
awslocal sqs list-queues

echo "  SNS topics:" >&2
awslocal sns list-topics

echo "  DynamoDB tables:" >&2
awslocal dynamodb list-tables


echo "Localstack init complete" >&2
