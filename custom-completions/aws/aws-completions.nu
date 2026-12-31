# Completions for the AWS CLI v2 (`aws`), in the completion language.
#
# - Services and operations come from `aws_completer` (shipped with the CLI), with descriptions
#   for the common ones; the operations most used have their parameters declared below.
# - Everything not declared here (the parameters of other operations, ...) is handed to
#   `aws_completer` by `@complete aws-completer` on every extern; it stays silent when
#   aws_completer is not installed.
# - Profiles and SSO sessions are read from ~/.aws/config and ~/.aws/credentials (or
#   $env.AWS_CONFIG_FILE / $env.AWS_SHARED_CREDENTIALS_FILE).
# - Remote resources (buckets, s3 keys, instances, functions, clusters, ...) are listed with the
#   `--profile`, `--region` and `--endpoint-url` written on the line, wherever they are written:
#   `aws --profile prod s3 ls s3://⌶` lists prod's buckets. Those calls never prompt (stdin is
#   empty, no pager, no auto-prompt), time out quickly, and are kept for a minute or less.
# - The global options may follow any subcommand, as the CLI reads them anywhere.
#
# Load with `use aws-completions.nu *`.

# Output formats (`--output`).
const AWS_OUTPUTS = [[value description];
    [json "JSON (the default)"]
    [yaml "YAML"]
    [yaml-stream "YAML, streamed as the pages arrive"]
    [text "Tab-separated text"]
    [table "Tables drawn with box characters"]
    [off "No output"]
]

# `--color` values.
const AWS_COLORS = {
    auto: "Color when writing to a terminal"
    on: "Always color"
    off: "Never color"
}

# `--cli-binary-format` values.
const AWS_BINARY_FORMATS = [[value description];
    [base64 "Blob parameters are base64 (the v2 default)"]
    [raw-in-base64-out "Blob parameters are raw bytes; blob output stays base64 (v1 behaviour)"]
]

# `--cli-error-format` values.
const AWS_ERROR_FORMATS = {
    enhanced: "Errors with their details (the default)"
    legacy: "One line, as earlier versions print"
    json: "JSON"
    yaml: "YAML"
    text: "Tab-separated text"
    table: "Tables drawn with box characters"
}

# Regions (`--region`), with where they are.
const AWS_REGIONS = [[value description];
    [us-east-1 "US East (N. Virginia)"]
    [us-east-2 "US East (Ohio)"]
    [us-west-1 "US West (N. California)"]
    [us-west-2 "US West (Oregon)"]
    [af-south-1 "Africa (Cape Town)"]
    [ap-east-1 "Asia Pacific (Hong Kong)"]
    [ap-east-2 "Asia Pacific (Taipei)"]
    [ap-south-1 "Asia Pacific (Mumbai)"]
    [ap-south-2 "Asia Pacific (Hyderabad)"]
    [ap-southeast-1 "Asia Pacific (Singapore)"]
    [ap-southeast-2 "Asia Pacific (Sydney)"]
    [ap-southeast-3 "Asia Pacific (Jakarta)"]
    [ap-southeast-4 "Asia Pacific (Melbourne)"]
    [ap-southeast-5 "Asia Pacific (Malaysia)"]
    [ap-southeast-6 "Asia Pacific (New Zealand)"]
    [ap-southeast-7 "Asia Pacific (Thailand)"]
    [ap-northeast-1 "Asia Pacific (Tokyo)"]
    [ap-northeast-2 "Asia Pacific (Seoul)"]
    [ap-northeast-3 "Asia Pacific (Osaka)"]
    [ca-central-1 "Canada (Central)"]
    [ca-west-1 "Canada West (Calgary)"]
    [eu-central-1 "Europe (Frankfurt)"]
    [eu-central-2 "Europe (Zurich)"]
    [eu-west-1 "Europe (Ireland)"]
    [eu-west-2 "Europe (London)"]
    [eu-west-3 "Europe (Paris)"]
    [eu-south-1 "Europe (Milan)"]
    [eu-south-2 "Europe (Spain)"]
    [eu-north-1 "Europe (Stockholm)"]
    [il-central-1 "Israel (Tel Aviv)"]
    [me-south-1 "Middle East (Bahrain)"]
    [me-central-1 "Middle East (UAE)"]
    [mx-central-1 "Mexico (Central)"]
    [sa-east-1 "South America (São Paulo)"]
    [us-gov-east-1 "AWS GovCloud (US-East)"]
    [us-gov-west-1 "AWS GovCloud (US-West)"]
    [cn-north-1 "China (Beijing)"]
    [cn-northwest-1 "China (Ningxia)"]
    [eusc-de-east-1 "AWS European Sovereign Cloud (Germany)"]
    [us-iso-east-1 "AWS ISO East"]
    [us-iso-west-1 "AWS ISO West"]
    [us-isob-east-1 "AWS ISOB East"]
    [eu-isoe-west-1 "AWS ISOE West"]
]

# Services, with what they are; the rest of the services aws_completer lists are offered too.
const AWS_SERVICES = [[service description];
    [accessanalyzer "IAM Access Analyzer"]
    [acm "Certificate Manager"]
    [apigateway "API Gateway (REST APIs)"]
    [apigatewayv2 "API Gateway (HTTP and WebSocket APIs)"]
    [appsync "AppSync (GraphQL)"]
    [athena "Athena (SQL over S3)"]
    [autoscaling "EC2 Auto Scaling"]
    [backup "AWS Backup"]
    [batch "AWS Batch"]
    [bedrock "Bedrock (foundation models)"]
    [bedrock-runtime "Bedrock model invocation"]
    [ce "Cost Explorer"]
    [cloudformation "CloudFormation (infrastructure as code)"]
    [cloudfront "CloudFront (CDN)"]
    [cloudtrail "CloudTrail (API audit logs)"]
    [cloudwatch "CloudWatch metrics and alarms"]
    [codebuild "CodeBuild"]
    [codecommit "CodeCommit"]
    [codepipeline "CodePipeline"]
    [cognito-idp "Cognito user pools"]
    [configure "Configure credentials and settings"]
    [dynamodb "DynamoDB"]
    [ebs "EBS direct APIs"]
    [ec2 "Elastic Compute Cloud"]
    [ecr "Elastic Container Registry"]
    [ecr-public "ECR Public"]
    [ecs "Elastic Container Service"]
    [efs "Elastic File System"]
    [eks "Elastic Kubernetes Service"]
    [elasticache "ElastiCache"]
    [elbv2 "Elastic Load Balancing (ALB/NLB)"]
    [emr "EMR"]
    [events "EventBridge"]
    [firehose "Data Firehose"]
    [glue "Glue"]
    [guardduty "GuardDuty"]
    [help "Show help for the CLI or a topic"]
    [history "Commands run before, when cli_history is on"]
    [iam "Identity and Access Management"]
    [kinesis "Kinesis Data Streams"]
    [kms "Key Management Service"]
    [lambda "Lambda"]
    [lightsail "Lightsail"]
    [login "Sign in with console credentials"]
    [logout "Clear the credentials of aws login"]
    [logs "CloudWatch Logs"]
    [organizations "Organizations"]
    [rds "Relational Database Service"]
    [redshift "Redshift"]
    [route53 "Route 53 (DNS)"]
    [s3 "S3: copy, sync and list objects"]
    [s3api "S3 API operations"]
    [secretsmanager "Secrets Manager"]
    [ses "Simple Email Service"]
    [sesv2 "Simple Email Service v2"]
    [signup "Create an AWS account and sign in to it"]
    [sns "Simple Notification Service"]
    [sqs "Simple Queue Service"]
    [ssm "Systems Manager"]
    [sso "IAM Identity Center sign-in"]
    [sso-oidc "IAM Identity Center OIDC"]
    [stepfunctions "Step Functions"]
    [sts "Security Token Service"]
    [wafv2 "WAF"]
]

# Operations of the common services, with what they do.
const AWS_OPERATIONS = [[service operation description];
    [s3 ls "List buckets or objects"]
    [s3 cp "Copy files to, from or within S3"]
    [s3 mv "Move files to, from or within S3"]
    [s3 rm "Delete objects"]
    [s3 sync "Sync directories and prefixes"]
    [s3 mb "Make a bucket"]
    [s3 rb "Remove a bucket"]
    [s3 presign "Generate a pre-signed URL"]
    [s3 website "Configure a bucket as a website"]
    [configure list "Show the configuration of the profile"]
    [configure get "Print a configuration value"]
    [configure set "Set a configuration value"]
    [configure list-profiles "List the profiles"]
    [configure sso "Configure an IAM Identity Center profile"]
    [configure sso-session "Configure an IAM Identity Center session"]
    [configure export-credentials "Export the resolved credentials"]
    [configure import "Import credentials from a CSV file"]
    [configure add-model "Add a service model"]
    [configure mfa-login "Get temporary credentials with an MFA code"]
    [configure agent-toolkit "Set up AI coding agents with AWS skills"]
    [sso login "Sign in to IAM Identity Center"]
    [sso logout "Sign out of every IAM Identity Center session"]
    [sso list-accounts "Accounts you can use"]
    [sso list-account-roles "Roles you can use in an account"]
    [sso get-role-credentials "Credentials for a role"]
    [sts get-caller-identity "Who am I"]
    [sts assume-role "Assume an IAM role"]
    [sts get-session-token "Temporary credentials for the user"]
    [sts assume-role-with-web-identity "Assume a role with an OIDC token"]
    [sts decode-authorization-message "Decode an access-denied message"]
    [sts get-access-key-info "Account of an access key"]
    [iam list-users "List users"]
    [iam get-user "Show a user"]
    [iam create-user "Create a user"]
    [iam delete-user "Delete a user"]
    [iam list-roles "List roles"]
    [iam get-role "Show a role"]
    [iam create-role "Create a role"]
    [iam delete-role "Delete a role"]
    [iam list-policies "List policies"]
    [iam get-policy "Show a policy"]
    [iam create-policy "Create a policy"]
    [iam attach-role-policy "Attach a managed policy to a role"]
    [iam detach-role-policy "Detach a managed policy from a role"]
    [iam attach-user-policy "Attach a managed policy to a user"]
    [iam list-attached-role-policies "Managed policies on a role"]
    [iam put-role-policy "Add an inline policy to a role"]
    [iam list-groups "List groups"]
    [iam add-user-to-group "Add a user to a group"]
    [iam create-access-key "Create an access key"]
    [iam list-access-keys "List access keys"]
    [iam delete-access-key "Delete an access key"]
    [iam list-mfa-devices "List MFA devices"]
    [iam get-account-summary "Account usage and quotas"]
    [iam simulate-principal-policy "Simulate a principal's policies"]
    [iam list-instance-profiles "List instance profiles"]
    [ec2 describe-instances "Show instances"]
    [ec2 run-instances "Launch instances"]
    [ec2 start-instances "Start stopped instances"]
    [ec2 stop-instances "Stop running instances"]
    [ec2 reboot-instances "Reboot instances"]
    [ec2 terminate-instances "Terminate instances"]
    [ec2 describe-images "Show AMIs"]
    [ec2 create-image "Create an AMI"]
    [ec2 describe-security-groups "Show security groups"]
    [ec2 authorize-security-group-ingress "Add an inbound rule"]
    [ec2 revoke-security-group-ingress "Remove an inbound rule"]
    [ec2 describe-vpcs "Show VPCs"]
    [ec2 describe-subnets "Show subnets"]
    [ec2 describe-volumes "Show EBS volumes"]
    [ec2 create-volume "Create an EBS volume"]
    [ec2 attach-volume "Attach a volume"]
    [ec2 create-snapshot "Snapshot a volume"]
    [ec2 describe-key-pairs "Show key pairs"]
    [ec2 create-key-pair "Create a key pair"]
    [ec2 describe-regions "List regions"]
    [ec2 describe-availability-zones "List availability zones"]
    [ec2 allocate-address "Allocate an Elastic IP"]
    [ec2 associate-address "Associate an Elastic IP"]
    [ec2 create-tags "Tag resources"]
    [ec2 get-console-output "Console output of an instance"]
    [ec2 describe-instance-types "Show instance types"]
    [lambda list-functions "List functions"]
    [lambda get-function "Show a function"]
    [lambda invoke "Invoke a function"]
    [lambda create-function "Create a function"]
    [lambda update-function-code "Deploy new code"]
    [lambda update-function-configuration "Change a function's settings"]
    [lambda delete-function "Delete a function"]
    [lambda publish-version "Publish a version"]
    [lambda create-alias "Create an alias"]
    [lambda list-aliases "List aliases"]
    [lambda add-permission "Grant an invoke permission"]
    [lambda get-policy "Show the resource policy"]
    [lambda list-event-source-mappings "List event sources"]
    [lambda create-function-url-config "Create a function URL"]
    [lambda put-function-concurrency "Reserve concurrency"]
    [lambda list-layers "List layers"]
    [logs tail "Tail a log group"]
    [logs describe-log-groups "List log groups"]
    [logs describe-log-streams "List log streams"]
    [logs filter-log-events "Search log events"]
    [logs get-log-events "Read a log stream"]
    [logs create-log-group "Create a log group"]
    [logs delete-log-group "Delete a log group"]
    [logs put-retention-policy "Set the retention of a log group"]
    [logs start-query "Start a Logs Insights query"]
    [logs get-query-results "Results of a Logs Insights query"]
    [logs start-live-tail "Start a live tail session"]
    [eks update-kubeconfig "Configure kubectl for a cluster"]
    [eks list-clusters "List clusters"]
    [eks describe-cluster "Show a cluster"]
    [eks create-cluster "Create a cluster"]
    [eks delete-cluster "Delete a cluster"]
    [eks list-nodegroups "List node groups"]
    [eks describe-nodegroup "Show a node group"]
    [eks create-nodegroup "Create a node group"]
    [eks update-nodegroup-config "Scale a node group"]
    [eks list-addons "List add-ons"]
    [eks get-token "Get a token for kubectl"]
    [eks list-access-entries "List access entries"]
    [ecs list-clusters "List clusters"]
    [ecs describe-clusters "Show clusters"]
    [ecs list-services "List services"]
    [ecs describe-services "Show services"]
    [ecs update-service "Update a service"]
    [ecs create-service "Create a service"]
    [ecs delete-service "Delete a service"]
    [ecs list-tasks "List tasks"]
    [ecs describe-tasks "Show tasks"]
    [ecs run-task "Run a task"]
    [ecs stop-task "Stop a task"]
    [ecs execute-command "Run a command in a container"]
    [ecs register-task-definition "Register a task definition"]
    [ecs list-task-definitions "List task definitions"]
    [ecs describe-task-definition "Show a task definition"]
    [ssm start-session "Open a Session Manager session"]
    [ssm get-parameter "Read a parameter"]
    [ssm get-parameters "Read parameters"]
    [ssm get-parameters-by-path "Read a parameter hierarchy"]
    [ssm put-parameter "Write a parameter"]
    [ssm delete-parameter "Delete a parameter"]
    [ssm describe-parameters "List parameters"]
    [ssm send-command "Run a command on instances"]
    [ssm get-command-invocation "Result of a command"]
    [ssm describe-instance-information "List managed instances"]
    [ssm terminate-session "End a session"]
    [dynamodb list-tables "List tables"]
    [dynamodb describe-table "Show a table"]
    [dynamodb create-table "Create a table"]
    [dynamodb delete-table "Delete a table"]
    [dynamodb scan "Read every item"]
    [dynamodb query "Read items by key"]
    [dynamodb get-item "Read an item"]
    [dynamodb put-item "Write an item"]
    [dynamodb update-item "Update an item"]
    [dynamodb delete-item "Delete an item"]
    [dynamodb batch-write-item "Write or delete items in batches"]
    [dynamodb update-table "Change a table's settings"]
    [dynamodb describe-time-to-live "Show the TTL settings"]
    [cloudformation deploy "Deploy a template (create or update a stack)"]
    [cloudformation package "Upload local artifacts and rewrite the template"]
    [cloudformation describe-stacks "Show stacks"]
    [cloudformation list-stacks "List stacks"]
    [cloudformation create-stack "Create a stack"]
    [cloudformation update-stack "Update a stack"]
    [cloudformation delete-stack "Delete a stack"]
    [cloudformation describe-stack-events "Show a stack's events"]
    [cloudformation validate-template "Validate a template"]
    [cloudformation wait "Wait for a stack state"]
    [cloudformation create-change-set "Create a change set"]
    [cloudformation execute-change-set "Execute a change set"]
    [secretsmanager get-secret-value "Read the value of a secret"]
    [secretsmanager list-secrets "List secrets"]
    [secretsmanager describe-secret "Show a secret"]
    [secretsmanager create-secret "Create a secret"]
    [secretsmanager put-secret-value "Store a new secret value"]
    [secretsmanager update-secret "Update a secret"]
    [secretsmanager delete-secret "Delete a secret"]
    [secretsmanager restore-secret "Cancel a scheduled deletion"]
    [secretsmanager rotate-secret "Rotate a secret"]
    [ecr get-login-password "Print a token for docker login"]
    [ecr describe-repositories "Show repositories"]
    [ecr create-repository "Create a repository"]
    [ecr delete-repository "Delete a repository"]
    [ecr list-images "List images"]
    [ecr describe-images "Show images"]
    [ecr batch-delete-image "Delete images"]
    [ecr put-lifecycle-policy "Set a lifecycle policy"]
    [sqs list-queues "List queues"]
    [sqs get-queue-url "URL of a queue"]
    [sqs send-message "Send a message"]
    [sqs receive-message "Receive messages"]
    [sqs delete-message "Delete a message"]
    [sqs purge-queue "Delete every message"]
    [sqs create-queue "Create a queue"]
    [sqs delete-queue "Delete a queue"]
    [sqs get-queue-attributes "Show a queue's attributes"]
    [sns list-topics "List topics"]
    [sns publish "Publish a message"]
    [sns create-topic "Create a topic"]
    [sns delete-topic "Delete a topic"]
    [sns subscribe "Subscribe an endpoint"]
    [sns unsubscribe "Delete a subscription"]
    [sns list-subscriptions "List subscriptions"]
    [route53 list-hosted-zones "List hosted zones"]
    [route53 list-resource-record-sets "List the records of a zone"]
    [route53 change-resource-record-sets "Create, change or delete records"]
    [route53 get-change "Status of a change"]
    [route53 create-hosted-zone "Create a hosted zone"]
    [rds describe-db-instances "Show DB instances"]
    [rds describe-db-clusters "Show DB clusters"]
    [rds create-db-snapshot "Snapshot a DB instance"]
    [rds start-db-instance "Start a DB instance"]
    [rds stop-db-instance "Stop a DB instance"]
    [rds reboot-db-instance "Reboot a DB instance"]
    [rds modify-db-instance "Change a DB instance"]
    [rds describe-db-snapshots "Show DB snapshots"]
    [cloudfront list-distributions "List distributions"]
    [cloudfront get-distribution "Show a distribution"]
    [cloudfront create-invalidation "Invalidate cached paths"]
    [cloudfront list-invalidations "List invalidations"]
    [cloudfront get-invalidation "Show an invalidation"]
    [kms list-keys "List keys"]
    [kms list-aliases "List aliases"]
    [kms describe-key "Show a key"]
    [kms encrypt "Encrypt data"]
    [kms decrypt "Decrypt data"]
    [kms generate-data-key "Generate a data key"]
    [kms create-key "Create a key"]
    [s3api list-buckets "List the buckets"]
    [s3api create-bucket "Create a bucket"]
    [s3api delete-bucket "Delete an empty bucket"]
    [s3api list-objects-v2 "List the objects of a bucket"]
    [s3api get-object "Download an object"]
    [s3api put-object "Upload an object"]
    [s3api delete-object "Delete an object"]
    [s3api head-object "Show the metadata of an object"]
    [s3api head-bucket "Check that a bucket exists and is accessible"]
    [s3api get-bucket-policy "Show the policy of a bucket"]
    [s3api put-bucket-versioning "Turn versioning of a bucket on or off"]
    [ecr-public get-login-password "Print a token for docker login to ECR Public"]
    [emr list-clusters "List clusters"]
    [emr describe-cluster "Show a cluster"]
    [emr terminate-clusters "Terminate clusters"]
    [emr create-cluster "Create a cluster"]
]

