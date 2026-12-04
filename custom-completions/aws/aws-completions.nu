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
# - The CLI takes its global options anywhere, so every extern repeats them.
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
const AWS_COLORS = [[value description];
    [auto "Color when writing to a terminal"]
    [on "Always color"]
    [off "Never color"]
]

# `--cli-binary-format` values.
const AWS_BINARY_FORMATS = [[value description];
    [base64 "Blob parameters are base64 (the v2 default)"]
    [raw-in-base64-out "Blob parameters are raw bytes; blob output stays base64 (v1 behaviour)"]
]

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
    [iam "Identity and Access Management"]
    [kinesis "Kinesis Data Streams"]
    [kms "Key Management Service"]
    [lambda "Lambda"]
    [lightsail "Lightsail"]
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
]

# The operations declared as externs below. Their names come from those externs (offered as
# subcommands), so the operation and service lists leave them out.
const AWS_ROUTED = [[service operation];
    [s3 ls] [s3 cp] [s3 mv] [s3 sync] [s3 rm] [s3 mb] [s3 rb] [s3 presign]
    [configure get] [configure set] [configure list] [configure list-profiles] [configure sso]
    [configure sso-session] [configure export-credentials] [configure import]
    [sso login] [sso logout]
    [sts get-caller-identity] [sts assume-role] [sts get-session-token]
    [ec2 describe-instances] [ec2 start-instances] [ec2 stop-instances] [ec2 reboot-instances]
    [ec2 terminate-instances] [ec2 run-instances]
    [lambda invoke] [lambda update-function-code]
    [logs tail]
    [eks update-kubeconfig] [eks describe-cluster] [eks get-token]
    [ecs update-service] [ecs execute-command]
    [ssm start-session] [ssm get-parameter] [ssm put-parameter]
    [ecr get-login-password]
    [cloudformation deploy]
    [secretsmanager get-secret-value]
]

# Keys of `aws configure get|set` (also `profile.key`).
const AWS_CONFIG_KEYS = [[value description];
    [region "Default region"]
    [output "Default output format"]
    [aws_access_key_id "Access key id"]
    [aws_secret_access_key "Secret access key"]
    [aws_session_token "Session token"]
    [cli_pager "Pager for the output (empty: none)"]
    [cli_auto_prompt "Prompt for parameters"]
    [cli_binary_format "How blob parameters are read"]
    [cli_timestamp_format "How timestamps are printed"]
    [role_arn "Role to assume"]
    [source_profile "Profile whose credentials assume role_arn"]
    [credential_source "Where the credentials that assume role_arn come from"]
    [external_id "External id for role_arn"]
    [mfa_serial "MFA device for role_arn"]
    [role_session_name "Session name for role_arn"]
    [duration_seconds "Session duration for role_arn"]
    [web_identity_token_file "OIDC token file for role_arn"]
    [credential_process "Command that prints credentials"]
    [sso_session "IAM Identity Center session"]
    [sso_account_id "IAM Identity Center account"]
    [sso_role_name "IAM Identity Center role"]
    [sso_region "IAM Identity Center region"]
    [sso_start_url "IAM Identity Center start URL"]
    [sso_registration_scopes "IAM Identity Center scopes"]
    [ca_bundle "CA certificate bundle"]
    [endpoint_url "Endpoint for every service"]
    [max_attempts "Maximum attempts per request"]
    [retry_mode "Retry strategy"]
    [use_fips_endpoint "Use FIPS endpoints"]
    [use_dualstack_endpoint "Use dual-stack endpoints"]
]

# Common EC2 instance types (`--instance-type`).
const AWS_INSTANCE_TYPES = [[value description];
    [t3.nano "2 vCPU, 0.5 GiB, burstable"]
    [t3.micro "2 vCPU, 1 GiB, burstable"]
    [t3.small "2 vCPU, 2 GiB, burstable"]
    [t3.medium "2 vCPU, 4 GiB, burstable"]
    [t3.large "2 vCPU, 8 GiB, burstable"]
    [t4g.micro "2 vCPU, 1 GiB, burstable, Graviton"]
    [t4g.small "2 vCPU, 2 GiB, burstable, Graviton"]
    [t4g.medium "2 vCPU, 4 GiB, burstable, Graviton"]
    [m7i.large "2 vCPU, 8 GiB, general purpose"]
    [m7g.large "2 vCPU, 8 GiB, general purpose, Graviton"]
    [m6i.large "2 vCPU, 8 GiB, general purpose"]
    [c7i.large "2 vCPU, 4 GiB, compute optimized"]
    [c7g.large "2 vCPU, 4 GiB, compute optimized, Graviton"]
    [c6i.large "2 vCPU, 4 GiB, compute optimized"]
    [r7i.large "2 vCPU, 16 GiB, memory optimized"]
    [r6i.large "2 vCPU, 16 GiB, memory optimized"]
    [g5.xlarge "4 vCPU, 16 GiB, NVIDIA A10G"]
    [g6.xlarge "4 vCPU, 16 GiB, NVIDIA L4"]
]

