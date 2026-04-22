aws_access_key = ""
aws_secret_key = ""

aws_region    = "ap-southeast-1"
instance_type = "t3.2xlarge"

# 如果使用临时凭证，再补 session token。
# aws_session_token = "xxxxxxxxxxxxxxxxxxxxxxxx"

# 如果希望自动下发安装包，再补 S3 地址；不填则跳过。
# alluxio_bundle_s3_uri = "s3://your-bucket/interview/alluxio-bundle.tgz"
# runai_bundle_s3_uri   = "s3://your-bucket/interview/runai-deps.tgz"
# model_bundle_s3_uri   = "s3://your-bucket/interview/qwen-bootstrap.tgz"