# The operations declared as externs below. Their names come from those externs (offered as
# subcommands), so the operation and service lists leave them out.
const AWS_ROUTED = [[service operation];
    [history list] [history show]
    [configure get] [configure set] [configure list] [configure list-profiles] [configure sso]
    [configure sso-session] [configure export-credentials] [configure import] [configure add-model]
    [configure mfa-login] [configure agent-toolkit]
    [sso login] [sso logout] [sso list-accounts] [sso list-account-roles] [sso get-role-credentials]
    [s3 ls] [s3 cp] [s3 mv] [s3 sync] [s3 rm] [s3 mb] [s3 rb] [s3 presign] [s3 website]
    [s3api list-buckets] [s3api list-objects-v2] [s3api get-object] [s3api put-object]
    [s3api delete-object] [s3api head-object]
    [sts get-caller-identity] [sts assume-role] [sts get-session-token]
    [sts assume-role-with-web-identity]
    [iam list-users] [iam get-user] [iam list-roles] [iam get-role] [iam attach-role-policy]
    [ec2 describe-instances] [ec2 start-instances] [ec2 stop-instances] [ec2 reboot-instances]
    [ec2 terminate-instances] [ec2 run-instances] [ec2 create-tags] [ec2 describe-security-groups]
    [ec2 describe-vpcs] [ec2 describe-subnets]
    [ssm start-session] [ssm get-parameter] [ssm get-parameters] [ssm get-parameters-by-path]
    [ssm put-parameter] [ssm send-command]
    [eks update-kubeconfig] [eks list-clusters] [eks describe-cluster] [eks get-token]
    [ecs list-clusters] [ecs describe-clusters] [ecs list-services] [ecs describe-services]
    [ecs update-service] [ecs list-tasks] [ecs describe-tasks] [ecs execute-command]
    [ecr get-login-password] [ecr describe-repositories] [ecr list-images] [ecr batch-delete-image]
    [ecr-public get-login-password]
    [lambda list-functions] [lambda get-function] [lambda invoke] [lambda update-function-code]
    [logs tail] [logs start-live-tail] [logs describe-log-groups] [logs filter-log-events]
    [cloudformation deploy] [cloudformation package] [cloudformation describe-stacks]
    [cloudformation delete-stack] [cloudformation validate-template]
    [rds describe-db-instances] [rds describe-db-clusters]
    [dynamodb list-tables] [dynamodb describe-table] [dynamodb scan] [dynamodb query]
    [sqs list-queues] [sqs send-message] [sqs receive-message] [sqs purge-queue]
    [sns list-topics] [sns publish] [sns subscribe]
    [route53 list-hosted-zones] [route53 list-resource-record-sets]
    [kms list-keys] [kms list-aliases] [kms encrypt] [kms decrypt]
    [secretsmanager get-secret-value] [secretsmanager list-secrets] [secretsmanager create-secret]
    [secretsmanager put-secret-value]
    [emr list-clusters] [emr describe-cluster] [emr terminate-clusters]
]

# Keys of `aws configure get|set` (also `profile.key`).
const AWS_CONFIG_KEYS = {
    region: "Default region"
    output: "Default output format"
    aws_access_key_id: "Access key id"
    aws_secret_access_key: "Secret access key"
    aws_session_token: "Session token"
    cli_pager: "Pager for the output (empty: none)"
    cli_auto_prompt: "Prompt for parameters"
    cli_binary_format: "How blob parameters are read"
    cli_timestamp_format: "How timestamps are printed"
    role_arn: "Role to assume"
    source_profile: "Profile whose credentials assume role_arn"
    credential_source: "Where the credentials that assume role_arn come from"
    external_id: "External id for role_arn"
    mfa_serial: "MFA device for role_arn"
    role_session_name: "Session name for role_arn"
    duration_seconds: "Session duration for role_arn"
    web_identity_token_file: "OIDC token file for role_arn"
    credential_process: "Command that prints credentials"
    sso_session: "IAM Identity Center session"
    sso_account_id: "IAM Identity Center account"
    sso_role_name: "IAM Identity Center role"
    sso_region: "IAM Identity Center region"
    sso_start_url: "IAM Identity Center start URL"
    sso_registration_scopes: "IAM Identity Center scopes"
    ca_bundle: "CA certificate bundle"
    endpoint_url: "Endpoint for every service"
    max_attempts: "Maximum attempts per request"
    retry_mode: "Retry strategy"
    use_fips_endpoint: "Use FIPS endpoints"
    use_dualstack_endpoint: "Use dual-stack endpoints"
}

# Common instance types (`--instance-type`), with their size.
const AWS_INSTANCE_TYPES = {
    "t3.nano": "2 vCPU, 0.5 GiB, burstable"
    "t3.micro": "2 vCPU, 1 GiB, burstable"
    "t3.small": "2 vCPU, 2 GiB, burstable"
    "t3.medium": "2 vCPU, 4 GiB, burstable"
    "t3.large": "2 vCPU, 8 GiB, burstable"
    "t4g.micro": "2 vCPU, 1 GiB, burstable, Graviton"
    "t4g.small": "2 vCPU, 2 GiB, burstable, Graviton"
    "t4g.medium": "2 vCPU, 4 GiB, burstable, Graviton"
    "m7i.large": "2 vCPU, 8 GiB, general purpose"
    "m7g.large": "2 vCPU, 8 GiB, general purpose, Graviton"
    "m6i.large": "2 vCPU, 8 GiB, general purpose"
    "c7i.large": "2 vCPU, 4 GiB, compute optimized"
    "c7g.large": "2 vCPU, 4 GiB, compute optimized, Graviton"
    "c6i.large": "2 vCPU, 4 GiB, compute optimized"
    "r7i.large": "2 vCPU, 16 GiB, memory optimized"
    "r6i.large": "2 vCPU, 16 GiB, memory optimized"
    "g5.xlarge": "4 vCPU, 16 GiB, NVIDIA A10G"
    "g6.xlarge": "4 vCPU, 16 GiB, NVIDIA L4"
    "r7g.large": "2 vCPU, 16 GiB, memory optimized Graviton"
}

# Canned ACLs (`--acl`).
const AWS_S3_ACLS = {
    private: "Owner only (the default)"
    public-read: "Anyone can read"
    public-read-write: "Anyone can read and write"
    authenticated-read: "Any AWS account can read"
    aws-exec-read: "EC2 can read AMI bundles"
    bucket-owner-read: "Bucket owner can read"
    bucket-owner-full-control: "Bucket owner has full control"
    log-delivery-write: "Log delivery can write"
}

# Storage classes (`--storage-class`).
const AWS_S3_STORAGE_CLASSES = {
    STANDARD: "Frequent access (the default)"
    INTELLIGENT_TIERING: "Moved between tiers by access pattern"
    STANDARD_IA: "Infrequent access"
    ONEZONE_IA: "Infrequent access, one availability zone"
    GLACIER_IR: "Archive, millisecond retrieval"
    GLACIER: "Archive, minutes to hours retrieval"
    DEEP_ARCHIVE: "Archive, hours retrieval"
    REDUCED_REDUNDANCY: "Reduced redundancy (deprecated)"
    EXPRESS_ONEZONE: "S3 Express One Zone"
}

# Checksum algorithms (`--checksum-algorithm`).
const AWS_S3_CHECKSUMS = [CRC64NVME CRC32 CRC32C SHA1 SHA256 SHA512 XXHASH64 XXHASH3 XXHASH128]

# Names of the EC2 filters (`--filters Name=…`).
const AWS_EC2_FILTERS = {
    instance-state-name: "State: pending, running, stopping, stopped, terminated"
    instance-type: "Instance type"
    "tag:Name": "Value of the Name tag"
    tag-key: "Key of any tag"
    vpc-id: "VPC"
    subnet-id: "Subnet"
    availability-zone: "Availability zone"
    private-ip-address: "Private IPv4 address"
    ip-address: "Public IPv4 address"
    image-id: "AMI"
    group-id: "Security group id"
    group-name: "Security group name"
    architecture: "x86_64 or arm64"
}

# --- Running aws and aws_completer quietly --------------------------------------------------------

# Where aws_completer is: on PATH, beside `aws`, or where Amazon Linux puts it; null if nowhere.
def aws-completer-path []: nothing -> any {
    let found = which aws_completer
    if ($found | is-not-empty) {
        return ($found | first | get path)
    }
    let aws = which aws
    let beside = if ($aws | is-not-empty) { [($aws | first | get path | path dirname | path join aws_completer)] } else { [] }
    $beside ++ ["/usr/libexec/aws_completer" "/usr/local/bin/aws_completer"]
    | where {|candidate| $candidate | path exists }
    | get 0?
}

# The words aws_completer offers for the command line `line`, the cursor at its end. None when
# aws_completer is missing or fails; never anything on stderr.
def aws-complete-line [line: string]: nothing -> list<string> {
    let completer = aws-completer-path
    if $completer == null {
        return []
    }
    let point = $line | str length --utf-8-bytes | into string
    let result = try {
        with-env {COMP_LINE: $line, COMP_POINT: $point} { "" | ^$completer | complete }
    } catch {
        return []
    }
    if $result.exit_code != 0 {
        return []
    }
    $result.stdout | lines | str trim | where $it != ""
}

# Runs `aws ...args --output json` with the profile, region and endpoint of the line, for a
# completion: it never prompts (empty stdin, no pager, no auto-prompt), gives up quickly, and keeps
# stderr to itself. The parsed answer, or null on any failure (no aws, no credentials, ...).
def --wrapped aws-json [connection: record, ...args: string]: nothing -> any {
    if (which aws | is-empty) {
        return null
    }
    let options = (
        [[--profile $connection.profile?] [--region $connection.region?] [--endpoint-url $connection.endpoint_url?]]
        | where {|pair| $pair.1 != null }
        | flatten
    )
    let result = try {
        with-env {AWS_PAGER: "", AWS_CLI_AUTO_PROMPT: "off"} {
            "" | ^aws ...$args ...$options --output json --no-cli-pager --no-cli-auto-prompt --cli-connect-timeout 3 --cli-read-timeout 10 | complete
        }
    } catch {
        return null
    }
    if $result.exit_code != 0 {
        return null
    }
    try { $result.stdout | from json } catch { null }
}

# The `Name` tag of a resource's `Tags`, or null.
def aws-tag-name [tags: any]: nothing -> any {
    $tags | default [] | where Key? == Name | get Value?.0?
}

# The last part of an ARN (`.../name`).
def aws-arn-name [arn: string]: nothing -> string {
    $arn | split row "/" | last
}

# Joins the non-empty parts with ` · `.
def aws-describe [parts: list<any>]: nothing -> string {
    $parts | compact --empty | each { into string } | str join " · "
}

# --- Local configuration --------------------------------------------------------------------------

# The keys of an AWS ini file, one row each, with their section's header (`profile x`,
# `sso-session y`, `default`); a section without keys gives one row with an empty key.
def aws-ini [file: path]: nothing -> table<section: string, key: string, value: string> {
    if not ($file | path exists) {
        return []
    }
    let text = try { open --raw $file | into string } catch { return [] }
    $text
    | lines
    | str trim
    | where {|line| $line != "" and not ($line =~ '^[#;]') }
    | reduce --fold {section: null, rows: []} {|line, state|
        let header = $line | parse --regex '^\[\s*(?<name>[^\]]*?)\s*\]'
        if ($header | is-not-empty) {
            let name = $header.0.name | str replace --regex '\s+' ' '
            {section: $name, rows: ($state.rows | append {section: $name, key: "", value: ""})}
        } else if $state.section == null {
            $state
        } else {
            let pair = $line | parse --regex '^(?<key>[^=\s]+)\s*=\s*(?<value>.*)$'
            if ($pair | is-empty) {
                $state
            } else {
                {section: $state.section, rows: ($state.rows | append {section: $state.section, key: $pair.0.key, value: $pair.0.value})}
            }
        }
    }
    | get rows
}

# The shared config file.
def aws-config-file []: nothing -> path {
    $env.AWS_CONFIG_FILE? | default ($nu.home-dir | path join .aws config) | path expand
}

# The shared credentials file.
def aws-credentials-file []: nothing -> path {
    $env.AWS_SHARED_CREDENTIALS_FILE? | default ($nu.home-dir | path join .aws credentials) | path expand
}

# Profiles of ~/.aws/config (`[default]`, `[profile x]`) and ~/.aws/credentials (`[x]`), each
# described by how it signs in (SSO, role, process, keys), its account or role, and its region.
@refresh --watch [~/.aws/config ~/.aws/credentials]
export def aws-profiles []: nothing -> table<profile: string, description: string> {
    let config = aws-ini (aws-config-file)
    | where {|row| $row.section == default or ($row.section | str starts-with "profile ") }
    | update section {|row| $row.section | str replace --regex '^profile ' '' }
    let credentials = aws-ini (aws-credentials-file)
    let rows = $config ++ $credentials
    $rows
    | get section
    | uniq
    | each {|name|
        let keys = $rows | where section == $name and key != "" | reduce --fold {} {|row, acc| $acc | upsert $row.key $row.value }
        let kind = if ($keys.sso_session? != null or $keys.sso_start_url? != null) {
            "sso"
        } else if $keys.role_arn? != null {
            "role"
        } else if $keys.credential_process? != null {
            "process"
        } else if $keys.aws_access_key_id? != null {
            "keys"
        } else {
            null
        }
        let who = $keys.sso_account_id? | default ($keys.role_arn? | default "" | str replace --regex '^arn:aws[^:]*:iam::' '')
        {profile: $name, description: (aws-describe [$kind $who $keys.sso_role_name? $keys.region?])}
    }
}

# IAM Identity Center sessions of ~/.aws/config (`[sso-session x]`).
@refresh --watch [~/.aws/config]
export def aws-sso-sessions []: nothing -> table<session: string, description: string> {
    let rows = aws-ini (aws-config-file) | where {|row| $row.section | str starts-with "sso-session " }
    $rows
    | get section
    | uniq
    | each {|section|
        let keys = $rows | where section == $section and key != "" | reduce --fold {} {|row, acc| $acc | upsert $row.key $row.value }
        {session: ($section | str replace 'sso-session ' ''), description: (aws-describe [$keys.sso_start_url? $keys.sso_region?])}
    }
}