# Canned ACLs (`--acl`).
const AWS_S3_ACLS = [[value description];
    [private "Owner only (the default)"]
    [public-read "Anyone can read"]
    [public-read-write "Anyone can read and write"]
    [authenticated-read "Any AWS account can read"]
    [aws-exec-read "EC2 can read AMI bundles"]
    [bucket-owner-read "Bucket owner can read"]
    [bucket-owner-full-control "Bucket owner has full control"]
    [log-delivery-write "Log delivery can write"]
]

# Storage classes (`--storage-class`).
const AWS_S3_STORAGE_CLASSES = [[value description];
    [STANDARD "Frequent access (the default)"]
    [INTELLIGENT_TIERING "Moved between tiers by access pattern"]
    [STANDARD_IA "Infrequent access"]
    [ONEZONE_IA "Infrequent access, one availability zone"]
    [GLACIER_IR "Archive, millisecond retrieval"]
    [GLACIER "Archive, minutes to hours retrieval"]
    [DEEP_ARCHIVE "Archive, hours retrieval"]
    [REDUCED_REDUNDANCY "Reduced redundancy (deprecated)"]
    [EXPRESS_ONEZONE "S3 Express One Zone"]
]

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
def aws-config-values [key: string]: nothing -> table<value: string, description: string> {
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
    let routed = ($AWS_ROUTED | get service | uniq) ++ [help]
    $services | where service not-in $routed
}