# Values for a configuration key of `aws configure set`.
@refresh --watch [~/.aws/config ~/.aws/credentials]
def aws-config-values [--key: string]: nothing -> table<value: string, description: string> {
    match $key {
        region | sso_region => $AWS_REGIONS
        output => $AWS_OUTPUTS
        cli_binary_format => $AWS_BINARY_FORMATS
        cli_auto_prompt => [[value description]; [on "Always prompt"] [on-partial "Prompt when parameters are missing"] [off "Never prompt"]]
        cli_timestamp_format => [[value description]; [iso8601 "ISO 8601 (the v2 default)"] [wire "As the service sends them"]]
        cli_pager => [[value description]; ["" "No pager"] [less "less"] [more "more"]]
        retry_mode => [[value description]; [standard "Standard retries (the default)"] [adaptive "Standard retries with client-side rate limiting"] [legacy "The v1 retry behaviour"]]
        credential_source => [[value description]; [Environment "Environment variables"] [Ec2InstanceMetadata "The EC2 instance profile"] [EcsContainer "The ECS task role"]]
        source_profile => (aws-profiles | rename value)
        sso_session => (aws-sso-sessions | rename value)
        use_fips_endpoint | use_dualstack_endpoint => [[value description]; [true ""] [false ""]]
        _ => []
    }
}

# Services: those aws_completer lists (all of them), else the common ones, without those declared
# as externs below.
@refresh once
export def aws-services []: nothing -> table<service: string, description: string> {
    let listed = aws-complete-line "aws " | where {|word| not ($word | str starts-with "-") }
    let services = if ($listed | is-empty) {
        $AWS_SERVICES
    } else {
        $listed | each {|name| {service: $name, description: ($AWS_SERVICES | where service == $name | get description.0? | default "")} }
    }
    let routed = ($AWS_ROUTED | get service | uniq) ++ [help history login logout signup]
    $services | where service not-in $routed
}

# Operations of a service: those aws_completer lists, else the common ones, without those
# declared as externs below. The service is the `<service>` of the line, or the service word of
# `aws ec2 …` for the services that have externs of their own.
@refresh once
export def aws-operations [--service: string, place?: record]: nothing -> table<service: string, operation: string, description: string> {
    let words = $place.command? | default [] | each {|word| $word | split row " " } | flatten
    let service = $service | default ($words | skip 1 | where $it in $AWS_ROUTED.service | get 0?)
    if $service == null {
        return []
    }
    let known = $AWS_OPERATIONS | where service == $service | select operation description
    let listed = aws-complete-line $"aws ($service) " | where {|word| not ($word | str starts-with "-") }
    let operations = if ($listed | is-empty) {
        $known
    } else {
        $listed | each {|name| {operation: $name, description: ($known | where operation == $name | get description.0? | default "")} }
    }
    let routed = $AWS_ROUTED | where service == $service | get operation
    $operations | where operation not-in $routed | insert service $service | select service operation description
}

# Help topics of `aws help`.
@refresh once
def aws-help-topics []: nothing -> table<topic: string, description: string> {
    let services = aws-complete-line "aws " | where {|word| not ($word | str starts-with "-") }
    let services = if ($services | is-empty) { $AWS_SERVICES | get service } else { $services }
    [[topic description];
        [config-vars "Configuration variables"]
        [return-codes "Exit codes"]
        [s3-config "S3 transfer settings"]
        [topics "Every help topic"]
    ] ++ ($services | each {|name| {topic: $name, description: ($AWS_SERVICES | where service == $name | get description.0? | default "")} })
}

# --- Remote resources (listed with the line's --profile, --region and --endpoint-url) -------------

# Buckets of the account.
@refresh 1min
export def aws-buckets [--profile: string, --region: string, --endpoint-url: string]: nothing -> table<bucket: string, description: string> {
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} s3api list-buckets
    $answer.Buckets? | default [] | each {|bucket|
        {bucket: $bucket.Name, description: (aws-describe [$bucket.BucketRegion? ($bucket.CreationDate? | default "" | str substring 0..9)])}
    }
}

# The folders (`kind: dir`) and objects (`kind: object`) of a bucket right under the folders
# `dir` (none: the bucket's top), named relative to them.
@refresh 30sec
export def aws-s3-entries [
    --bucket: string
    --dir: list<string>
    --profile: string
    --region: string
    --endpoint-url: string
]: nothing -> table<entry: string, kind: string, description: string> {
    if ($bucket | is-empty) {
        return []
    }
    let prefix = $dir | default [] | each {|part| $part + "/" } | str join
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} s3api list-objects-v2 --bucket $bucket --prefix $prefix --delimiter / --max-items 1000
    if $answer == null {
        return []
    }
    let dirs = $answer.CommonPrefixes? | default [] | each {|it|
        {entry: ($it.Prefix | str substring ($prefix | str length)..<(($it.Prefix | str length) - 1)), kind: dir, description: "folder"}
    }
    let objects = $answer.Contents? | default [] | where Key != $prefix | each {|it|
        {entry: ($it.Key | str substring ($prefix | str length)..), kind: object, description: (aws-describe [($it.Size? | default 0 | into filesize) ($it.LastModified? | default "" | str substring 0..15) $it.StorageClass?])}
    }
    $dirs ++ $objects | where entry != ""
}

# EKS clusters.
@refresh 1min
export def aws-eks-clusters [--profile: string, --region: string, --endpoint-url: string]: nothing -> table<cluster: string> {
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} eks list-clusters --max-items 200
    $answer.clusters? | default [] | each {|name| {cluster: $name} }
}

# EC2 instances, with their state, `Name` tag, type and zone.
@refresh 30sec
export def aws-ec2-instances [--profile: string, --region: string, --endpoint-url: string]: nothing -> table<instance: string, state: string, description: string> {
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} ec2 describe-instances --max-items 300
    $answer.Reservations? | default [] | get Instances? | flatten | each {|it|
        {
            instance: $it.InstanceId
            state: ($it.State?.Name? | default "")
            description: (aws-describe [(aws-tag-name $it.Tags?) $it.State?.Name? $it.InstanceType? $it.Placement?.AvailabilityZone? $it.PrivateIpAddress?])
        }
    }
}

# EC2 key pairs.
@refresh 1min
export def aws-ec2-key-pairs [--profile: string, --region: string, --endpoint-url: string]: nothing -> table<key_name: string, description: string> {
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} ec2 describe-key-pairs
    $answer.KeyPairs? | default [] | each {|it| {key_name: $it.KeyName, description: (aws-describe [$it.KeyType? $it.KeyPairId?])} }
}

# Subnets, with their CIDR, zone, VPC and `Name` tag.
@refresh 1min
export def aws-ec2-subnets [--profile: string, --region: string, --endpoint-url: string]: nothing -> table<subnet: string, description: string> {
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} ec2 describe-subnets --max-items 300
    $answer.Subnets? | default [] | each {|it|
        {subnet: $it.SubnetId, description: (aws-describe [(aws-tag-name $it.Tags?) $it.CidrBlock? $it.AvailabilityZone? $it.VpcId?])}
    }
}

# Security groups, with their name and VPC.
@refresh 1min
export def aws-ec2-security-groups [--profile: string, --region: string, --endpoint-url: string]: nothing -> table<group_id: string, group_name: string, description: string> {
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} ec2 describe-security-groups --max-items 300
    $answer.SecurityGroups? | default [] | each {|it|
        {group_id: $it.GroupId, group_name: ($it.GroupName? | default ""), description: (aws-describe [$it.GroupName? $it.VpcId?])}
    }
}

# VPCs, with their `Name` tag and CIDR.
@refresh 1min
export def aws-ec2-vpcs [--profile: string, --region: string, --endpoint-url: string]: nothing -> table<vpc: string, description: string> {
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} ec2 describe-vpcs --max-items 300
    $answer.Vpcs? | default [] | each {|it| {vpc: $it.VpcId, description: (aws-describe [(aws-tag-name $it.Tags?) $it.CidrBlock?])} }
}

# Lambda functions, with their runtime and description.
@refresh 1min
export def aws-lambda-functions [--profile: string, --region: string, --endpoint-url: string]: nothing -> table<function: string, description: string> {
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} lambda list-functions --max-items 300
    $answer.Functions? | default [] | each {|it| {function: $it.FunctionName, description: (aws-describe [$it.Runtime? $it.Description?])} }
}

# CloudWatch log groups, with their retention and size.
@refresh 1min
export def aws-log-groups [--profile: string, --region: string, --endpoint-url: string]: nothing -> table<group: string, description: string> {
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} logs describe-log-groups --max-items 500
    $answer.logGroups? | default [] | each {|it|
        let retention = if $it.retentionInDays? != null { $"($it.retentionInDays) days" } else { null }
        {group: $it.logGroupName, description: (aws-describe [$retention ($it.storedBytes? | default 0 | into filesize)])}
    }
}

# ECS clusters.
@refresh 1min
export def aws-ecs-clusters [--profile: string, --region: string, --endpoint-url: string]: nothing -> table<cluster: string> {
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} ecs list-clusters --max-items 200
    $answer.clusterArns? | default [] | each {|arn| {cluster: (aws-arn-name $arn)} }
}

# Services of the ECS cluster `--cluster` (the default cluster if none).
@refresh 1min
export def aws-ecs-services [--cluster: string, --profile: string, --region: string, --endpoint-url: string]: nothing -> table<service: string> {
    let cluster = if $cluster != null { [--cluster $cluster] } else { [] }
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} ecs list-services ...$cluster --max-items 300
    $answer.serviceArns? | default [] | each {|arn| {service: (aws-arn-name $arn)} }
}

# Running tasks of the ECS cluster `--cluster`.
@refresh 30sec
export def aws-ecs-tasks [--cluster: string, --profile: string, --region: string, --endpoint-url: string]: nothing -> table<task: string> {
    let cluster = if $cluster != null { [--cluster $cluster] } else { [] }
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} ecs list-tasks ...$cluster --max-items 300
    $answer.taskArns? | default [] | each {|arn| {task: (aws-arn-name $arn)} }
}

# Containers of the ECS task `--task`, with their state.
@refresh 30sec
export def aws-ecs-containers [--cluster: string, --task: string, --profile: string, --region: string, --endpoint-url: string]: nothing -> table<container: string, description: string> {
    if $task == null {
        return []
    }
    let cluster = if $cluster != null { [--cluster $cluster] } else { [] }
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} ecs describe-tasks ...$cluster --tasks $task
    $answer.tasks? | default [] | get containers? | flatten | each {|it| {container: $it.name, description: (aws-describe [$it.lastStatus? $it.image?])} }
}

# SSM parameters, with their type.
@refresh 1min
export def aws-ssm-parameters [--profile: string, --region: string, --endpoint-url: string]: nothing -> table<parameter: string, description: string> {
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} ssm describe-parameters --max-items 500
    $answer.Parameters? | default [] | each {|it| {parameter: $it.Name, description: (aws-describe [$it.Type? $it.Description?])} }
}

# Secrets Manager secrets.
@refresh 1min
export def aws-secrets [--profile: string, --region: string, --endpoint-url: string]: nothing -> table<secret: string, description: string> {
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} secretsmanager list-secrets --max-items 500
    $answer.SecretList? | default [] | each {|it| {secret: $it.Name, description: ($it.Description? | default "")} }
}

# CloudFormation stacks (not deleted), with their status.
@refresh 1min
export def aws-cfn-stacks [--profile: string, --region: string, --endpoint-url: string]: nothing -> table<stack: string, description: string> {
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} cloudformation describe-stacks --max-items 300
    $answer.Stacks? | default [] | each {|it| {stack: $it.StackName, description: (aws-describe [$it.StackStatus? $it.Description?])} }
}

# ECR repositories, with their URI.
@refresh 1min
export def aws-ecr-repos [--profile: string, --region: string, --endpoint-url: string]: nothing -> table<repo: string, description: string> {
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} ecr describe-repositories --max-items 300
    $answer.repositories? | default [] | each {|it| {repo: $it.repositoryName, description: ($it.repositoryUri? | default "")} }
}

# RDS database instances, with their engine, class and status.
@refresh 1min
export def aws-rds-instances [--profile: string, --region: string, --endpoint-url: string]: nothing -> table<db_instance: string, description: string> {
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} rds describe-db-instances --max-items 300
    $answer.DBInstances? | default [] | each {|it| {db_instance: $it.DBInstanceIdentifier, description: (aws-describe [$it.Engine? $it.DBInstanceClass? $it.DBInstanceStatus?])} }
}

# DynamoDB tables.
@refresh 1min
export def aws-dynamodb-tables [--profile: string, --region: string, --endpoint-url: string]: nothing -> table<table_name: string> {
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} dynamodb list-tables --max-items 300
    $answer.TableNames? | default [] | each {|name| {table_name: $name} }
}

# SQS queues, by URL.
@refresh 1min
export def aws-sqs-queues [--profile: string, --region: string, --endpoint-url: string]: nothing -> table<queue_url: string> {
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} sqs list-queues --max-items 300
    $answer.QueueUrls? | default [] | each {|url| {queue_url: $url} }
}

# SNS topics, by ARN.
@refresh 1min
export def aws-sns-topics [--profile: string, --region: string, --endpoint-url: string]: nothing -> table<topic_arn: string> {
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} sns list-topics --max-items 300
    $answer.Topics? | default [] | each {|it| {topic_arn: $it.TopicArn} }
}

# Route 53 hosted zones, with their domain.
@refresh 1min
export def aws-route53-zones [--profile: string, --endpoint-url: string]: nothing -> table<zone_id: string, description: string> {
    let answer = aws-json {profile: $profile, endpoint_url: $endpoint_url} route53 list-hosted-zones --max-items 300
    $answer.HostedZones? | default [] | each {|it| {zone_id: ($it.Id | str replace '/hostedzone/' ''), description: $it.Name} }
}

# KMS keys, by alias, with the key they point to.
@refresh 1min
export def aws-kms-aliases [--profile: string, --region: string, --endpoint-url: string]: nothing -> table<key_id: string, description: string> {
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} kms list-aliases --max-items 300
    $answer.Aliases? | default [] | each {|it| {key_id: $it.AliasName, description: ($it.TargetKeyId? | default "")} }
}

# IAM roles, offered by ARN.
@refresh 1min
export def aws-iam-roles [--profile: string, --endpoint-url: string]: nothing -> table<arn: string, role: string, description: string> {
    let answer = aws-json {profile: $profile, endpoint_url: $endpoint_url} iam list-roles --max-items 500
    $answer.Roles? | default [] | each {|it| {arn: $it.Arn, role: $it.RoleName, description: (aws-describe [$it.RoleName $it.Description?])} }
}

# IAM users, with their ARN.
@refresh 1min
export def aws-iam-users [--profile: string, --endpoint-url: string]: nothing -> table<user: string, description: string> {
    let answer = aws-json {profile: $profile, endpoint_url: $endpoint_url} iam list-users --max-items 500
    $answer.Users? | default [] | each {|it| {user: $it.UserName, description: ($it.Arn? | default "")} }
}

# --- Values ---------------------------------------------------------------------------------------

# `s3://bucket[/folder/.../object]`: buckets of the account, then the folders and objects under
# what is written, one folder at a time.
export type s3-uri = ["s3://" bucket: string@aws-buckets.bucket ("/" (dir: string@aws-s3-entries.entry(kind: dir) "/")* (object: string@aws-s3-entries.entry(kind: object))?)?]

# `s3://bucket` of an existing bucket.
export type s3-bucket-uri = ["s3://" bucket: string@aws-buckets.bucket ("/")?]

# `s3://bucket` of a bucket to create.
export type s3-new-bucket-uri = ["s3://" bucket: string ("/")?]

# A local path (`-` for stdin or stdout) or an `s3://` URI.
export type s3-location = s3-uri | path

# A configuration key, optionally of a profile: `region`, `dev.region`.
type aws-config-key = [(section: string@aws-profiles.profile ".")? key: string@$AWS_CONFIG_KEYS]

# A tag in shorthand: `Key=k,Value=v`.
type aws-tag = list<["Key=" Key: string | "Value=" Value: string]>

# A filter in shorthand: `Name=instance-state-name,Values=running`, `Name=tag:Env,Values=prod`.
type aws-filter = list<["Name=" (Name: string@$AWS_EC2_FILTERS | "tag:" tag: string) | "Values=" Values: string]>

# A target of SSM in shorthand: `Key=tag:Env,Values=prod`.
type aws-target = list<["Key=" Key: string | "Values=" Values: string]>

# `Key=Value`.
type aws-pair = [key: string "=" value: string]

# --- The CLI --------------------------------------------------------------------------------------

# Input options of the API operations
type aws-input-flags = (
    --cli-input-json: string  # Read the parameters from JSON (or file://...)
    --cli-input-yaml: string  # Read the parameters from YAML (or file://...)
    --generate-cli-skeleton[=]: string@[input output yaml-input]  # Print a parameter skeleton instead of calling
)

# Pagination options
type aws-paging-flags = (
    --max-items: int  # Total number of items to return
    --starting-token: string  # Resume pagination from this NextToken
    --page-size: int  # Number of items per service call
)

# Transfer options of `s3 cp`, `s3 mv` and `s3 sync`
type aws-s3-transfer-flags = (
    --dryrun  # Display the operations without running them
    --quiet  # Do not display the operations performed
    --only-show-errors  # Only display errors and warnings
    --no-progress  # Do not display transfer progress
    --progress-frequency: int  # Seconds between progress updates
    --progress-multiline  # Show progress on several lines
    --include*: string  # Include files matching this pattern
    --exclude*: string  # Exclude files matching this pattern
    --acl: string@$AWS_S3_ACLS  # Canned ACL
    --grants: ...string  # Grants (Permission=Grantee_Type=Grantee_ID)
    --storage-class: string@$AWS_S3_STORAGE_CLASSES  # Storage class
    --sse[=]: string@[AES256 aws:kms aws:kms:dsse]  # Server-side encryption
    --sse-kms-key-id: string@aws-kms-aliases.key_id  # KMS key for server-side encryption
    --sse-c: string@[AES256]  # Server-side encryption with a customer key
    --sse-c-key: string  # The customer key
    --sse-c-copy-source: string@[AES256]  # The source is encrypted with a customer key
    --sse-c-copy-source-key: string  # The customer key of the source
    --content-type: string  # Content type of the uploads
    --cache-control: string  # Caching behavior of the uploads
    --content-disposition: string  # Presentation of the uploads
    --content-encoding: string  # Content encoding of the uploads
    --content-language: string  # Language of the uploads
    --expires: string  # When the uploads may no longer be cached
    --website-redirect: string  # Where website requests for the uploads redirect to
    --metadata: string  # Metadata, key=value,...
    --metadata-directive: string@[COPY REPLACE]  # Copy or replace the metadata of S3 copies
    --copy-props: string@[none metadata-directive default all]  # Properties to copy from S3 sources
    --case-conflict: string@[ignore skip warn error]  # Downloads whose keys differ only in case
    --no-overwrite  # Only transfer files missing at the destination
    --no-guess-mime-type  # Do not guess the content type of uploads
    --[no-]follow-symlinks  # Follow symlinks (the default)
    --ignore-glacier-warnings  # Do not warn about Glacier objects
    --force-glacier-transfer  # Transfer Glacier objects too
    --source-region: string@$AWS_REGIONS  # Region of the source bucket
    --page-size: int  # Number of results per list request
    --request-payer: string@[requester]  # Confirm that you pay for a requester-pays bucket
    --checksum-mode: string@[ENABLED]  # Verify the checksums of downloads
    --checksum-algorithm: string@$AWS_S3_CHECKSUMS  # Checksum of the uploads
    --tags*: (key: string, value: string)  # Tag of the uploads
)

# Print help or the version.
@example "Create a new Access Analyzer" "aws accessanalyzer create-analyzer --analyzer-name <analyzer_name> --type <type> --tags <tags>"
@example "Delete an existing Access Analyzer" "aws accessanalyzer delete-analyzer --analyzer-arn <analyzer_arn>"
@example "Get details of a specific Access Analyzer" "aws accessanalyzer get-analyzer --analyzer-arn <analyzer_arn>"
@example "List all Access Analyzers" "aws accessanalyzer list-analyzers"
@example "Update settings of an Access Analyzer" "aws accessanalyzer update-analyzer --analyzer-arn <analyzer_arn> --tags <new_tags>"
@example "Create a new Access Analyzer archive rule" "aws accessanalyzer create-archive-rule --analyzer-arn <analyzer_arn> --rule-name <rule_name> --filter <filter>"
@example "Delete an Access Analyzer archive rule" "aws accessanalyzer delete-archive-rule --analyzer-arn <analyzer_arn> --rule-name <rule_name>"
@example "List all Access Analyzer archive rules" "aws accessanalyzer list-archive-rules --analyzer-arn <analyzer_arn>"
@example "Create a private certificate authority" "aws acm-pca create-certificate-authority --certificate-authority-configuration <ca_config> --idempotency-token <token> --permanent-deletion-time-in-days <number>"
@example "Describe a private certificate authority" "aws acm-pca describe-certificate-authority --certificate-authority-arn <ca_arn>"
@example "List private certificate authorities" "aws acm-pca list-certificate-authorities"
@example "Update a certificate authority" "aws acm-pca update-certificate-authority --certificate-authority-arn <ca_arn> --certificate-authority-configuration <ca_config> --status <status>"
@example "Delete a private certificate authority" "aws acm-pca delete-certificate-authority --certificate-authority-arn <ca_arn>"
@example "Issue a certificate" "aws acm-pca issue-certificate --certificate-authority-arn <ca_arn> --certificate-signing-request <cert_signing_request> --signing-algorithm <algorithm> --validity <validity>"
@example "Revoke a certificate" "aws acm-pca revoke-certificate --certificate-authority-arn <ca_arn> --certificate-serial <serial> --reason <reason>"
@example "Get certificate details" "aws acm-pca get-certificate --certificate-authority-arn <ca_arn> --certificate-arn <cert_arn>"
@example "Import a certificate" "aws acm import-certificate --certificate-arn <certificate_arn> --certificate <certificate> --private-key <private_key> --certificate-chain <certificate_chain>"
@example "List certificates" "aws acm list-certificates"
@example "Describe a certificate" "aws acm describe-certificate --certificate-arn <certificate_arn>"
@example "Request a certificate" "aws acm request-certificate --domain-name <domain_name> --validation-method <validation_method>"
@example "Delete a certificate" "aws acm delete-certificate --certificate-arn <certificate_arn>"
@example "List certificate validations" "aws acm list-certificates --certificate-statuses <status>"
@example "Get certificate details" "aws acm get-certificate --certificate-arn <certificate_arn>"
@example "Update certificate options" "aws acm update-certificate-options --certificate-arn <certificate_arn> --options <options>"
@example "Create a new Amplify app" "aws amplify create-app --name <app_name> --description <description> --repository <repo_url> --platform <platform> --environment-variables <env_vars> --tags <tags>"
@example "Delete an existing Amplify app" "aws amplify delete-app --app-id <app_id>"
@example "Get details of a specific Amplify app" "aws amplify get-app --app-id <app_id>"
@example "List all Amplify apps" "aws amplify list-apps"
@example "Update settings of an Amplify app" "aws amplify update-app --app-id <app_id> --name <new_name> --description <new_description> --repository <new_repo_url> --environment-variables <new_env_vars> --tags <new_tags>"
@example "Add a new backend environment to an Amplify app" "aws amplify create-backend-environment --app-id <app_id> --environment-name <env_name> --deployment-artifacts <artifacts>"
@example "Remove a backend environment from an Amplify app" "aws amplify delete-backend-environment --app-id <app_id> --environment-name <env_name>"
@example "List all backend environments in an Amplify app" "aws amplify list-backend-environments --app-id <app_id>"
@example "Return BackupPlan details for a specific BackupPlanId" "aws backup get-backup-plan --backup-plan-id <backup_plan_id>"
@example "Create a backup plan using a specific backup plan name and backup rules" "aws backup create-backup-plan --backup-plan <plan>"
@example "Delete a specific backup plan" "aws backup delete-backup-plan --backup-plan-id <backup_plan_id>"
@example "List all active backup plans for the current account" "aws backup list-backup-plans"
@example "Display details about your report jobs" "aws backup list-report-jobs"
@example "List running batch jobs" "aws batch list-jobs --job-queue <queue_name>"
@example "Create compute environment" "aws batch create-compute-environment --compute-environment-name <compute_environment_name> --type <type>"
@example "Create batch job queue" "aws batch create-job-queue --job-queue-name <queue_name> --priority <priority> --compute-environment-order <compute_environment>"
@example "Submit job" "aws batch submit-job --job-name <job_name> --job-queue <job_queue> --job-definition <job_definition>"
@example "Describe the list of batch jobs" "aws batch describe-jobs --jobs <jobs>"
@example "Cancel job" "aws batch cancel-job --job-id <job_id> --reason <reason>"
@example "Create anomaly monitor" "aws ce create-anomaly-monitor --monitor <monitor_name> --monitor-type <monitor_type>"
@example "Create anomaly subscription" "aws ce create-anomaly-subscription --subscription <subscription_name> --monitor-arn <monitor_arn> --subscribers <subscribers>"
@example "Get anomalies" "aws ce get-anomalies --monitor-arn <monitor_arn> --start-time <start_time> --end-time <end_time>"
@example "Get cost and usage" "aws ce get-cost-and-usage --time-period <start_date>/<end_date> --granularity <granularity> --metrics <metrics>"
@example "Get cost forecast" "aws ce get-cost-forecast --time-period <start_date>/<end_date> --granularity <granularity> --metric <metric>"
@example "Get reservation utilization" "aws ce get-reservation-utilization --time-period <start_date>/<end_date> --granularity <granularity>"
@example "List cost category definitions" "aws ce list-cost-category-definitions"
@example "Tag resource" "aws ce tag-resource --resource-arn <resource_arn> --tags <tags>"
@example "List all Cloud9 development environment identifiers" "aws cloud9 list-environments"
@example "Create a Cloud9 development environment" "aws cloud9 create-environment-ec2 --name <name> --instance-type <instance_type>"
@example "Display information about Cloud9 development environments" "aws cloud9 describe-environments --environment-ids <environment_ids>"
@example "Add an environment member to a Cloud9 development environment" "aws cloud9 create-environment-membership --environment-id <environment_id> --user-arn <user_arn> --permissions <permissions>"
@example "Display status information for a Cloud9 development environment" "aws cloud9 describe-environment-status --environment-id <environment_id>"
@example "Delete a Cloud9 environment" "aws cloud9 delete-environment --environment-id <environment_id>"
@example "Delete an environment member from a development environment" "aws cloud9 delete-environment-membership --environment-id <environment_id> --user-arn <user_arn>"
@example "List dashboards for your account" "aws cloudwatch list-dashboards"
@example "Display details for the specified dashboard" "aws cloudwatch get-dashboard --dashboard-name <dashboard_name>"
@example "List metrics" "aws cloudwatch list-metrics"
@example "List alarms" "aws cloudwatch describe-alarms"
@example "Create or update an alarm and associate it with a metric" "aws cloudwatch put-metric-alarm --alarm-name <alarm_name> --evaluation-periods <evaluation_periods> --comparison-operator <comparison_operator>"
@example "Delete the specified alarms" "aws cloudwatch delete-alarms --alarm-names <alarm_names>"
@example "Delete the specified dashboards" "aws cloudwatch delete-dashboards --dashboard-names <dashboard_names>"
@example "List available domains for your AWS account" "aws codeartifact list-domains"
@example "Generate credentials for a specific package manager" "aws codeartifact login --tool <npm_pip_twine> --domain <your_domain> --repository <repository_name>"
@example "Get the endpoint URL of a CodeArtifact repository" "aws codeartifact get-repository-endpoint --domain <your_domain> --repository <repository_name> --format <npm_pypi_maven_nuget_generic>"
@example "Display help" "aws codeartifact help"
@example "Display help for a specific subcommand" "aws codeartifact <subcommand> help"
@example "Display help" "aws codecommit help"
@example "Display help for a specific command" "aws codecommit <command> help"
@example "Create a new Cognito user pool" "aws cognito-idp create-user-pool --pool-name <name>"
@example "List all user pools" "aws cognito-idp list-user-pools --max-results <10>"
@example "Delete a specific user pool" "aws cognito-idp delete-user-pool --user-pool-id <user_pool_id>"
@example "Create a user in a specific pool" "aws cognito-idp admin-create-user --username <username> --user-pool-id <user_pool_id>"
@example "List the users of a specific pool" "aws cognito-idp list-users --user-pool-id <user_pool_id>"
@example "Delete a user from a specific pool" "aws cognito-idp admin-delete-user --username <username> --user-pool-id <user_pool_id>"
@example "Create an AWS cost and usage report definition from a JSON file" "aws cur put-report-definition --report-definition file://<path_to_report_definition_json>"
@example "List usage report definitions defined for the logged in account" "aws cur describe-report-definitions"
@example "Delete a usage report definition" "aws cur --region <aws_region> delete-report-definition --report-name <report>"
@example "Create a replication instance" "aws dms create-replication-instance --replication-instance-identifier <instance_id> --replication-instance-class <instance_class>"
@example "List all replication instances" "aws dms describe-replication-instances"
@example "Create a source or target endpoint" "aws dms create-endpoint --endpoint-identifier <endpoint_id> --endpoint-type <source_target> --engine-name <engine_name>"
@example "List all endpoints" "aws dms describe-endpoints"
@example "Test the connection between a replication instance and an endpoint" "aws dms test-connection --replication-instance-arn <instance_arn> --endpoint-arn <endpoint_arn>"
@example "List all replication tasks" "aws dms describe-replication-tasks"
@example "Start a replication task" "aws dms start-replication-task --replication-task-arn <task_arn> --start-replication-task-type <start-replication_resume-processing_reload-target>"
@example "Stop a replication task" "aws dms stop-replication-task --replication-task-arn <task_arn>"
@example "List jobs" "aws glue list-jobs"
@example "Start a job" "aws glue start-job-run --job-name <job_name>"
@example "Start running a workflow" "aws glue start-workflow-run --name <workflow_name>"
@example "List triggers" "aws glue list-triggers"
@example "Start a trigger" "aws glue start-trigger --name <trigger_name>"
@example "Create a dev endpoint" "aws glue create-dev-endpoint --endpoint-name <name> --role-arn <role_arn_used_by_endpoint>"
@example "Create a new MSK cluster" "aws kafka create-cluster --cluster-name <cluster_name> --broker-node-group-info instanceType=<instance_type>,clientSubnets=<subnet_id1> <subnet_id2> --kafka-version <version> --number-of-broker-nodes <number>"
@example "Describe an MSK cluster" "aws kafka describe-cluster --cluster-arn <cluster_arn>"
@example "List all MSK clusters in the current region" "aws kafka list-clusters"
@example "Create a new MSK configuration" "aws kafka create-configuration --name <configuration_name> --server-properties file://<path_to_configuration_file_txt>"
@example "Describe an MSK configuration" "aws kafka describe-configuration --arn <configuration_arn>"
@example "List all MSK configurations in the current region" "aws kafka list-configurations"
@example "Update the MSK cluster configuration" "aws kafka update-cluster-configuration --cluster-arn <cluster_arn> --configuration-info arn=<configuration_arn>,revision=<configuration_revision>"
@example "Delete the MSK cluster" "aws kafka delete-cluster --cluster-arn <cluster_arn>"
@example "Create an index" "aws kendra create-index --name <name> --role-arn <role_arn>"
@example "List indexes" "aws kendra list-indexes"
@example "Describe an index" "aws kendra describe-index --id <index_id>"
@example "List data sources" "aws kendra list-data-sources"
@example "Describe a data source" "aws kendra describe-data-source --id <data_source_id>"
@example "Get query suggestions" "aws kendra get-query-suggestions --index-id <index_id> --query-text <query_text>"
@example "Show all streams in the account" "aws kinesis list-streams"
@example "Write one record to a Kinesis stream" "aws kinesis put-record --stream-name <name> --partition-key <key> --data <base64_encoded_message>"
@example "Write a record to a Kinesis stream with inline Base64 encoding" 'aws kinesis put-record --stream-name <name> --partition-key <key> --data "$( echo "<my_raw_message>" | base64 )"'
@example "List the shards available on a stream" "aws kinesis list-shards --stream-name <name>"
@example "Get a shard iterator for reading from the oldest message in a stream's shard" "aws kinesis get-shard-iterator --shard-iterator-type TRIM_HORIZON --stream-name <name> --shard-id <shard_id>"
@example "Read records from a shard, using a shard iterator" "aws kinesis get-records --shard-iterator <iterator>"
@example "List all virtual private servers, or instances" "aws lightsail get-instances"
@example "List all bundles (instance plans)" "aws lightsail list-bundles"
@example "List all available instance images, or blueprints" "aws lightsail list-blueprints"
@example "Create an instance" "aws lightsail create-instances --instance-names <name> --availability-zone <region> --bundle-id <nano_2_0> --blueprint-id <blueprint_id>"
@example "Print the state of a specific instance" "aws lightsail get-instance-state --instance-name <name>"
@example "Stop a specific instance" "aws lightsail stop-instance --instance-name <name>"
@example "Delete a specific instance" "aws lightsail delete-instance --instance-name <name>"
@example "Create a broker" "aws mq create-broker --host-instance-type <instance_type> --broker-name <broker_name> --engine-type <ACTIVEMQ_RABBITMQ> <--publicly-accessible_--no-publicly-accessible>"
@example "List all brokers" "aws mq list-brokers"
@example "Describe a specific broker" "aws mq describe-broker --broker-id <broker_id>"
@example "List service codes of a specific region" "aws pricing describe-services --region <us-east-1>"
@example "List attributes for a given service code in a specific region" "aws pricing describe-services --service-code <AmazonEC2> --region <us-east-1>"
@example "Print pricing information for a service code in a specific region" "aws pricing get-products --service-code <AmazonEC2> --region <us-east-1>"
@example "List values for a specific attribute for a service code in a specific region" "aws pricing get-attribute-values --service-code <AmazonEC2> --attribute-name <instanceType> --region <us-east-1>"
@example "Print pricing information for a service code using filters for instance type and location" 'aws pricing get-products --service-code <AmazonEC2> --filters "<Type_TERM_MATCH_Field_instanceType_Value_m5_xlarge>" "<Type_TERM_MATCH_Field_location_Value_US_East_N_Virginia>" --region <us-east-1>'
@example "List datasets" "aws quicksight list-data-sets --aws-account-id <aws_account_id>"
@example "List users" "aws quicksight list-users --aws-account-id <aws_account_id> --namespace default"
@example "List groups" "aws quicksight list-groups --aws-account-id <aws_account_id> --namespace default"
@example "List dashboards" "aws quicksight list-dashboards --aws-account-id <aws_account_id>"
@example "Display detailed information about a dataset" "aws quicksight describe-data-set --aws-account-id <aws_account_id> --data-set-id <data_set_id>"
@example "Display who has access to the dataset and what kind of actions they can perform on the dataset" "aws quicksight describe-data-set-permissions --aws-account-id <aws_account_id> --data-set-id <data_set_id>"
@example "Create a new receipt rule set" "aws ses create-receipt-rule-set --rule-set-name <rule_set_name> --generate-cli-skeleton"
@example "Describe the active receipt rule set" "aws ses describe-active-receipt-rule-set --generate-cli-skeleton"
@example "Describe a specific receipt rule" "aws ses describe-receipt-rule --rule-set-name <rule_set_name> --rule-name <rule_name> --generate-cli-skeleton"
@example "List all receipt rule sets" "aws ses list-receipt-rule-sets --starting-token <token_string> --max-items <integer> --generate-cli-skeleton"
@example "Delete a specific receipt rule set (the currently active rule set cannot be deleted)" "aws ses delete-receipt-rule-set --rule-set-name <rule_set_name> --generate-cli-skeleton"
@example "Delete a specific receipt rule" "aws ses delete-receipt-rule --rule-set-name <rule_set_name> --rule-name <rule_name> --generate-cli-skeleton"
@example "Send an email" 'aws ses send-email --from <from_address> --destination "ToAddresses=<addresses>" --message "Subject={Data=<subject_text>,Charset=utf8},Body={Text={Data=<body_text>,Charset=utf8},Html={Data=<message_body_containing_html>,Charset=utf8\}\}"'
@example "Display help for a specific SES subcommand" "aws ses <subcommand> help"
@example "List all WorkMail organizations" "aws workmail list-organizations"
@example "List all users of a specific organization" "aws workmail list-users --organization-id <organization_id>"
@example "Create a WorkMail user in a specific organization" "aws workmail create-user --name <username> --display-name <name> --password <password> --organization-id <organization_id>"
@example "Register and enable a group/user to WorkMail" "aws workmail register-to-work-mail --entity-id <entity_id> --email <email> --organization-id <organization_id>"
@example "Create a WorkMail group in a specific organization" "aws workmail create-group --name <group_name> --organization-id <organization_id>"
@example "Associate a member to a specific group" "aws workmail associate-member-to-group --group-id <group_id> --member-id <member_id> --organization-id <organization_id>"
@example "Deregister and disable a user/group from WorkMail" "aws workmail deregister-from-work-mail --entity-id <entity_id> --organization-id <organization_id>"
@example "Delete a user from an organization" "aws workmail delete-user --user-id <user_id> --organization-id <organization_id>"
@example "Display help for a specific command" "aws <command> help"
export extern aws [
    (
        --help  # Show help
        | --version  # Display the version of this tool
    )
]