# Operations of a service: those aws_completer lists, else the common ones, without those
# declared as externs below.
@refresh once
export def aws-operations [service: string]: nothing -> table<operation: string, description: string> {
    let known = $AWS_OPERATIONS | where service == $service | select operation description
    let listed = aws-complete-line $"aws ($service) " | where {|word| not ($word | str starts-with "-") }
    let operations = if ($listed | is-empty) {
        $known
    } else {
        $listed | each {|name| {operation: $name, description: ($known | where operation == $name | get description.0? | default "")} }
    }
    let routed = $AWS_ROUTED | where service == $service | get operation
    $operations | where operation not-in $routed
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
    bucket: string
    --dir: list<string>
    --profile: string
    --region: string
    --endpoint-url: string
]: nothing -> table<entry: string, kind: string, description: string> {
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
            state: $it.State?.Name?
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
export def aws-ec2-security-groups [--profile: string, --region: string, --endpoint-url: string]: nothing -> table<group_id: string, description: string> {
    let answer = aws-json {profile: $profile, region: $region, endpoint_url: $endpoint_url} ec2 describe-security-groups --max-items 300
    $answer.SecurityGroups? | default [] | each {|it| {group_id: $it.GroupId, description: (aws-describe [$it.GroupName? $it.VpcId?])} }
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

# IAM roles, offered by ARN.
@refresh 1min
export def aws-iam-roles [--profile: string, --endpoint-url: string]: nothing -> table<arn: string, role: string, description: string> {
    let answer = aws-json {profile: $profile, endpoint_url: $endpoint_url} iam list-roles --max-items 500
    $answer.Roles? | default [] | each {|it| {arn: $it.Arn, role: $it.RoleName, description: (aws-describe [$it.RoleName $it.Description?])} }
}

# --- Values ---------------------------------------------------------------------------------------

# `s3://bucket[/folder/.../object]`: buckets of the account, then the folders and objects under
# what is written, one folder at a time.
export type s3-uri = ["s3://" bucket: string@aws-buckets.bucket ("/" (dir: string@aws-s3-entries.entry(kind: dir) "/")* (object: string@aws-s3-entries.entry(kind: object))?)?]

# `s3://bucket` of an existing bucket.
export type s3-bucket-uri = ["s3://" bucket: string@aws-buckets.bucket ("/")?]

# `s3://bucket` of a bucket to create.
export type s3-new-bucket-uri = ["s3://" bucket: string@none]

# A local path (`-` for stdin or stdout) or an `s3://` URI.
export type s3-location = s3-uri | path

# A configuration key, optionally of a profile: `region`, `dev.region`.
type aws-config-key = [(section: string@aws-profiles.profile ".")? key: string@$AWS_CONFIG_KEYS]

# --- The CLI --------------------------------------------------------------------------------------

# Print help or the version.
export extern aws [
    (
        --help  # Show help
        | --version  # Display the version of this tool
    )
]

# Unified tool to manage your AWS services
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern aws [
    service?: string@aws-services.service  # The service to use
    ...operation_and_parameters: string@none  # The operation and its parameters
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
]

# An AWS service: operations from aws_completer; the parameters of an operation not declared
# below go to aws_completer too (the global options aren't repeated here so that they don't hide
# the operation's own parameters).
@complete aws-completer
export extern "aws <service: string@none>" [
    operation?: string@aws-operations.operation  # The operation to run
    ...parameters: string@none  # The operation's parameters
]

# The completer of the AWS CLI (`aws_completer`), asked about the `aws` command line being
# completed for everything the externs here leave open: other services' operations and
# parameters. Nothing (and nothing on stderr) when aws_completer isn't installed.
export def aws-completer [place: record]: nothing -> table<value: string, description: string> {
    let words = $place.command? | default []
    if ($words | is-empty) {
        return []
    }
    let line = ["aws"] ++ ($words | skip 1) | str join " "
    aws-complete-line $line | each {|word| {value: $word, description: ""} }
}

# --- s3 -------------------------------------------------------------------------------------------

# List S3 buckets, or the objects under a prefix
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws s3 ls" [
    uri?: s3-uri  # s3://bucket[/prefix]
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --recursive  # List every object under the prefix
    --human-readable  # Show sizes in human-readable form
    --summarize  # Show the total number and size of the objects
    --page-size: int@none  # Number of results per request
    --request-payer: string@[requester]  # Confirm that you pay for a requester-pays bucket
    --bucket-name-prefix: string@none  # Only buckets whose names start with this
    --bucket-region: string@$AWS_REGIONS  # Only buckets in this region
    --help  # Show help for this command
]

# Copy a local file or S3 object to another location
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
@at-most-one [--quiet --only-show-errors]
export extern "aws s3 cp" [
    source: s3-location  # Local path, `-` or s3://bucket/key
    destination: s3-location  # Local path, `-` or s3://bucket/key
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --dryrun  # Display the operations without running them
    --quiet  # Do not display the operations performed
    --only-show-errors  # Only display errors and warnings
    --no-progress  # Do not display transfer progress
    --recursive  # Copy every file under the directory or prefix
    --include*: string@none  # Include files matching this pattern
    --exclude*: string@none  # Exclude files matching this pattern
    --acl: string@$AWS_S3_ACLS  # Canned ACL
    --storage-class: string@$AWS_S3_STORAGE_CLASSES  # Storage class
    --sse[=]: string@[AES256 aws:kms aws:kms:dsse]  # Server-side encryption
    --sse-kms-key-id: string@none  # KMS key id for server-side encryption
    --sse-c: string@[AES256]  # Server-side encryption with a customer key
    --sse-c-key: string@none  # The customer key
    --content-type: string@none  # Content type of the uploads
    --cache-control: string@none  # Caching behavior of the uploads
    --content-disposition: string@none  # Presentation of the uploads
    --content-encoding: string@none  # Content encoding of the uploads
    --content-language: string@none  # Language of the uploads
    --expires: string@none  # When the uploads may no longer be cached
    --metadata: string@none  # Metadata, key=value,...
    --metadata-directive: string@[COPY REPLACE]  # Copy or replace the metadata of S3 copies
    --page-size: int@none  # Number of results per list request
    --[no-]follow-symlinks  # Follow symlinks (the default)
    --[no-]guess-mime-type  # Guess the content type of uploads (the default)
    --expected-size: int@none  # Expected size of a stream upload in bytes
    --request-payer: string@[requester]  # Confirm that you pay for a requester-pays bucket
    --checksum-algorithm: string@[CRC32 CRC32C SHA1 SHA256 CRC64NVME]  # Checksum of the uploads
    --help  # Show help for this command
]

# Move a local file or S3 object to another location
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
@at-most-one [--quiet --only-show-errors]
export extern "aws s3 mv" [
    source: s3-location  # Local path or s3://bucket/key
    destination: s3-location  # Local path or s3://bucket/key
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --dryrun  # Display the operations without running them
    --quiet  # Do not display the operations performed
    --only-show-errors  # Only display errors and warnings
    --no-progress  # Do not display transfer progress
    --recursive  # Move every file under the directory or prefix
    --include*: string@none  # Include files matching this pattern
    --exclude*: string@none  # Exclude files matching this pattern
    --acl: string@$AWS_S3_ACLS  # Canned ACL
    --storage-class: string@$AWS_S3_STORAGE_CLASSES  # Storage class
    --sse[=]: string@[AES256 aws:kms aws:kms:dsse]  # Server-side encryption
    --sse-kms-key-id: string@none  # KMS key id for server-side encryption
    --content-type: string@none  # Content type of the uploads
    --cache-control: string@none  # Caching behavior of the uploads
    --metadata: string@none  # Metadata, key=value,...
    --metadata-directive: string@[COPY REPLACE]  # Copy or replace the metadata of S3 copies
    --page-size: int@none  # Number of results per list request
    --[no-]follow-symlinks  # Follow symlinks (the default)
    --request-payer: string@[requester]  # Confirm that you pay for a requester-pays bucket
    --help  # Show help for this command
]

# Sync directories and S3 prefixes
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
@at-most-one [--quiet --only-show-errors]
@at-most-one [--size-only --exact-timestamps]
export extern "aws s3 sync" [
    source: s3-location  # Local directory or s3://bucket/prefix
    destination: s3-location  # Local directory or s3://bucket/prefix
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --dryrun  # Display the operations without running them
    --quiet  # Do not display the operations performed
    --only-show-errors  # Only display errors and warnings
    --no-progress  # Do not display transfer progress
    --delete  # Delete files in the destination that are not in the source
    --size-only  # Compare by size only
    --exact-timestamps  # Compare timestamps exactly
    --include*: string@none  # Include files matching this pattern
    --exclude*: string@none  # Exclude files matching this pattern
    --acl: string@$AWS_S3_ACLS  # Canned ACL
    --storage-class: string@$AWS_S3_STORAGE_CLASSES  # Storage class
    --sse[=]: string@[AES256 aws:kms aws:kms:dsse]  # Server-side encryption
    --sse-kms-key-id: string@none  # KMS key id for server-side encryption
    --content-type: string@none  # Content type of the uploads
    --cache-control: string@none  # Caching behavior of the uploads
    --metadata: string@none  # Metadata, key=value,...
    --page-size: int@none  # Number of results per list request
    --[no-]follow-symlinks  # Follow symlinks (the default)
    --request-payer: string@[requester]  # Confirm that you pay for a requester-pays bucket
    --help  # Show help for this command
]

# Delete an S3 object, or the objects under a prefix
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
@at-most-one [--quiet --only-show-errors]
export extern "aws s3 rm" [
    uri: s3-uri  # s3://bucket/key
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --recursive  # Delete every object under the prefix
    --dryrun  # Display the operations without running them
    --quiet  # Do not display the operations performed
    --only-show-errors  # Only display errors and warnings
    --include*: string@none  # Include objects matching this pattern
    --exclude*: string@none  # Exclude objects matching this pattern
    --page-size: int@none  # Number of results per list request
    --request-payer: string@[requester]  # Confirm that you pay for a requester-pays bucket
    --help  # Show help for this command
]

# Create an S3 bucket
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws s3 mb" [
    uri: s3-new-bucket-uri  # s3://bucket
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --tags*: string@none  # Tags for the bucket (Key Value)
    --help  # Show help for this command
]