# Unified tool to manage your AWS services
@global
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern aws [
    service?: string@aws-services.service  # The service to use
    operation?: string@aws-operations.operation  # The operation to run
    ...parameters: string  # The operation's parameters
    --debug  # Turn on debug logging
    --endpoint-url: string  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --cli-error-format: string@$AWS_ERROR_FORMATS  # How errors are printed
    --help  # Show help for this command
]

# The completer of the AWS CLI (`aws_completer`), asked about the `aws` command line being
# completed for everything the externs here leave open: other services' operations and
# parameters. Nothing (and nothing on stderr) when aws_completer isn't installed.
export def aws-completer [place: record]: nothing -> table<value: string, description: string> {
    let command = $place.command? | default []
    if ($command | is-empty) {
        return []
    }
    # The first word is the command the line was matched to, such as `aws ec2 describe-instances`.
    let words = ($command | first | split row " ") ++ ($command | skip 1)
    let service = $words.1?
    aws-complete-line (["aws"] ++ ($words | skip 1) | str join " ") | each {|word|
        let operation = $AWS_OPERATIONS | where service == $service and operation == $word | get description.0?
        {value: $word, description: ($operation | default ($AWS_SERVICES | where service == $word | get description.0? | default ""))}
    }
}

# --- Signing in, history and help ---------------------------------------------------------------

# Sign in with the credentials of the console
@complete aws-completer
export extern "aws login" [
    --remote  # Print the URL and ask for the code instead of opening a browser
    --redirect-port: int  # Local port of the sign-in callback
]

# Clear the credentials of `aws login`
@complete aws-completer
export extern "aws logout" [
    --all  # For every profile that uses aws login
]

# Create an AWS account and sign in to it
@complete aws-completer
export extern "aws signup" [
    --remote  # Print the URL and ask for the code instead of opening a browser
    --redirect-port: int  # Local port of the sign-in callback
]

# Show the commands run before (with `cli_history` on)
@complete aws-completer
export extern "aws history" []

# List the commands run before
@complete aws-completer
export extern "aws history list" []

# Show the events of a command run before (the last one by default)
@complete aws-completer
@example "Display events related to a specific command given a command ID" "aws history show <command_id>"
export extern "aws history show" [
    command_id?: string  # Id of the command
    (
        --include: ...string  # Only these events
        | --exclude: ...string  # Not these events
    )?
    --format: string@[detailed]  # Output format
]

# Show help for the CLI, a service or a topic
@complete aws-completer
@example "List all available topics" "aws help topics"
@example "Display help about a specific topic" "aws help <topic_name>"
export extern "aws help" [
    topic?: string@aws-help-topics.topic  # Service or topic
]

# --- configure ------------------------------------------------------------------------------------

# Configure credentials and settings, asking for each
@complete aws-completer
@example "Configure a named profile for AWS CLI interactively (creates a new profile or updates an existing one)" "aws configure --profile <profile_name>"
@example "Configure the AWS Command-line" "aws configure wizard"
export extern "aws configure" []

# Print a configuration value
@complete aws-completer
@example "Display the value from a specific configuration variable" "aws configure get <name>"
@example "Display the value for a configuration variable in a specific profile" "aws configure get <name> --profile <profile_name>"
export extern "aws configure get" [
    key: aws-config-key  # Key, optionally profile.key
]

# Set a configuration value
@complete aws-completer
@example "Set the value of a specific configuration variable" "aws configure set <name> <value>"
@example "Set the value of a configuration variable in a specific profile" "aws configure set <name> <value> --profile <profile_name>"
export extern "aws configure set" [
    key: aws-config-key  # Key, optionally profile.key
    value: string@aws-config-values  # The value
]

# Show the configuration of the profile and where each value comes from
@complete aws-completer
@example "List the configuration entries for a specific profile" "aws configure list --profile <profile_name>"
export extern "aws configure list" []

# List the configured profiles
@complete aws-completer
export extern "aws configure list-profiles" []

# Configure a profile that signs in with IAM Identity Center
@complete aws-completer
export extern "aws configure sso" [
    --use-device-code  # Use the device code flow
    --no-browser  # Do not open a browser
    --redirect-port: int  # Local port of the sign-in callback
]

# Configure an IAM Identity Center session
@complete aws-completer
export extern "aws configure sso-session" [
    --use-device-code  # Use the device code flow
    --no-browser  # Do not open a browser
    --redirect-port: int  # Local port of the sign-in callback
]

# Print the resolved credentials of the profile
@complete aws-completer
export extern "aws configure export-credentials" [
    --format: string@[process env env-no-export powershell windows-cmd]  # Output format
]

# Import credentials from a CSV file of the IAM console
@complete aws-completer
export extern "aws configure import" [
    --csv: string  # The CSV file (file://path) or its contents
    --skip-invalid  # Skip invalid rows
    --profile-prefix: string  # Prefix for the names of the imported profiles
]

# Add a service model, which makes its commands available
@complete aws-completer
export extern "aws configure add-model" [
    --service-model: string  # The model (JSON, or file://path)
    --service-name: string  # Name of the service's commands
]

# Get temporary credentials with an MFA code and write them to a profile
@complete aws-completer
export extern "aws configure mfa-login" [
    --update-profile: string@aws-profiles.profile  # Profile to write the credentials to
    --duration-seconds: int@[900 3600 43200 129600]  # How long the credentials last
    --serial-number: string  # MFA device serial number or ARN
]

# Set up AI coding agents with AWS skills and the AWS MCP server
@complete aws-completer
export extern "aws configure agent-toolkit" [
    --yes  # Accept every default without asking
    --no-auto-update  # Do not update the skills automatically
]

# --- sso ------------------------------------------------------------------------------------------

# IAM Identity Center sign-in
@complete aws-completer
export extern "aws sso" [
    operation?: string@aws-operations.operation(service: sso)  # The operation to run
    ...parameters: string  # The operation's parameters
]

# Sign in to IAM Identity Center
@complete aws-completer
@at-most-one [--sso-session --profile]
export extern "aws sso login" [
    --sso-session: string@aws-sso-sessions.session  # IAM Identity Center session to sign in to
    --use-device-code  # Use the device code flow
    --no-browser  # Do not open a browser
    --redirect-port: int  # Local port of the sign-in callback
]

# Sign out of every IAM Identity Center session
@complete aws-completer
export extern "aws sso logout" []

# Accounts you can use
@complete aws-completer
@example "List all AWS accounts accessible to the user" "aws sso list-accounts --access-token <token>"
export extern "aws sso list-accounts" [
    --access-token: string  # Access token of IAM Identity Center
    ...aws-input-flags
    ...aws-paging-flags
]

# Roles you can use in an account
@complete aws-completer
@example "List all roles accessible to the user for a given AWS account" "aws sso list-account-roles --account-id <account> --access-token <token>"
export extern "aws sso list-account-roles" [
    --access-token: string  # Access token of IAM Identity Center
    --account-id: string  # Account id
    ...aws-input-flags
    ...aws-paging-flags
]

# Credentials for a role
@complete aws-completer
@example "Retrieve short-term credentials for a specific account" "aws sso get-role-credentials --account-id <account> --role-name <role> --access-token <token>"
export extern "aws sso get-role-credentials" [
    --role-name: string  # Role (permission set)
    --account-id: string  # Account id
    --access-token: string  # Access token of IAM Identity Center
    ...aws-input-flags
]

# --- s3 -------------------------------------------------------------------------------------------

# S3: copy, sync and list objects
@complete aws-completer
@example "Simulate a command without making any changes" "aws s3 <any_command> --dryrun"
export extern "aws s3" []

# List S3 buckets, or the objects under a prefix
@complete aws-completer
@example "List files and folders in the root of a bucket (`s3://` is optional)" "aws s3 ls s3://<bucket_name>"
@example "List files and folders directly inside a directory" "aws s3 ls <bucket_name>/<path_to_directory>/"
@example "List all files in a bucket" "aws s3 ls --recursive <bucket_name>"
@example "List all files in a path with a given prefix" "aws s3 ls --recursive <bucket_name>/<path_to_directory>/<prefix>"
@example "Display help" "aws s3 ls help"
@example "Show files in a bucket" "aws s3 ls <bucket_name>"
export extern "aws s3 ls" [
    uri?: s3-uri  # s3://bucket[/prefix]
    --recursive  # List every object under the prefix
    --human-readable  # Show sizes in human-readable form
    --summarize  # Show the total number and size of the objects
    --page-size: int  # Number of results per request
    --request-payer: string@[requester]  # Confirm that you pay for a requester-pays bucket
    --bucket-name-prefix: string  # Only buckets whose names start with this
    --bucket-region: string@$AWS_REGIONS  # Only buckets in this region
]

# Copy a local file or S3 object to another location
@complete aws-completer
@at-most-one [--quiet --only-show-errors]
@example "Copy a file from local to a specific bucket" "aws s3 cp <path_to_file> s3://<bucket_name>/<path_to_remote_file>"
@example "Copy a specific S3 object into another bucket" "aws s3 cp s3://<bucket_name1>/<path_to_file> s3://<bucket_name2>/<path_to_target>"
@example "Copy a specific S3 object into another bucket keeping the original name" "aws s3 cp s3://<bucket_name1>/<path_to_file> s3://<bucket_name2>"
@example "Copy S3 objects to a local directory recursively" "aws s3 cp s3://<bucket_name> . --recursive"
@example "Display help" "aws s3 cp help"
export extern "aws s3 cp" [
    source: s3-location  # Local path, `-` or s3://bucket/key
    destination: s3-location  # Local path, `-` or s3://bucket/key
    --recursive  # Copy every file under the directory or prefix
    --expected-size: int  # Expected size of a stream upload in bytes
    ...aws-s3-transfer-flags
]

# Move a local file or S3 object to another location
@complete aws-completer
@at-most-one [--quiet --only-show-errors]
@example "Move a file from local to a specified bucket" "aws s3 mv <path_to_local_file> s3://<bucket_name>/<path_to_remote_file>"
@example "Move a specific S3 object into another bucket" "aws s3 mv s3://<bucket_name1>/<path_to_file> s3://<bucket_name2>/<path_to_target>"
@example "Move a specific S3 object into another bucket keeping the original name" "aws s3 mv s3://<bucket_name1>/<path_to_file> s3://<bucket_name2>"
@example "Display help" "aws s3 mv help"
export extern "aws s3 mv" [
    source: s3-location  # Local path or s3://bucket/key
    destination: s3-location  # Local path or s3://bucket/key
    --recursive  # Move every file under the directory or prefix
    --validate-same-s3-paths  # Refuse to move an S3 object onto itself through an alias
    ...aws-s3-transfer-flags
]

# Sync directories and S3 prefixes
@complete aws-completer
@at-most-one [--quiet --only-show-errors]
@at-most-one [--size-only --exact-timestamps]
@example "Sync files in a directory from local to a bucket" "aws s3 sync <path_to_directory> s3://<bucket_name>/<path_to_remote_location>"
@example "Sync files in a directory from a bucket to local" "aws s3 sync s3://<bucket_name>/<path_to_remote_location> <path_to_directory>"
@example "Sync objects between two buckets" "aws s3 sync s3://<bucket_source_name>/<path_to_remote_location> s3://<bucket_target_name>/<path_to_remote_location>"
@example "Sync local files to S3 while excluding specific files or directories" "aws s3 sync <path_to_directory> s3://<bucket_name>/<path_to_remote_location> --exclude <path_to_file> --exclude <path_to_directory>/*"
@example "Sync objects between buckets and delete destination files not in source" "aws s3 sync s3://<bucket_source_name>/<path_to_remote_location> s3://<bucket_target_name>/<path_to_remote_location> --delete"
@example "Sync to S3 with advanced options (set ACL and storage class)" "aws s3 sync <path_to_local_directory> s3://<bucket_name>/<path_to_remote_location> --acl <private_public-read> --storage-class <STANDARD_IA_GLACIER>"
@example "Sync files to S3 and skip unchanged ones (compare size and modification time)" "aws s3 sync <path_to_directory> s3://<bucket_name>/<path_to_remote_location> --size-only"
@example "Display help" "aws s3 sync help"
@example "Sync files in a directory from local to bucket" "aws s3 sync <path_to_directory> s3://<bucket_name>"
@example "Sync files and directories from bucket to local" "aws s3 sync s3://<bucket_name> <path_to_target>"
@example "Sync files in a directory with exclusions" "aws s3 sync <path_to_directory> s3://<bucket_name> --exclude <path_to_file> --exclude <path_to_directory>/*"
export extern "aws s3 sync" [
    source: s3-location  # Local directory or s3://bucket/prefix
    destination: s3-location  # Local directory or s3://bucket/prefix
    --delete  # Delete files in the destination that are not in the source
    --size-only  # Compare by size only
    --exact-timestamps  # Compare timestamps exactly
    ...aws-s3-transfer-flags
]

# Delete an S3 object, or the objects under a prefix
@complete aws-completer
@at-most-one [--quiet --only-show-errors]
@example "Delete a specific S3 object" "aws s3 rm s3://<bucket_name>/<path_to_file>"
@example "Simulate the deletion of a specific S3 object without deleting it" "aws s3 rm s3://<bucket_name>/<path_to_file> --dryrun"
@example "Delete an object from a specific S3 access point" "aws s3 rm s3://arn:aws:s3:<region>:<account_id>:<access_point>/<access_point_name>/<object_key>"
@example "Remove all objects from a bucket (empty the bucket)" "aws s3 rm s3://<bucket_name> --recursive"
@example "Display help" "aws s3 rm help"
@example "Remove file from bucket" "aws s3 rm s3://<bucket>/<path_to_file>"
export extern "aws s3 rm" [
    uri: s3-uri  # s3://bucket/key
    --recursive  # Delete every object under the prefix
    --dryrun  # Display the operations without running them
    --quiet  # Do not display the operations performed
    --only-show-errors  # Only display errors and warnings
    --include*: string  # Include objects matching this pattern
    --exclude*: string  # Exclude objects matching this pattern
    --page-size: int  # Number of results per list request
    --request-payer: string@[requester]  # Confirm that you pay for a requester-pays bucket
]

# Create an S3 bucket
@complete aws-completer
@example "Create an S3 bucket" "aws s3 mb s3://<bucket_name>"
@example "Create an S3 bucket in a specific region" "aws s3 mb s3://<bucket_name> --region <region>"
@example "Display help" "aws s3 mb help"
export extern "aws s3 mb" [
    uri: s3-new-bucket-uri  # s3://bucket
    --tags*: (key: string, value: string)  # Tag of the bucket
]

# Delete an empty S3 bucket
@complete aws-completer
@example "Delete an empty S3 bucket" "aws s3 rb s3://<bucket_name>"
@example "Force delete an S3 bucket and its unversioned objects (will fail if versioned objects are present)" "aws s3 rb s3://<bucket_name> --force"
@example "Remove S3 bucket" "aws s3 rb --force s3://${bucket_name}"
export extern "aws s3 rb" [
    uri: s3-bucket-uri  # s3://bucket
    --force  # Delete every object first
]

# Generate a pre-signed URL for an S3 object
@complete aws-completer
@requires [--upload-id] [--part-number]
@requires [--part-number] [--upload-id]
@example "Generate a pre-signed URL for a specific S3 object that is valid for one hour" "aws s3 presign s3://<bucket_name>/<path_to_file>"
@example "Generate a pre-signed URL valid for a specific lifetime" "aws s3 presign s3://<bucket_name>/<path_to_file> --expires-in <duration_in_seconds>"
@example "Display help" "aws s3 presign help"
export extern "aws s3 presign" [
    uri: s3-uri  # s3://bucket/key
    --expires-in: int@[300 900 3600 43200 86400 604800]  # Seconds until the URL expires (default 3600)
    --upload-id: string  # Multipart upload of the part
    --part-number: int  # The part, for a URL of one part
]

# Configure a bucket as a website
@complete aws-completer
@example "Configure a bucket as a static website" "aws s3 website <s3_bucket-name> --index-document <index_html>"
@example "Configure an error page for the website" "aws s3 website <s3_bucket-name> --index-document <index_html> --error-document <error_html>"
export extern "aws s3 website" [
    uri: s3-bucket-uri  # s3://bucket
    --index-document: string  # Suffix of index documents, such as index.html
    --error-document: string  # Key of the error document
]

# --- s3api ----------------------------------------------------------------------------------------

# S3 API operations
@complete aws-completer
@example "Create bucket in a specific region" "aws s3api create-bucket --bucket <bucket_name> --region <region> --create-bucket-configuration LocationConstraint=<region>"
@example "Delete a bucket" "aws s3api delete-bucket --bucket <bucket_name>"
@example "List the objects inside of a bucket and only show each object's key and size" "aws s3api list-objects --bucket <bucket_name> --query '<Contents_Key_Key_Size_Size>}'"
@example "Apply an Amazon S3 bucket policy to a specified bucket" "aws s3api put-bucket-policy --bucket <bucket_name> --policy file://<path_to_bucket_policy_json>"
@example "Download the Amazon S3 bucket policy from a specified bucket" "aws s3api get-bucket-policy --bucket <bucket_name> --query Policy --output <json_table_text_yaml_yaml-stream> o> <path_to_bucket_policy>"
export extern "aws s3api" [
    operation?: string@aws-operations.operation(service: s3api)  # The operation to run
    ...parameters: string  # The operation's parameters
]

# List the buckets
@complete aws-completer
export extern "aws s3api list-buckets" [
    --prefix: string  # Only buckets whose names start with this
    --bucket-region: string@$AWS_REGIONS  # Only buckets in this region
    ...aws-input-flags
    ...aws-paging-flags
]

# List the objects of a bucket
@complete aws-completer
export extern "aws s3api list-objects-v2" [
    --bucket: string@aws-buckets.bucket  # Bucket name
    --prefix: string  # Only keys that start with this
    --delimiter: string  # Group keys up to this character, such as /
    --start-after: string  # Start after this key
    --[no-]fetch-owner  # Show the owner of each object
    --request-payer: string@[requester]  # Confirm that you pay for a requester-pays bucket
    ...aws-input-flags
    ...aws-paging-flags
]

# Download an object
@complete aws-completer
@example "Download object from a bucket (The output file is always the last argument)" "aws s3api get-object --bucket <bucket_name> --key <object_key> <path_to_output_file>"
export extern "aws s3api get-object" [
    outfile: path  # File to write the object to
    --bucket: string@aws-buckets.bucket  # Bucket name
    --key: string  # Object key
    --version-id: string  # Version of the object
    --range: string  # Byte range, such as bytes=0-1023
    --checksum-mode: string@[ENABLED]  # Verify the checksum of the object
    ...aws-input-flags
]

# Upload an object
@complete aws-completer
@example "Add an object to a bucket" "aws s3api put-object --bucket <bucket_name> --key <object_key> --body <path_to_file>"
export extern "aws s3api put-object" [
    --bucket: string@aws-buckets.bucket  # Bucket name
    --key: string  # Object key
    --body: path  # File to upload
    --content-type: string  # Content type
    --acl: string@$AWS_S3_ACLS  # Canned ACL
    --storage-class: string@$AWS_S3_STORAGE_CLASSES  # Storage class
    --tagging: string  # Tags, such as k1=v1&k2=v2
    --checksum-algorithm: string@$AWS_S3_CHECKSUMS  # Checksum of the upload
    ...aws-input-flags
]

# Delete an object
@complete aws-completer
export extern "aws s3api delete-object" [
    --bucket: string@aws-buckets.bucket  # Bucket name
    --key: string  # Object key
    --version-id: string  # Version of the object
    ...aws-input-flags
]

# Show the metadata of an object
@complete aws-completer
export extern "aws s3api head-object" [
    --bucket: string@aws-buckets.bucket  # Bucket name
    --key: string  # Object key
    --version-id: string  # Version of the object
    --checksum-mode: string@[ENABLED]  # Show the checksum of the object
    ...aws-input-flags
]

# --- sts ------------------------------------------------------------------------------------------

# Security Token Service
@complete aws-completer
export extern "aws sts" [
    operation?: string@aws-operations.operation(service: sts)  # The operation to run
    ...parameters: string  # The operation's parameters
]

# Return details about the calling identity
@complete aws-completer
export extern "aws sts get-caller-identity" [
    ...aws-input-flags
]

# Return temporary credentials for a role
@complete aws-completer
@example "Get temporary security credentials to access specific AWS resources" "aws sts assume-role --role-arn <aws_role_arn>"
export extern "aws sts assume-role" [
    --role-arn: string@aws-iam-roles.arn  # ARN of the role to assume
    --role-session-name: string  # Name of the session
    --duration-seconds: int@[900 3600 7200 14400 43200]  # Session duration
    --serial-number: string  # MFA device serial number or ARN
    --token-code: string  # MFA code
    --external-id: string  # External id the role requires
    --policy: string  # Inline session policy (JSON)
    --policy-arns: ...string  # Managed session policies
    --tags: ...aws-tag  # Session tags (Key=k,Value=v ...)
    --transitive-tag-keys: ...string  # Session tags that pass on to chained roles
    --source-identity: string  # Source identity of the session
    ...aws-input-flags
]

# Return temporary credentials for the user
@complete aws-completer
export extern "aws sts get-session-token" [
    --duration-seconds: int@[900 3600 43200 129600]  # Session duration
    --serial-number: string  # MFA device serial number or ARN
    --token-code: string  # MFA code
    ...aws-input-flags
]

# Assume a role with an OIDC token
@complete aws-completer
export extern "aws sts assume-role-with-web-identity" [
    --role-arn: string@aws-iam-roles.arn  # ARN of the role to assume
    --role-session-name: string  # Name of the session
    --web-identity-token: string  # OIDC or OAuth 2.0 token
    --provider-id: string  # Domain of the OAuth provider
    --policy: string  # Inline session policy (JSON)
    --duration-seconds: int@[900 3600 7200 14400 43200]  # Session duration
    ...aws-input-flags
]

# --- iam ------------------------------------------------------------------------------------------

# Identity and Access Management
@complete aws-completer
@example "List policies" "aws iam list-policies"
@example "List groups" "aws iam list-groups"
@example "Get users in a group" "aws iam get-group --group-name <group_name>"
@example "Describe an IAM policy" "aws iam get-policy --policy-arn arn:aws:iam::aws:policy/<policy_name>"
@example "List access keys" "aws iam list-access-keys"
@example "List access keys for a specific user" "aws iam list-access-keys --user-name <user_name>"
@example "Display help" "aws iam help"
@example "Use auto prompt to help with a command" "aws iam create-user --cli-auto-prompt"
export extern "aws iam" [
    operation?: string@aws-operations.operation(service: iam)  # The operation to run
    ...parameters: string  # The operation's parameters
]

# List users
@complete aws-completer
export extern "aws iam list-users" [
    --path-prefix: string  # Only users under this path
    ...aws-input-flags
    ...aws-paging-flags
]

# Show a user
@complete aws-completer
export extern "aws iam get-user" [
    --user-name: string@aws-iam-users.user  # User (yourself if omitted)
    ...aws-input-flags
]

# List roles
@complete aws-completer
export extern "aws iam list-roles" [
    --path-prefix: string  # Only roles under this path
    ...aws-input-flags
    ...aws-paging-flags
]

# Show a role
@complete aws-completer
export extern "aws iam get-role" [
    --role-name: string@aws-iam-roles.role  # Role
    ...aws-input-flags
]

# Attach a managed policy to a role
@complete aws-completer
export extern "aws iam attach-role-policy" [
    --role-name: string@aws-iam-roles.role  # Role
    --policy-arn: string  # ARN of the managed policy
    ...aws-input-flags
]

# --- ec2 ------------------------------------------------------------------------------------------

# Elastic Compute Cloud
@complete aws-completer
@example "Display information about all EC2 volumes" "aws ec2 describe-volumes"
@example "Delete an EC2 volume" "aws ec2 delete-volume --volume-id <volume_id>"
@example "Create a snapshot from an EC2 volume" "aws ec2 create-snapshot --volume-id <volume_id>"
@example "List available AMIs (Amazon Machine Images)" "aws ec2 describe-images"
@example "Show list of all available EC2 commands" "aws ec2 help"
@example "Display help for specific EC2 subcommand" "aws ec2 <subcommand> help"
export extern "aws ec2" [
    operation?: string@aws-operations.operation(service: ec2)  # The operation to run
    ...parameters: string  # The operation's parameters
]

# Describe EC2 instances
@complete aws-completer
@example "Display information about a specific instance" "aws ec2 describe-instances --instance-ids <instance_id>"
@example "Describe instances in the current account" "aws ec2 describe-instances --instance-ids i-01234567"
@example "List public IP addresses of instances" 'aws ec2 describe-instances  --query "Reservations[*].Instances[*].PublicIpAddress"  --output=text'
export extern "aws ec2 describe-instances" [
    --instance-ids: ...string@aws-ec2-instances.instance  # Instance ids
    --filters: ...aws-filter  # Filters (Name=...,Values=...)
    --[no-]dry-run  # Check permissions without making the request
    ...aws-input-flags
    ...aws-paging-flags
]

# Start stopped instances
@complete aws-completer
@example "Start instance with the specified ID" "aws ec2 start-instances --instance-ids i-12345678c"
export extern "aws ec2 start-instances" [
    --instance-ids: ...string@aws-ec2-instances.instance(state: stopped)  # Instance ids
    --additional-info: string  # Reserved
    --[no-]dry-run  # Check permissions without making the request
    ...aws-input-flags
]

# Stop running instances
@complete aws-completer
@at-most-one [--force --hibernate]
export extern "aws ec2 stop-instances" [
    --instance-ids: ...string@aws-ec2-instances.instance(state: running)  # Instance ids
    --[no-]hibernate  # Hibernate the instances
    --[no-]force  # Force the instances to stop
    --[no-]skip-os-shutdown  # Stop without a graceful OS shutdown
    --[no-]dry-run  # Check permissions without making the request
    ...aws-input-flags
]

# Reboot instances
@complete aws-completer
export extern "aws ec2 reboot-instances" [
    --instance-ids: ...string@aws-ec2-instances.instance(state: running)  # Instance ids
    --[no-]dry-run  # Check permissions without making the request
    ...aws-input-flags
]

# Terminate instances
@complete aws-completer
export extern "aws ec2 terminate-instances" [
    --instance-ids: ...string@aws-ec2-instances.instance  # Instance ids
    --[no-]skip-os-shutdown  # Terminate without a graceful OS shutdown
    --[no-]dry-run  # Check permissions without making the request
    ...aws-input-flags
]

# Launch EC2 instances
@complete aws-completer
export extern "aws ec2 run-instances" [
    --image-id: string  # AMI id
    --instance-type: string@$AWS_INSTANCE_TYPES  # Instance type
    --key-name: string@aws-ec2-key-pairs.key_name  # Key pair
    --count: string  # Number of instances (min[:max])
    --subnet-id: string@aws-ec2-subnets.subnet  # Subnet to launch in
    --security-group-ids: ...string@aws-ec2-security-groups.group_id  # Security groups
    --security-groups: ...string@aws-ec2-security-groups.group_name  # Security group names (default VPC)
    --user-data: string  # User data (text or file://path)
    --iam-instance-profile: string  # Instance profile (Name=... or Arn=...)
    --tag-specifications: ...string  # Tags for the instances and volumes
    --block-device-mappings: ...string  # Volumes (JSON or file://path)
    --placement: string  # Placement (AvailabilityZone=...,...)
    --private-ip-address: string  # Primary private IPv4 address
    --metadata-options: string  # Instance metadata options (HttpTokens=required,...)
    --instance-initiated-shutdown-behavior: string@[stop terminate]  # What a shutdown from the instance does
    --launch-template: string  # Launch template (LaunchTemplateName=...,Version=...)
    --client-token: string  # Idempotency token
    --[no-]associate-public-ip-address  # Assign a public IPv4 address
    --[no-]ebs-optimized  # EBS-optimized instances
    --[no-]disable-api-termination  # Protect the instances from termination
    --[no-]dry-run  # Check permissions without making the request
    ...aws-input-flags
]

# Tag resources
@complete aws-completer
export extern "aws ec2 create-tags" [
    --resources: ...string  # Resource ids
    --tags: ...aws-tag  # Tags (Key=k,Value=v ...)
    --[no-]dry-run  # Check permissions without making the request
    ...aws-input-flags
]

# Show security groups
@complete aws-completer
export extern "aws ec2 describe-security-groups" [
    --group-ids: ...string@aws-ec2-security-groups.group_id  # Security group ids
    --group-names: ...string@aws-ec2-security-groups.group_name  # Security group names
    --filters: ...aws-filter  # Filters (Name=...,Values=...)
    --[no-]dry-run  # Check permissions without making the request
    ...aws-input-flags
    ...aws-paging-flags
]

# Show VPCs
@complete aws-completer
export extern "aws ec2 describe-vpcs" [
    --vpc-ids: ...string@aws-ec2-vpcs.vpc  # VPC ids
    --filters: ...aws-filter  # Filters (Name=...,Values=...)
    --[no-]dry-run  # Check permissions without making the request
    ...aws-input-flags
    ...aws-paging-flags
]

# Show subnets
@complete aws-completer
export extern "aws ec2 describe-subnets" [
    --subnet-ids: ...string@aws-ec2-subnets.subnet  # Subnet ids
    --filters: ...aws-filter  # Filters (Name=...,Values=...)
    --[no-]dry-run  # Check permissions without making the request
    ...aws-input-flags
    ...aws-paging-flags
]

# --- ssm ------------------------------------------------------------------------------------------

# Systems Manager
@complete aws-completer
@example "Check command invocations on an instance" 'aws ssm list-command-invocations --instance-id "<instance_id>"'
@example "Check command output for a specific command invocation" 'aws ssm list-command-invocations --command-id "<command_id>" --details'
export extern "aws ssm" [
    operation?: string@aws-operations.operation(service: ssm)  # The operation to run
    ...parameters: string  # The operation's parameters
]

# Start a Session Manager session
@complete aws-completer
@example "Start an interactive session with an instance" 'aws ssm start-session --target "<instance_id>"'
@example "Start a port forwarding session to a remote host" r#'aws ssm start-session --target "<instance_id>" --document-name "AWS-StartPortForwardingSessionToRemoteHost" --parameters '{"portNumber":["<remote_port>"],"localPortNumber":["<local_port>"]}''#
export extern "aws ssm start-session" [
    --target: string@aws-ec2-instances.instance(state: running)  # Managed instance id
    --document-name: string@[AWS-StartPortForwardingSession AWS-StartPortForwardingSessionToRemoteHost AWS-StartInteractiveCommand AWS-StartSSHSession AWS-StartNonInteractiveCommand]  # Session document
    --parameters: string  # Document parameters (JSON or shorthand)
    --reason: string  # Reason for the session
    ...aws-input-flags
]

# Read one parameter
@complete aws-completer
export extern "aws ssm get-parameter" [
    --name: string@aws-ssm-parameters.parameter  # Parameter name or ARN
    --[no-]with-decryption  # Decrypt SecureString values
    ...aws-input-flags
]

# Read parameters
@complete aws-completer
export extern "aws ssm get-parameters" [
    --names: ...string@aws-ssm-parameters.parameter  # Parameter names or ARNs
    --[no-]with-decryption  # Decrypt SecureString values
    ...aws-input-flags
]

# Read a parameter hierarchy
@complete aws-completer
export extern "aws ssm get-parameters-by-path" [
    --path: string  # Hierarchy, such as /prod/app/
    --[no-]recursive  # Every level under the path
    --parameter-filters: ...string  # Filters (Key=...,Option=...,Values=...)
    --[no-]with-decryption  # Decrypt SecureString values
    ...aws-input-flags
    ...aws-paging-flags
]

# Write a parameter
@complete aws-completer
export extern "aws ssm put-parameter" [
    --name: string  # Parameter name
    --value: string  # Parameter value
    --type: string@[String StringList SecureString]  # Parameter type
    --key-id: string@aws-kms-aliases.key_id  # KMS key for a SecureString
    --[no-]overwrite  # Overwrite an existing parameter
    --tier: string@[Standard Advanced Intelligent-Tiering]  # Parameter tier
    --data-type: string@[text aws:ec2:image aws:ssm:integration]  # Data type of the value
    --allowed-pattern: string  # Regular expression the value must match
    --policies: string  # Parameter policies (JSON)
    --tags: ...aws-tag  # Tags (Key=k,Value=v ...)
    --description: string  # Description
    ...aws-input-flags
]