# Delete an empty S3 bucket
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws s3 rb" [
    uri: s3-bucket-uri  # s3://bucket
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --force  # Delete every object first
    --help  # Show help for this command
]

# Generate a pre-signed URL for an S3 object
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws s3 presign" [
    uri: s3-uri  # s3://bucket/key
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --expires-in: int@[300 900 3600 43200 86400 604800]  # Seconds until the URL expires (default 3600)
    --help  # Show help for this command
]

# --- configure ------------------------------------------------------------------------------------

# Print a configuration value
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws configure get" [
    name: aws-config-key  # Key, optionally profile.key
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --help  # Show help for this command
]

# Set a configuration value
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws configure set" [
    name: aws-config-key  # Key, optionally profile.key
    value: string@aws-config-values  # The value
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --help  # Show help for this command
]

# Show the configuration of the profile and where each value comes from
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws configure list" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --help  # Show help for this command
]

# List the configured profiles
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws configure list-profiles" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --help  # Show help for this command
]

# Configure a profile that signs in with IAM Identity Center
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws configure sso" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --use-device-code  # Use the device code flow
    --no-browser  # Do not open a browser
    --help  # Show help for this command
]

# Configure an IAM Identity Center session
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws configure sso-session" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --help  # Show help for this command
]

# Print the resolved credentials of the profile
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws configure export-credentials" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --format: string@[process env env-no-export powershell windows-cmd]  # Output format
    --help  # Show help for this command
]

# Import credentials from a CSV file of the IAM console
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws configure import" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --csv: string@none  # The CSV file (file://path) or its contents
    --skip-invalid  # Skip invalid rows
    --profile-prefix: string@none  # Prefix for the names of the imported profiles
    --help  # Show help for this command
]

# --- sso ------------------------------------------------------------------------------------------

# Sign in to IAM Identity Center
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
@at-most-one [--sso-session --profile]
export extern "aws sso login" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --sso-session: string@aws-sso-sessions.session  # IAM Identity Center session to sign in to
    --use-device-code  # Use the device code flow
    --no-browser  # Do not open a browser
    --help  # Show help for this command
]

# Sign out of every IAM Identity Center session
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws sso logout" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --help  # Show help for this command
]

# --- sts ------------------------------------------------------------------------------------------

# Return details about the calling identity
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws sts get-caller-identity" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --cli-input-json: string@none  # Read the parameters from JSON (or file://...)
    --cli-input-yaml: string@none  # Read the parameters from YAML (or file://...)
    --generate-cli-skeleton[=]: string@[input output yaml-input]  # Print a parameter skeleton instead of calling
    --help  # Show help for this command
]

# Return temporary credentials for a role
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws sts assume-role" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --cli-input-json: string@none  # Read the parameters from JSON (or file://...)
    --cli-input-yaml: string@none  # Read the parameters from YAML (or file://...)
    --generate-cli-skeleton[=]: string@[input output yaml-input]  # Print a parameter skeleton instead of calling
    --role-arn: string@aws-iam-roles.arn  # ARN of the role to assume
    --role-session-name: string@none  # Name of the session
    --duration-seconds: int@[900 3600 7200 14400 43200]  # Session duration
    --serial-number: string@none  # MFA device serial number or ARN
    --token-code: string@none  # MFA code
    --external-id: string@none  # External id the role requires
    --policy: string@none  # Inline session policy (JSON)
    --policy-arns: string@none  # Managed session policies
    --tags: string@none  # Session tags (Key=k,Value=v ...)
    --transitive-tag-keys: string@none  # Session tags that pass on to chained roles
    --source-identity: string@none  # Source identity of the session
    --help  # Show help for this command
]

# Return temporary credentials for the user
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws sts get-session-token" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --cli-input-json: string@none  # Read the parameters from JSON (or file://...)
    --cli-input-yaml: string@none  # Read the parameters from YAML (or file://...)
    --generate-cli-skeleton[=]: string@[input output yaml-input]  # Print a parameter skeleton instead of calling
    --duration-seconds: int@[900 3600 43200 129600]  # Session duration
    --serial-number: string@none  # MFA device serial number or ARN
    --token-code: string@none  # MFA code
    --help  # Show help for this command
]

# --- ec2 ------------------------------------------------------------------------------------------

# Describe EC2 instances
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws ec2 describe-instances" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --cli-input-json: string@none  # Read the parameters from JSON (or file://...)
    --cli-input-yaml: string@none  # Read the parameters from YAML (or file://...)
    --generate-cli-skeleton[=]: string@[input output yaml-input]  # Print a parameter skeleton instead of calling
    --max-items: int@none  # Total number of items to return
    --starting-token: string@none  # Resume pagination from this NextToken
    --page-size: int@none  # Number of items per service call
    --instance-ids: ...string@aws-ec2-instances.instance  # Instance ids
    --filters: ...string@none  # Filters (Name=...,Values=...)
    --[no-]dry-run  # Check permissions without making the request
    --help  # Show help for this command
]

# Start stopped instances
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws ec2 start-instances" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --cli-input-json: string@none  # Read the parameters from JSON (or file://...)
    --cli-input-yaml: string@none  # Read the parameters from YAML (or file://...)
    --generate-cli-skeleton[=]: string@[input output yaml-input]  # Print a parameter skeleton instead of calling
    --instance-ids: ...string@aws-ec2-instances.instance(state: stopped)  # Instance ids
    --additional-info: string@none  # Reserved
    --[no-]dry-run  # Check permissions without making the request
    --help  # Show help for this command
]

# Stop running instances
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
@at-most-one [--force --hibernate]
export extern "aws ec2 stop-instances" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --cli-input-json: string@none  # Read the parameters from JSON (or file://...)
    --cli-input-yaml: string@none  # Read the parameters from YAML (or file://...)
    --generate-cli-skeleton[=]: string@[input output yaml-input]  # Print a parameter skeleton instead of calling
    --instance-ids: ...string@aws-ec2-instances.instance(state: running)  # Instance ids
    --[no-]hibernate  # Hibernate the instances
    --[no-]force  # Force the instances to stop
    --[no-]skip-os-shutdown  # Stop without a graceful OS shutdown
    --[no-]dry-run  # Check permissions without making the request
    --help  # Show help for this command
]