# Run a command on instances
@complete aws-completer
@example "Run commands on instances" r#'aws ssm send-command --instance-ids <instance_id1> <instance_id2> --document-name "AWS-RunShellScript" --parameters 'commands=["<command>"]''#
export extern "aws ssm send-command" [
    --document-name: string  # Document to run, such as AWS-RunShellScript
    --instance-ids: ...string@aws-ec2-instances.instance  # Instance ids
    --targets: ...aws-target  # Targets (Key=tag:Env,Values=prod ...)
    --parameters: string  # Document parameters (JSON or shorthand)
    --comment: string  # Comment
    --output-s3-bucket-name: string@aws-buckets.bucket  # Bucket to write the output to
    --output-s3-key-prefix: string  # Key prefix of the output
    ...aws-input-flags
]

# --- eks ------------------------------------------------------------------------------------------

# Elastic Kubernetes Service
@complete aws-completer
@example "Create an EKS Cluster" "aws eks create-cluster --name <cluster_name> --role-arn <eks_service_role_arn> --resources-vpc-config subnetIds=<subnet_ids>,securityGroupIds=<security_group_ids>"
@example "Delete an EKS Cluster" "aws eks delete-cluster --name <cluster_name>"
@example "List nodegroups in an EKS cluster" "aws eks list-nodegroups --cluster-name <cluster_name>"
@example "Describe nodegroup details" "aws eks describe-nodegroup --cluster-name <cluster_name> --nodegroup-name <nodegroup_name>"
export extern "aws eks" [
    operation?: string@aws-operations.operation(service: eks)  # The operation to run
    ...parameters: string  # The operation's parameters
]

# Configure kubectl to connect to an EKS cluster
@complete aws-completer
@example "Update kubeconfig to connect to the EKS Cluster" "aws eks update-kubeconfig --name <cluster_name>"
export extern "aws eks update-kubeconfig" [
    --name: string@aws-eks-clusters.cluster  # Cluster name
    --kubeconfig: path  # Kubeconfig file to write
    --role-arn: string@aws-iam-roles.arn  # Role to assume for authentication
    --assume-role-arn: string@aws-iam-roles.arn  # Role to assume for reading the cluster
    --proxy-url: string  # Proxy to reach the cluster through
    --alias: string  # Alias for the cluster context
    --user-alias: string  # Alias for the user entry
    --dry-run  # Print the merged kubeconfig instead of writing it
    --verbose  # Print more detailed output
]

# List clusters
@complete aws-completer
export extern "aws eks list-clusters" [
    --include: ...string@[all]  # Include connected clusters
    ...aws-input-flags
    ...aws-paging-flags
]

# Describe an EKS cluster
@complete aws-completer
@example "Describe EKS cluster details" "aws eks describe-cluster --name <cluster_name>"
export extern "aws eks describe-cluster" [
    --name: string@aws-eks-clusters.cluster  # Cluster name
    ...aws-input-flags
]

# Get a token to authenticate with an EKS cluster
@complete aws-completer
export extern "aws eks get-token" [
    (
        --cluster-name: string@aws-eks-clusters.cluster  # Cluster name
        | --cluster-id: string  # Cluster id (local clusters on Outposts)
    )
    --role-arn: string@aws-iam-roles.arn  # Role to assume
]

# --- ecs ------------------------------------------------------------------------------------------

# Elastic Container Service
@complete aws-completer
@example "List task definitions" "aws ecs list-task-definitions"
@example "Describe a task definition" "aws ecs describe-task-definition --task-definition <task_definition>"
@example "Create a task definition or make a revision" "aws ecs register-task-definition --cli-input-json file://<path_to_file_json>"
@example "Deregister a task definition marking them INACTIVE" "aws ecs deregister-task-definition --task-definition <task_definition>:<revision_number>"
@example "Wait until one or more services to succeed" "aws ecs wait services-stable --cluster <cluster_name> --services <service_name> <service_name>"
export extern "aws ecs" [
    operation?: string@aws-operations.operation(service: ecs)  # The operation to run
    ...parameters: string  # The operation's parameters
]

# List clusters
@complete aws-completer
export extern "aws ecs list-clusters" [
    ...aws-input-flags
    ...aws-paging-flags
]

# Show clusters
@complete aws-completer
export extern "aws ecs describe-clusters" [
    --clusters: ...string@aws-ecs-clusters.cluster  # Clusters (names or ARNs)
    --include: ...string@[ATTACHMENTS CONFIGURATIONS SETTINGS STATISTICS TAGS]  # More details to include
    ...aws-input-flags
]

# List services
@complete aws-completer
@example "List services in a specific cluster" "aws ecs list-services --cluster <cluster_name>"
export extern "aws ecs list-services" [
    --cluster: string@aws-ecs-clusters.cluster  # Cluster name or ARN
    --launch-type: string@[EC2 FARGATE EXTERNAL]  # Only this launch type
    --scheduling-strategy: string@[REPLICA DAEMON]  # Only this scheduling strategy
    ...aws-input-flags
    ...aws-paging-flags
]

# Show services
@complete aws-completer
@example "Describe one or more services in a cluster" "aws ecs describe-services --services <service_name> <service_name> --cluster <cluster_name>"
export extern "aws ecs describe-services" [
    --cluster: string@aws-ecs-clusters.cluster  # Cluster name or ARN
    --services: ...string@aws-ecs-services.service  # Services (names or ARNs)
    --include: ...string@[TAGS]  # Include the tags
    ...aws-input-flags
]

# Change an ECS service
@complete aws-completer
@example "Update a service and force new deployment" "aws ecs update-service --cluster <cluster_name> --service <service_name> --task-definition <task_definition_arn> --force-new-deployment"
export extern "aws ecs update-service" [
    --cluster: string@aws-ecs-clusters.cluster  # Cluster name or ARN
    --service: string@aws-ecs-services.service  # Service name
    --desired-count: int  # Number of tasks
    --task-definition: string  # family[:revision] or ARN
    --[no-]force-new-deployment  # Start a new deployment
    --[no-]enable-execute-command  # Allow ECS Exec into the tasks
    --health-check-grace-period-seconds: int  # Seconds to ignore failing health checks
    --deployment-configuration: string  # Deployment settings
    --network-configuration: string  # Network settings
    --capacity-provider-strategy: ...string  # Capacity providers
    --platform-version: string  # Fargate platform version
    ...aws-input-flags
]

# List tasks
@complete aws-completer
export extern "aws ecs list-tasks" [
    --cluster: string@aws-ecs-clusters.cluster  # Cluster name or ARN
    --service-name: string@aws-ecs-services.service  # Only the tasks of this service
    --desired-status: string@[RUNNING PENDING STOPPED]  # Only tasks with this desired status
    --launch-type: string@[EC2 FARGATE EXTERNAL]  # Only this launch type
    ...aws-input-flags
    ...aws-paging-flags
]

# Show tasks
@complete aws-completer
export extern "aws ecs describe-tasks" [
    --cluster: string@aws-ecs-clusters.cluster  # Cluster name or ARN
    --tasks: ...string@aws-ecs-tasks.task  # Tasks (ids or ARNs)
    --include: ...string@[TAGS]  # Include the tags
    ...aws-input-flags
]

# Run a command in a running container
@complete aws-completer
export extern "aws ecs execute-command" [
    --cluster: string@aws-ecs-clusters.cluster  # Cluster name or ARN
    --task: string@aws-ecs-tasks.task  # Task id or ARN
    --container: string@aws-ecs-containers.container  # Container name
    --command: string  # Command to run
    (--interactive)  # Run interactively, the only mode there is
    ...aws-input-flags
]

# --- ecr ------------------------------------------------------------------------------------------

# Elastic Container Registry
@complete aws-completer
@example "Create a repository" "aws ecr create-repository --repository-name <repository> --image-scanning-configuration scanOnPush=<true_false> --region <region>"
@example "Delete a repository" "aws ecr delete-repository --repository-name <repository> --force"
export extern "aws ecr" [
    operation?: string@aws-operations.operation(service: ecr)  # The operation to run
    ...parameters: string  # The operation's parameters
]

# Print a token for `docker login` to ECR
@complete aws-completer
@example "Authenticate Docker with the default registry (username is AWS)" "aws ecr get-login-password --region <region> | <docker_login> --username AWS --password-stdin <aws_account_id>.dkr.ecr.<region>.amazonaws.com"
export extern "aws ecr get-login-password" []

# Show repositories
@complete aws-completer
export extern "aws ecr describe-repositories" [
    --repository-names: ...string@aws-ecr-repos.repo  # Repositories
    --registry-id: string  # Account of the registry
    ...aws-input-flags
    ...aws-paging-flags
]

# List images
@complete aws-completer
@example "List images within a repository" "aws ecr list-images --repository-name <repository>"
export extern "aws ecr list-images" [
    --repository-name: string@aws-ecr-repos.repo  # Repository
    --registry-id: string  # Account of the registry
    --filter: string  # Filter, such as tagStatus=TAGGED
    ...aws-input-flags
    ...aws-paging-flags
]

# Delete images
@complete aws-completer
@example "Delete an image from a repository" "aws ecr batch-delete-image --repository-name <repository> --image-ids imageTag=<latest>"
export extern "aws ecr batch-delete-image" [
    --repository-name: string@aws-ecr-repos.repo  # Repository
    --image-ids: ...string  # Images (imageTag=... or imageDigest=...)
    --registry-id: string  # Account of the registry
    ...aws-input-flags
]

# ECR Public
@complete aws-completer
export extern "aws ecr-public" [
    operation?: string@aws-operations.operation(service: ecr-public)  # The operation to run
    ...parameters: string  # The operation's parameters
]

# Print a token for `docker login` to ECR Public
@complete aws-completer
export extern "aws ecr-public get-login-password" []

# --- lambda ---------------------------------------------------------------------------------------

# Lambda
@complete aws-completer
@example "Display the configuration of a function" "aws lambda get-function-configuration --function-name <name>"
@example "List function aliases" "aws lambda list-aliases --function-name <name>"
@example "Display the reserved concurrency configuration for a function" "aws lambda get-function-concurrency --function-name <name>"
@example "List which AWS services can invoke the function" "aws lambda get-policy --function-name <name>"
export extern "aws lambda" [
    operation?: string@aws-operations.operation(service: lambda)  # The operation to run
    ...parameters: string  # The operation's parameters
]

# List functions
@complete aws-completer
export extern "aws lambda list-functions" [
    --function-version: string@[ALL]  # List every published version
    --master-region: string@$AWS_REGIONS  # Region of the Lambda@Edge master functions
    ...aws-input-flags
    ...aws-paging-flags
]

# Show a function
@complete aws-completer
export extern "aws lambda get-function" [
    --function-name: string@aws-lambda-functions.function  # Function name or ARN
    --qualifier: string  # Version or alias
    ...aws-input-flags
]

# Invoke a Lambda function
@complete aws-completer
@example "Run a function" "aws lambda invoke --function-name <name> <path_to_response_json>"
@example "Run a function with an input payload in JSON format" "aws lambda invoke --function-name <name> --payload <json> <path_to_response_json>"
export extern "aws lambda invoke" [
    outfile: path  # Where to write the response
    --function-name: string@aws-lambda-functions.function  # Function name, ARN or alias
    --invocation-type: string@[RequestResponse Event DryRun]  # Synchronous, asynchronous or dry run
    --log-type: string@[None Tail]  # Include the last 4 KB of the log
    --payload: string  # JSON payload (or fileb://path)
    --qualifier: string  # Version or alias
    --client-context: string  # Base64 client context
    ...aws-input-flags
]

# Deploy new code to a Lambda function
@complete aws-completer
@at-most-one [--zip-file --s3-bucket --image-uri]
export extern "aws lambda update-function-code" [
    --function-name: string@aws-lambda-functions.function  # Function name or ARN
    --zip-file: string  # Deployment package (fileb://path.zip)
    --s3-bucket: string@aws-buckets.bucket  # Bucket of the deployment package
    --s3-key: string  # Key of the deployment package
    --s3-object-version: string  # Version of the deployment package
    --image-uri: string  # Container image URI
    --[no-]publish  # Publish a new version
    --architectures: ...string@[x86_64 arm64]  # Instruction set
    --revision-id: string  # Only update this revision
    --[no-]dry-run  # Validate without deploying
    ...aws-input-flags
]

# --- logs -----------------------------------------------------------------------------------------

# CloudWatch Logs
@complete aws-completer
@example "List log groups" "aws logs list-log-groups"
@example "Export logs to an S3 bucket" "aws logs create-export-task --log-group-name <log_group_name> --from <start_time> --to <end_time> --destination <s3_bucket_name>"
export extern "aws logs" [
    operation?: string@aws-operations.operation(service: logs)  # The operation to run
    ...parameters: string  # The operation's parameters
]

# Tail the events of a log group
@complete aws-completer
@at-most-one [--log-stream-names --log-stream-name-prefix]
@example "Continuously poll logs of a CloudWatch log group" "aws logs tail <log_group_name> --follow"
@example "Tail the logs of a CloudWatch log group based on a filter" "aws logs tail <log_group_name> --filter-pattern <pattern>"
export extern "aws logs tail" [
    group_name: string@aws-log-groups.group  # The log group name or ARN
    --follow  # Keep streaming new events
    --since: string@[1m 5m 10m 30m 1h 6h 1d 1w]  # Start time (relative or ISO 8601)
    --filter-pattern: string  # Filter pattern
    --format: string@[detailed short json]  # Output format
    --log-stream-names: ...string  # Only these streams
    --log-stream-name-prefix: string  # Only streams with this prefix
]

# Start a live tail session
@complete aws-completer
@at-most-one [--log-stream-names --log-stream-name-prefixes]
@example "Stream near real-time logs from a log group" "aws logs start-live-tail --log-group-identifiers <log_group_name>"
export extern "aws logs start-live-tail" [
    --log-group-identifiers: ...string@aws-log-groups.group  # Log groups (names or ARNs)
    --log-stream-names: ...string  # Only these streams
    --log-stream-name-prefixes: ...string  # Only streams with these prefixes
    --log-event-filter-pattern: string  # Filter pattern
    --mode: string@[interactive print-only]  # Interactive, or print the events
    ...aws-input-flags
]

# List log groups
@complete aws-completer
export extern "aws logs describe-log-groups" [
    --log-group-name-prefix: string  # Only groups whose names start with this
    --log-group-name-pattern: string  # Only groups whose names contain this
    --log-group-class: string@[STANDARD INFREQUENT_ACCESS]  # Only groups of this class
    ...aws-input-flags
    ...aws-paging-flags
]

# Search log events
@complete aws-completer
export extern "aws logs filter-log-events" [
    --log-group-name: string@aws-log-groups.group  # Log group
    --log-stream-names: ...string  # Only these streams
    --log-stream-name-prefix: string  # Only streams with this prefix
    --start-time: int  # Start time (milliseconds since the epoch)
    --end-time: int  # End time (milliseconds since the epoch)
    --filter-pattern: string  # Filter pattern
    ...aws-input-flags
    ...aws-paging-flags
]

# --- cloudformation -------------------------------------------------------------------------------

# CloudFormation (infrastructure as code)
@complete aws-completer
@example "Create a stack from a template file" "aws cloudformation create-stack --stack-name <stack_name> --region <region> --template-body <file_path_to_file_yml> --profile <profile>"
@example "List all stacks" "aws cloudformation list-stacks --profile <profile>"
@example "List all running stacks" "aws cloudformation list-stacks --stack-status-filter CREATE_COMPLETE --profile <profile>"
@example "Initiate drift detection for a stack" "aws cloudformation detect-stack-drift --stack-name <stack_id> --profile <profile>"
@example "Check the drift status output of a stack using `StackDriftDetectionId` from the previous command output" "aws cloudformation describe-stack-resource-drifts --stack-name <stack_drift_detection_id> --profile <profile>"
@example "AWS cloudformation list stacks" "aws cloudformation list-stacks  --stack-status-filter [ CREATE_COMPLETE | UPDATE_COMPLETE | etc.. ]"
export extern "aws cloudformation" [
    operation?: string@aws-operations.operation(service: cloudformation)  # The operation to run
    ...parameters: string  # The operation's parameters
]

# Deploy a CloudFormation template, creating or updating its stack
@complete aws-completer
export extern "aws cloudformation deploy" [
    --template-file: path  # Template file
    --stack-name: string@aws-cfn-stacks.stack  # Stack name
    --parameter-overrides: ...aws-pair  # Key=Value pairs
    --capabilities: ...string@[CAPABILITY_IAM CAPABILITY_NAMED_IAM CAPABILITY_AUTO_EXPAND]  # Capabilities
    --s3-bucket: string@aws-buckets.bucket  # Bucket for templates over 51 KB
    --s3-prefix: string  # Prefix of the uploaded template
    --kms-key-id: string@aws-kms-aliases.key_id  # KMS key for the uploaded template
    --no-execute-changeset  # Create the change set without executing it
    --[no-]fail-on-empty-changeset  # Fail when there are no changes
    --[no-]disable-rollback  # Keep the resources when the deployment fails
    --role-arn: string@aws-iam-roles.arn  # Service role for CloudFormation
    --notification-arns: ...string@aws-sns-topics.topic_arn  # SNS topics for stack events
    --tags: ...aws-pair  # Stack tags (Key=Value ...)
    --force-upload  # Upload the template even if unchanged
]

# Upload local artifacts and rewrite the template
@complete aws-completer
export extern "aws cloudformation package" [
    --template-file: path  # Template whose local paths to upload
    --s3-bucket: string@aws-buckets.bucket  # Bucket to upload to
    --s3-prefix: string  # Prefix of the uploads
    --kms-key-id: string@aws-kms-aliases.key_id  # KMS key for the uploads
    --output-template-file: path  # File to write the packaged template to
    --use-json  # Write JSON instead of YAML
    --force-upload  # Upload even if unchanged
    --metadata: string  # Metadata of the uploads
]