# Reboot instances
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws ec2 reboot-instances" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --cli-input-json: string@none  # Read the parameters from JSON (or file://...)
    --cli-input-yaml: string@none  # Read the parameters from YAML (or file://...)
    --generate-cli-skeleton[=]: string@[input output yaml-input]  # Print a parameter skeleton instead of calling
    --instance-ids: ...string@aws-ec2-instances.instance(state: running)  # Instance ids
    --[no-]dry-run  # Check permissions without making the request
    --help  # Show help for this command
]

# Terminate instances
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws ec2 terminate-instances" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --cli-input-json: string@none  # Read the parameters from JSON (or file://...)
    --cli-input-yaml: string@none  # Read the parameters from YAML (or file://...)
    --generate-cli-skeleton[=]: string@[input output yaml-input]  # Print a parameter skeleton instead of calling
    --instance-ids: ...string@aws-ec2-instances.instance  # Instance ids
    --[no-]skip-os-shutdown  # Terminate without a graceful OS shutdown
    --[no-]dry-run  # Check permissions without making the request
    --help  # Show help for this command
]

# Launch EC2 instances
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws ec2 run-instances" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --cli-input-json: string@none  # Read the parameters from JSON (or file://...)
    --cli-input-yaml: string@none  # Read the parameters from YAML (or file://...)
    --generate-cli-skeleton[=]: string@[input output yaml-input]  # Print a parameter skeleton instead of calling
    --image-id: string@none  # AMI id
    --instance-type: string@$AWS_INSTANCE_TYPES  # Instance type
    --key-name: string@aws-ec2-key-pairs.key_name  # Key pair
    --count: string@none  # Number of instances (min[:max])
    --subnet-id: string@aws-ec2-subnets.subnet  # Subnet to launch in
    --security-group-ids: ...string@aws-ec2-security-groups.group_id  # Security groups
    --security-groups: ...string@none  # Security group names (default VPC)
    --user-data: string@none  # User data (text or file://path)
    --iam-instance-profile: string@none  # Instance profile (Name=... or Arn=...)
    --tag-specifications: ...string@none  # Tags for the instances and volumes
    --block-device-mappings: string@none  # Volumes (JSON or file://path)
    --placement: string@none  # Placement (AvailabilityZone=...,...)
    --private-ip-address: string@none  # Primary private IPv4 address
    --metadata-options: string@none  # Instance metadata options (HttpTokens=required,...)
    --instance-initiated-shutdown-behavior: string@[stop terminate]  # What a shutdown from the instance does
    --launch-template: string@none  # Launch template (LaunchTemplateName=...,Version=...)
    --client-token: string@none  # Idempotency token
    --[no-]associate-public-ip-address  # Assign a public IPv4 address
    --[no-]ebs-optimized  # EBS-optimized instances
    --[no-]disable-api-termination  # Protect the instances from termination
    --[no-]dry-run  # Check permissions without making the request
    --help  # Show help for this command
]

# --- lambda ---------------------------------------------------------------------------------------

# Invoke a Lambda function
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws lambda invoke" [
    outfile: path  # Where to write the response
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --cli-input-json: string@none  # Read the parameters from JSON (or file://...)
    --cli-input-yaml: string@none  # Read the parameters from YAML (or file://...)
    --generate-cli-skeleton[=]: string@[input output yaml-input]  # Print a parameter skeleton instead of calling
    --function-name: string@aws-lambda-functions.function  # Function name, ARN or alias
    --invocation-type: string@[RequestResponse Event DryRun]  # Synchronous, asynchronous or dry run
    --log-type: string@[None Tail]  # Include the last 4 KB of the log
    --payload: string@none  # JSON payload (or fileb://path)
    --qualifier: string@none  # Version or alias
    --client-context: string@none  # Base64 client context
    --help  # Show help for this command
]

# Deploy new code to a Lambda function
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
@at-most-one [--zip-file --s3-bucket --image-uri]
export extern "aws lambda update-function-code" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --cli-input-json: string@none  # Read the parameters from JSON (or file://...)
    --cli-input-yaml: string@none  # Read the parameters from YAML (or file://...)
    --generate-cli-skeleton[=]: string@[input output yaml-input]  # Print a parameter skeleton instead of calling
    --function-name: string@aws-lambda-functions.function  # Function name or ARN
    --zip-file: string@none  # Deployment package (fileb://path.zip)
    --s3-bucket: string@aws-buckets.bucket  # Bucket of the deployment package
    --s3-key: string@none  # Key of the deployment package
    --s3-object-version: string@none  # Version of the deployment package
    --image-uri: string@none  # Container image URI
    --[no-]publish  # Publish a new version
    --architectures: string@[x86_64 arm64]  # Instruction set
    --revision-id: string@none  # Only update this revision
    --[no-]dry-run  # Validate without deploying
    --help  # Show help for this command
]

# --- logs -----------------------------------------------------------------------------------------

# Tail the events of a log group
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
@at-most-one [--log-stream-names --log-stream-name-prefix]
export extern "aws logs tail" [
    group_name: string@aws-log-groups.group  # The log group name or ARN
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --follow  # Keep streaming new events
    --since: string@[5m 10m 30m 1h 6h 1d 1w]  # Start time (relative or ISO 8601)
    --filter-pattern: string@none  # Filter pattern
    --format: string@[detailed short json]  # Output format
    --log-stream-names: ...string@none  # Only these streams
    --log-stream-name-prefix: string@none  # Only streams with this prefix
    --help  # Show help for this command
]

# --- eks ------------------------------------------------------------------------------------------

# Configure kubectl to connect to an EKS cluster
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws eks update-kubeconfig" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --name: string@aws-eks-clusters.cluster  # Cluster name
    --kubeconfig: path  # Kubeconfig file to write
    --role-arn: string@aws-iam-roles.arn  # Role to assume for authentication
    --alias: string@none  # Alias for the cluster context
    --user-alias: string@none  # Alias for the user entry
    --dry-run  # Print the merged kubeconfig instead of writing it
    --verbose  # Print more detailed output
    --help  # Show help for this command
]

# Describe an EKS cluster
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws eks describe-cluster" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --cli-input-json: string@none  # Read the parameters from JSON (or file://...)
    --cli-input-yaml: string@none  # Read the parameters from YAML (or file://...)
    --generate-cli-skeleton[=]: string@[input output yaml-input]  # Print a parameter skeleton instead of calling
    --name: string@aws-eks-clusters.cluster  # Cluster name
    --help  # Show help for this command
]

# Get a token to authenticate with an EKS cluster
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws eks get-token" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    (
        --cluster-name: string@aws-eks-clusters.cluster  # Cluster name
        | --cluster-id: string@none  # Cluster id (local clusters on Outposts)
    )
    --role-arn: string@aws-iam-roles.arn  # Role to assume
    --help  # Show help for this command
]

# --- ecs ------------------------------------------------------------------------------------------

# Change an ECS service
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws ecs update-service" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --cli-input-json: string@none  # Read the parameters from JSON (or file://...)
    --cli-input-yaml: string@none  # Read the parameters from YAML (or file://...)
    --generate-cli-skeleton[=]: string@[input output yaml-input]  # Print a parameter skeleton instead of calling
    --cluster: string@aws-ecs-clusters.cluster  # Cluster name or ARN
    --service: string@aws-ecs-services.service  # Service name
    --desired-count: int@none  # Number of tasks
    --task-definition: string@none  # family[:revision] or ARN
    --[no-]force-new-deployment  # Start a new deployment
    --[no-]enable-execute-command  # Allow ECS Exec into the tasks
    --health-check-grace-period-seconds: int@none  # Seconds to ignore failing health checks
    --deployment-configuration: string@none  # Deployment settings
    --network-configuration: string@none  # Network settings
    --capacity-provider-strategy: ...string@none  # Capacity providers
    --platform-version: string@none  # Fargate platform version
    --help  # Show help for this command
]

# Run a command in a running container
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws ecs execute-command" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --cli-input-json: string@none  # Read the parameters from JSON (or file://...)
    --cli-input-yaml: string@none  # Read the parameters from YAML (or file://...)
    --generate-cli-skeleton[=]: string@[input output yaml-input]  # Print a parameter skeleton instead of calling
    --cluster: string@aws-ecs-clusters.cluster  # Cluster name or ARN
    --task: string@aws-ecs-tasks.task  # Task id or ARN
    --container: string@aws-ecs-containers.container  # Container name
    --command: string@none  # Command to run
    --interactive  # Run interactively (required)
    --help  # Show help for this command
]

# --- ssm ------------------------------------------------------------------------------------------

# Start a Session Manager session
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws ssm start-session" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --cli-input-json: string@none  # Read the parameters from JSON (or file://...)
    --cli-input-yaml: string@none  # Read the parameters from YAML (or file://...)
    --generate-cli-skeleton[=]: string@[input output yaml-input]  # Print a parameter skeleton instead of calling
    --target: string@aws-ec2-instances.instance(state: running)  # Managed instance id
    --document-name: string@[AWS-StartPortForwardingSession AWS-StartPortForwardingSessionToRemoteHost AWS-StartInteractiveCommand AWS-StartSSHSession AWS-StartNonInteractiveCommand]  # Session document
    --parameters: string@none  # Document parameters (JSON or shorthand)
    --reason: string@none  # Reason for the session
    --help  # Show help for this command
]