# Show stacks
@complete aws-completer
@example "Check the status of a stack" "aws cloudformation describe-stacks --stack-name <stack_id> --profile <profile>"
export extern "aws cloudformation describe-stacks" [
    --stack-name: string@aws-cfn-stacks.stack  # Stack name or id (every stack if omitted)
    ...aws-input-flags
    ...aws-paging-flags
]

# Delete a stack
@complete aws-completer
@example "Delete a stack" "aws cloudformation delete-stack --stack-name <stack_name> --profile <profile>"
export extern "aws cloudformation delete-stack" [
    --stack-name: string@aws-cfn-stacks.stack  # Stack name or id
    --retain-resources: ...string  # Resources to keep (logical ids)
    --role-arn: string@aws-iam-roles.arn  # Service role for CloudFormation
    --deletion-mode: string@[STANDARD FORCE_DELETE_STACK]  # How to delete the stack
    ...aws-input-flags
]

# Validate a template
@complete aws-completer
@at-most-one [--template-body --template-url]
export extern "aws cloudformation validate-template" [
    --template-body: string  # Template (text, or file://path)
    --template-url: string  # URL of the template in S3
    ...aws-input-flags
]

# --- rds ------------------------------------------------------------------------------------------

# Relational Database Service
@complete aws-completer
@example "Display help for a specific RDS subcommand" "aws rds <subcommand> help"
@example "Stop instance" "aws rds stop-db-instance --db-instance-identifier <instance_identifier>"
@example "Start instance" "aws rds start-db-instance --db-instance-identifier <instance_identifier>"
@example "Modify an RDS instance" "aws rds modify-db-instance --db-instance-identifier <instance_identifier> <parameters> --apply-immediately"
@example "Apply updates to an RDS instance" "aws rds apply-pending-maintenance-action --resource-identifier <database_arn> --apply-action <system-update> --opt-in-type <immediate>"
@example "Change an instance identifier" "aws rds modify-db-instance --db-instance-identifier <old_instance_identifier> --new-db-instance-identifier <new_instance_identifier>"
@example "Reboot an instance" "aws rds reboot-db-instance --db-instance-identifier <instance_identifier>"
@example "Delete an instance" "aws rds delete-db-instance --db-instance-identifier <instance_identifier> --final-db-snapshot-identifier <snapshot_identifier> --delete-automated-backups"
export extern "aws rds" [
    operation?: string@aws-operations.operation(service: rds)  # The operation to run
    ...parameters: string  # The operation's parameters
]

# Show DB instances
@complete aws-completer
export extern "aws rds describe-db-instances" [
    --db-instance-identifier: string@aws-rds-instances.db_instance  # Database instance
    ...aws-input-flags
    ...aws-paging-flags
]

# Show DB clusters
@complete aws-completer
export extern "aws rds describe-db-clusters" [
    --db-cluster-identifier: string  # Database cluster
    ...aws-input-flags
    ...aws-paging-flags
]

# --- dynamodb -------------------------------------------------------------------------------------

# DynamoDB
@complete aws-completer
@example "Create a table" "aws dynamodb create-table --table-name <table_name> --attribute-definitions <AttributeName_S_AttributeType_S> --key-schema <AttributeName_S_KeyType_HASH> --provisioned-throughput <ReadCapacityUnits_5_WriteCapacityUnits_5>"
@example "Add an item to a table" "aws dynamodb put-item --table-name <table_name> --item '<AttributeName_S_value>}'"
@example "Retrieve an item from a table" "aws dynamodb get-item --table-name <table_name> --key '<ID_N_1>}'"
@example "Update an item in the table" r#'aws dynamodb update-item --table-name <table_name> --key '<ID_N_1>}' --update-expression "<SET_Name_n>" --expression-attribute-values '<n_S_Jane>}''#
@example "Delete an item from the table" "aws dynamodb delete-item --table-name <table_name> --key '<ID_N_1>}'"
@example "Get an interactive wizard for an AWS resource" "aws dynamodb wizard <new_table>"
@example "Generate a JSON CLI Skeleton (useful for infrastructure as code)" "aws dynamodb update-table --generate-cli-skeleton"
export extern "aws dynamodb" [
    operation?: string@aws-operations.operation(service: dynamodb)  # The operation to run
    ...parameters: string  # The operation's parameters
]

# List tables
@complete aws-completer
@example "List AWS resources in a region and output in YAML" "aws dynamodb list-tables --region <us-east-1> --output yaml"
export extern "aws dynamodb list-tables" [
    ...aws-input-flags
    ...aws-paging-flags
]

# Show a table
@complete aws-completer
@example "Get details about a specific table" "aws dynamodb describe-table --table-name <table_name>"
export extern "aws dynamodb describe-table" [
    --table-name: string@aws-dynamodb-tables.table_name  # Table
    ...aws-input-flags
]

# Read every item
@complete aws-completer
@example "Scan items in the table" "aws dynamodb scan --table-name <table_name>"
export extern "aws dynamodb scan" [
    --table-name: string@aws-dynamodb-tables.table_name  # Table
    --index-name: string  # Secondary index
    --filter-expression: string  # Filter expression
    --projection-expression: string  # Attributes to read
    --expression-attribute-names: string  # Substitutions of #names (JSON)
    --expression-attribute-values: string  # Values of :placeholders (JSON)
    --select: string@[ALL_ATTRIBUTES ALL_PROJECTED_ATTRIBUTES COUNT SPECIFIC_ATTRIBUTES]  # What to return
    --[no-]consistent-read  # Read consistently
    ...aws-input-flags
    ...aws-paging-flags
]

# Read items by key
@complete aws-completer
export extern "aws dynamodb query" [
    --table-name: string@aws-dynamodb-tables.table_name  # Table
    --index-name: string  # Secondary index
    --key-condition-expression: string  # Key condition
    --filter-expression: string  # Filter expression
    --projection-expression: string  # Attributes to read
    --expression-attribute-names: string  # Substitutions of #names (JSON)
    --expression-attribute-values: string  # Values of :placeholders (JSON)
    --[no-]scan-index-forward  # Sort ascending (descending with --no-)
    --[no-]consistent-read  # Read consistently
    ...aws-input-flags
    ...aws-paging-flags
]

# --- sqs and sns ----------------------------------------------------------------------------------

# Simple Queue Service
@complete aws-completer
@example "Display the URL of a specific queue" "aws sqs get-queue-url --queue-name <queue_name>"
@example "Create a queue with specific attributes from a file in JSON format" "aws sqs create-queue --queue-name <queue_name> --attributes <file_path_to_attributes_file_json>"
@example "Delete the specified message from a queue" "aws sqs delete-message --queue-url <https_queue_url> --receipt-handle <receipt_handle>"
@example "Delete a specific queue" "aws sqs delete-queue --queue-url https://sqs.<region>.amazonaws.com/<queue_name>"
@example "Enable a specific AWS account to send messages to queue" "aws sqs add-permission --queue-url https://sqs.<region>.amazonaws.com/<queue_name> --label <permission_name> --aws-account-ids <account_id> --actions SendMessage"
export extern "aws sqs" [
    operation?: string@aws-operations.operation(service: sqs)  # The operation to run
    ...parameters: string  # The operation's parameters
]

# List queues
@complete aws-completer
export extern "aws sqs list-queues" [
    --queue-name-prefix: string  # Only queues whose names start with this
    ...aws-input-flags
    ...aws-paging-flags
]

# Send a message
@complete aws-completer
@example "Send a specific message to a queue" 'aws sqs send-message --queue-url https://sqs.<region>.amazonaws.com/<queue_name> --message-body "<message_body>" --delay-seconds <delay> --message-attributes <file_path_to_attributes_file_json>'
export extern "aws sqs send-message" [
    --queue-url: string@aws-sqs-queues.queue_url  # Queue URL
    --message-body: string  # The message
    --delay-seconds: int  # Delay in seconds (0 to 900)
    --message-group-id: string  # Message group (FIFO queues)
    --message-deduplication-id: string  # Deduplication id (FIFO queues)
    ...aws-input-flags
]

# Receive messages
@complete aws-completer
export extern "aws sqs receive-message" [
    --queue-url: string@aws-sqs-queues.queue_url  # Queue URL
    --max-number-of-messages: int  # Most messages to receive (1 to 10)
    --wait-time-seconds: int  # Seconds to wait for messages (0 to 20)
    --visibility-timeout: int  # Seconds the messages stay hidden
    ...aws-input-flags
]

# Delete every message
@complete aws-completer
@example "Delete all messages from the specified queue" "aws sqs purge-queue --queue-url https://sqs.<region>.amazonaws.com/<queue_name>"
export extern "aws sqs purge-queue" [
    --queue-url: string@aws-sqs-queues.queue_url  # Queue URL
    ...aws-input-flags
]

# Simple Notification Service
@complete aws-completer
@example "List all objects of a specific type" "aws sns list-<origination-numbers_phone-numbers-opted-out_platform-applications_sms-sandbox-phone-numbers_subscriptions_topics>"
@example "Create a topic with a specific name and show its Amazon Resource Name (ARN)" "aws sns create-topic --name <name>"
@example "Delete the subscription with a specific ARN from its topic" "aws sns unsubscribe --subscription-arn <subscription_ARN>"
@example "Create a platform endpoint" "aws sns create-platform-endpoint --platform-application-arn <platform_application_ARN> --token <token>"
@example "Add a statement to a topic's access control policy" "aws sns add-permission --topic-arn <topic_ARN> --label <topic_label> --aws-account-id <account_id> --action-name <AddPermission_CreatePlatformApplication_DeleteEndpoint_GetDataProtectionPolicy_GetEndpointAttributes_Subscribe>"
@example "Add a tag to the topic with a specific ARN" "aws sns tag-resource --resource-arn <topic_ARN> --tags <Key_tag1_key> <Key_tag2_key_Value_tag2_value>"
export extern "aws sns" [
    operation?: string@aws-operations.operation(service: sns)  # The operation to run
    ...parameters: string  # The operation's parameters
]

# List topics
@complete aws-completer
export extern "aws sns list-topics" [
    ...aws-input-flags
    ...aws-paging-flags
]

# Publish a message
@complete aws-completer
@example "Publish a message to a specific topic or phone number and show the message ID" "aws sns publish <--topic-arn_arn_aws_sns_us-west-2_123456789012_topic-name_--phone-number_1-555-555-0100> --message file://<path_to_file>"
export extern "aws sns publish" [
    --topic-arn: string@aws-sns-topics.topic_arn  # Topic ARN
    --target-arn: string  # Endpoint ARN
    --phone-number: string  # Phone number (E.164)
    --message: string  # The message
    --subject: string  # Subject
    ...aws-input-flags
]

# Subscribe an endpoint
@complete aws-completer
@example "Subscribe an email address to the topic with a specific ARN and show the subscription ARN" "aws sns subscribe --topic-arn <topic_ARN> --protocol email --notification-endpoint <email>"
export extern "aws sns subscribe" [
    --topic-arn: string@aws-sns-topics.topic_arn  # Topic ARN
    --protocol: string@[http https email email-json sms sqs application lambda firehose]  # Protocol of the endpoint
    --notification-endpoint: string  # Endpoint: URL, ARN, address or number
    ...aws-input-flags
]

# --- route53, kms, secretsmanager and emr ---------------------------------------------------------

# Route 53 (DNS)
@complete aws-completer
@example "Create a new, public zone using a request identifier to retry the operation safely" "aws route53 create-hosted-zone --name <name> --caller-reference <request_identifier>"
@example "Delete a zone (if the zone has non-defaults SOA and NS records the command will fail)" "aws route53 delete-hosted-zone --id <zone_id>"
@example "Test DNS resolving by Amazon servers of a given zone" "aws route53 test-dns-answer --hosted-zone-id <zone_id> --record-name <name> --record-type <type>"
export extern "aws route53" [
    operation?: string@aws-operations.operation(service: route53)  # The operation to run
    ...parameters: string  # The operation's parameters
]

# List hosted zones
@complete aws-completer
export extern "aws route53 list-hosted-zones" [
    ...aws-input-flags
    ...aws-paging-flags
]

# List the records of a zone
@complete aws-completer
@example "Show all records in a zone" "aws route53 list-resource-record-sets --hosted-zone-id <zone_id>"
export extern "aws route53 list-resource-record-sets" [
    --hosted-zone-id: string@aws-route53-zones.zone_id  # Hosted zone
    --start-record-name: string  # Start at this name
    --start-record-type: string@[SOA A TXT NS CNAME MX NAPTR PTR SRV SPF AAAA CAA DS TLSA SSHFP HTTPS SVCB]  # Start at this type
    ...aws-input-flags
    ...aws-paging-flags
]

# Key Management Service
@complete aws-completer
export extern "aws kms" [
    operation?: string@aws-operations.operation(service: kms)  # The operation to run
    ...parameters: string  # The operation's parameters
]

# List keys
@complete aws-completer
export extern "aws kms list-keys" [
    ...aws-input-flags
    ...aws-paging-flags
]

# List aliases
@complete aws-completer
export extern "aws kms list-aliases" [
    --key-id: string  # Only aliases of this key
    ...aws-input-flags
    ...aws-paging-flags
]

# Encrypt data
@complete aws-completer
export extern "aws kms encrypt" [
    --key-id: string@aws-kms-aliases.key_id  # Key id, ARN or alias
    --plaintext: string  # Data to encrypt (fileb://path)
    --encryption-context: string  # Encryption context (Key=Value,...)
    ...aws-input-flags
]

# Decrypt data
@complete aws-completer
export extern "aws kms decrypt" [
    --ciphertext-blob: string  # Data to decrypt (fileb://path)
    --key-id: string@aws-kms-aliases.key_id  # Key id, ARN or alias
    --encryption-context: string  # Encryption context (Key=Value,...)
    ...aws-input-flags
]

# Secrets Manager
@complete aws-completer
@example "Delete a secret (append `--force-delete-without-recovery` to delete immediately without any recovery period)" "aws secretsmanager delete-secret --secret-id <name_arn>"
@example "View details of a secret except for secret text" "aws secretsmanager describe-secret --secret-id <name_arn>"
@example "Rotate the secret immediately using a Lambda function" "aws secretsmanager rotate-secret --secret-id <name_arn> --rotation-lambda-arn <arn_of_lambda_function>"
@example "Rotate the secret automatically every 30 days using a Lambda function" "aws secretsmanager rotate-secret --secret-id <name_arn> --rotation-lambda-arn <arn_of_lambda_function> --rotation-rules AutomaticallyAfterDays=30"
export extern "aws secretsmanager" [
    operation?: string@aws-operations.operation(service: secretsmanager)  # The operation to run
    ...parameters: string  # The operation's parameters
]

# Read the value of a secret
@complete aws-completer
@at-most-one [--version-id --version-stage]
@example "Retrieve the value of a secret (to get the latest version of the secret omit `--version-stage`)" "aws secretsmanager get-secret-value --secret-id <name_arn> --version-stage <version_of_secret>"
export extern "aws secretsmanager get-secret-value" [
    --secret-id: string@aws-secrets.secret  # Secret name or ARN
    --version-id: string  # Version id
    --version-stage: string@[AWSCURRENT AWSPREVIOUS AWSPENDING]  # Version stage
    ...aws-input-flags
]

# List secrets
@complete aws-completer
@example "List all secrets but only show the secret names and ARNs (easy to view)" "aws secretsmanager list-secrets --query 'SecretList[*].{Name: Name, ARN: ARN}'"
export extern "aws secretsmanager list-secrets" [
    --[no-]include-planned-deletion  # Include secrets scheduled for deletion
    --sort-order: string@[asc desc]  # Sort order
    ...aws-input-flags
    ...aws-paging-flags
]

# Create a secret
@complete aws-completer
@at-most-one [--secret-string --secret-binary]
@example "Create a secret" r#'aws secretsmanager create-secret --name <name> --description "<secret_description>" --secret-string '<secret>''#
export extern "aws secretsmanager create-secret" [
    --name: string  # Name of the secret
    --description: string  # Description
    --kms-key-id: string@aws-kms-aliases.key_id  # KMS key id or alias
    --secret-string: string  # The secret as text or JSON (or file://path)
    --secret-binary: string  # The secret as binary (fileb://path)
    --tags: ...aws-tag  # Tags (Key=k,Value=v ...)
    ...aws-input-flags
]

# Store a new secret value
@complete aws-completer
@at-most-one [--secret-string --secret-binary]
export extern "aws secretsmanager put-secret-value" [
    --secret-id: string@aws-secrets.secret  # Secret name or ARN
    --secret-string: string  # The secret as text or JSON
    --secret-binary: string  # The secret as binary (fileb://path)
    --version-stages: ...string  # Stages of the new version
    ...aws-input-flags
]

# EMR
@complete aws-completer
export extern "aws emr" [
    operation?: string@aws-operations.operation(service: emr)  # The operation to run
    ...parameters: string  # The operation's parameters
]

# List clusters
@complete aws-completer
export extern "aws emr list-clusters" [
    --cluster-states: ...string@[STARTING BOOTSTRAPPING RUNNING WAITING TERMINATING TERMINATED TERMINATED_WITH_ERRORS]  # Only clusters in these states
    --active  # Only active clusters
    --terminated  # Only terminated clusters
    --failed  # Only failed clusters
]

# Show a cluster
@complete aws-completer
export extern "aws emr describe-cluster" [
    --cluster-id: string  # Cluster id (j-...)
]

# Terminate clusters
@complete aws-completer
export extern "aws emr terminate-clusters" [
    --cluster-ids: ...string  # Cluster ids (j-...)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