# Read one parameter
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws ssm get-parameter" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --cli-input-json: string@none  # Read the parameters from JSON (or file://...)
    --cli-input-yaml: string@none  # Read the parameters from YAML (or file://...)
    --generate-cli-skeleton[=]: string@[input output yaml-input]  # Print a parameter skeleton instead of calling
    --name: string@aws-ssm-parameters.parameter  # Parameter name or ARN
    --[no-]with-decryption  # Decrypt SecureString values
    --help  # Show help for this command
]

# Write a parameter
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws ssm put-parameter" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --cli-input-json: string@none  # Read the parameters from JSON (or file://...)
    --cli-input-yaml: string@none  # Read the parameters from YAML (or file://...)
    --generate-cli-skeleton[=]: string@[input output yaml-input]  # Print a parameter skeleton instead of calling
    --name: string@none  # Parameter name
    --value: string@none  # Parameter value
    --type: string@[String StringList SecureString]  # Parameter type
    --key-id: string@none  # KMS key for a SecureString
    --[no-]overwrite  # Overwrite an existing parameter
    --tier: string@[Standard Advanced Intelligent-Tiering]  # Parameter tier
    --data-type: string@[text aws:ec2:image aws:ssm:integration]  # Data type of the value
    --allowed-pattern: string@none  # Regular expression the value must match
    --policies: string@none  # Parameter policies (JSON)
    --tags: ...string@none  # Tags (Key=k,Value=v ...)
    --description: string@none  # Description
    --help  # Show help for this command
]

# --- other services -------------------------------------------------------------------------------

# Print a token for `docker login` to ECR
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws ecr get-login-password" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --help  # Show help for this command
]

# Deploy a CloudFormation template, creating or updating its stack
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
export extern "aws cloudformation deploy" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --template-file: path  # Template file
    --stack-name: string@aws-cfn-stacks.stack  # Stack name
    --parameter-overrides: ...string@none  # Key=Value pairs
    --capabilities: ...string@[CAPABILITY_IAM CAPABILITY_NAMED_IAM CAPABILITY_AUTO_EXPAND]  # Capabilities
    --s3-bucket: string@aws-buckets.bucket  # Bucket for templates over 51 KB
    --s3-prefix: string@none  # Prefix of the uploaded template
    --kms-key-id: string@none  # KMS key for the uploaded template
    --no-execute-changeset  # Create the change set without executing it
    --[no-]fail-on-empty-changeset  # Fail when there are no changes
    --disable-rollback  # Keep the resources when the deployment fails
    --role-arn: string@aws-iam-roles.arn  # Service role for CloudFormation
    --notification-arns: ...string@none  # SNS topics for stack events
    --tags: ...string@none  # Stack tags (Key=Value ...)
    --force-upload  # Upload the template even if unchanged
    --help  # Show help for this command
]

# Read the value of a secret
@complete aws-completer
@at-most-one [--no-verify-ssl --ca-bundle]
@at-most-one [--version-id --version-stage]
export extern "aws secretsmanager get-secret-value" [
    --debug  # Turn on debug logging
    --endpoint-url: string@none  # Send requests to this URL instead of the service's endpoint
    --no-verify-ssl  # Do not verify SSL certificates
    --no-paginate  # Make one call only, without automatic pagination
    --output: string@$AWS_OUTPUTS  # Output format
    --query: string@none  # JMESPath query that filters the response
    --profile: string@aws-profiles.profile  # Profile from ~/.aws/config or ~/.aws/credentials
    --region: string@$AWS_REGIONS  # Region to send the request to
    --color: string@$AWS_COLORS  # Whether to color the output
    --no-sign-request  # Do not sign requests (anonymous access)
    --ca-bundle: path  # CA certificate bundle to verify SSL with
    --cli-read-timeout: int@none  # Socket read timeout in seconds (0 waits forever)
    --cli-connect-timeout: int@none  # Socket connect timeout in seconds (0 waits forever)
    --cli-binary-format: string@$AWS_BINARY_FORMATS  # How blob parameters are read
    --no-cli-pager  # Do not page the output
    --[no-]cli-auto-prompt  # Prompt for the command's parameters
    --cli-input-json: string@none  # Read the parameters from JSON (or file://...)
    --cli-input-yaml: string@none  # Read the parameters from YAML (or file://...)
    --generate-cli-skeleton[=]: string@[input output yaml-input]  # Print a parameter skeleton instead of calling
    --secret-id: string@aws-secrets.secret  # Secret name or ARN
    --version-id: string@none  # Version id
    --version-stage: string@[AWSCURRENT AWSPREVIOUS AWSPENDING]  # Version stage
    --help  # Show help for this command
]

# Show help for the CLI, a service or a topic
@complete aws-completer
export extern "aws help" [
    topic?: string@aws-help-topics.topic  # Service or topic
]
