# Completions for cargo-lambda, which builds, runs and deploys AWS Lambda functions and extensions, in
# the completion language.
# Load with `use cargo-lambda-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_LAMBDA_COLORS = {
    auto: "Colour on a terminal (default)"
    always: "Always colour"
    never: "Never colour"
}

const CARGO_LAMBDA_BUILD_FORMATS = {
    binary: "A directory holding the bootstrap binary (default)"
    zip: "A ZIP archive ready to deploy"
}

const CARGO_LAMBDA_OUTPUT_FORMATS = {
    text: "Text (default)"
    json: "JSON"
}

const CARGO_LAMBDA_COMPILERS = {
    "cargo-zigbuild": "Cross-compile with Zig (default)"
    cargo: "Compile with cargo"
    cross: "Cross-compile in containers with cross"
}

const CARGO_LAMBDA_TRACING = {
    active: "Sample and trace requests with X-Ray"
    passthrough: "Trace only requests that carry an X-Ray header (default)"
}

const CARGO_LAMBDA_RUNTIMES = {
    "provided.al2023": "Amazon Linux 2023 (default)"
    "provided.al2": "Amazon Linux 2"
}

const CARGO_LAMBDA_HTTP_FEATURES = {
    alb: "Application Load Balancer events"
    apigw_rest: "API Gateway REST API events"
    apigw_http: "API Gateway HTTP API events"
    apigw_websockets: "API Gateway WebSocket events"
}

const CARGO_LAMBDA_MESSAGE_FORMATS = {
    human: "Text (default)"
    short: "One line per diagnostic"
    json: "JSON"
    "json-diagnostic-short": "JSON, with short rendered diagnostics"
    "json-diagnostic-rendered-ansi": "JSON, with coloured rendered diagnostics"
    "json-render-diagnostics": "JSON, with diagnostics rendered by cargo"
}

const CARGO_LAMBDA_REGIONS = {
    "us-east-1": "US East (N. Virginia)"
    "us-east-2": "US East (Ohio)"
    "us-west-1": "US West (N. California)"
    "us-west-2": "US West (Oregon)"
    "af-south-1": "Africa (Cape Town)"
    "ap-east-1": "Asia Pacific (Hong Kong)"
    "ap-south-1": "Asia Pacific (Mumbai)"
    "ap-south-2": "Asia Pacific (Hyderabad)"
    "ap-southeast-1": "Asia Pacific (Singapore)"
    "ap-southeast-2": "Asia Pacific (Sydney)"
    "ap-southeast-3": "Asia Pacific (Jakarta)"
    "ap-southeast-4": "Asia Pacific (Melbourne)"
    "ap-northeast-1": "Asia Pacific (Tokyo)"
    "ap-northeast-2": "Asia Pacific (Seoul)"
    "ap-northeast-3": "Asia Pacific (Osaka)"
    "ca-central-1": "Canada (Central)"
    "eu-central-1": "Europe (Frankfurt)"
    "eu-central-2": "Europe (Zurich)"
    "eu-west-1": "Europe (Ireland)"
    "eu-west-2": "Europe (London)"
    "eu-west-3": "Europe (Paris)"
    "eu-south-1": "Europe (Milan)"
    "eu-south-2": "Europe (Spain)"
    "eu-north-1": "Europe (Stockholm)"
    "il-central-1": "Israel (Tel Aviv)"
    "me-south-1": "Middle East (Bahrain)"
    "me-central-1": "Middle East (UAE)"
    "sa-east-1": "South America (Sao Paulo)"
}

const CARGO_LAMBDA_EVENTS = [
    "activemq::ActiveMqEvent"
    "autoscaling::AutoScalingEvent"
    "bedrock_agent_runtime::AgentEvent"
    "chime_bot::ChimeBotEvent"
    "cloudformation::CloudFormationCustomResourceRequest"
    "cloudformation::CloudFormationCustomResourceResponse"
    "cloudformation::provider::CloudFormationCustomResourceRequest"
    "cloudformation::provider::CloudFormationCustomResourceResponse"
    "cloudwatch_alarms::CloudWatchAlarm"
    "cloudwatch_events::CloudWatchEvent"
    "cloudwatch_logs::CloudwatchLogsEvent"
    "cloudwatch_logs::CloudwatchLogsLogEvent"
    "codebuild::CodeBuildEvent"
    "code_commit::CodeCommitEvent"
    "codedeploy::CodeDeployDeploymentEvent"
    "codedeploy::CodeDeployEvent"
    "codedeploy::CodeDeployInstanceEvent"
    "codedeploy::CodeDeployLifecycleEvent"
    "codepipeline_cloudwatch::CodePipelineCloudWatchEvent"
    "codepipeline_cloudwatch::CodePipelineDeploymentEvent"
    "codepipeline_cloudwatch::CodePipelineEvent"
    "codepipeline_cloudwatch::CodePipelineInstanceEvent"
    "codepipeline_job::CodePipelineJobEvent"
    "cognito::CognitoEvent"
    "cognito::CognitoEventUserPoolsPreTokenGenV2"
    "config::ConfigEvent"
    "connect::ConnectEvent"
    "documentdb::DocumentDbEvent"
    "dynamodb::Event"
    "ecr_scan::EcrScanEvent"
    "eventbridge::EventBridgeEvent"
    "firehose::KinesisFirehoseEvent"
    "iot_1_click::IoTOneClickDeviceEvent"
    "iot_1_click::IoTOneClickEvent"
    "iot_button::IoTButtonEvent"
    "kafka::KafkaEvent"
    "kinesis_analytics::KinesisAnalyticsOutputDeliveryEvent"
    "kinesis::KinesisEvent"
    "lex::LexEvent"
    "rabbitmq::RabbitMqEvent"
    "s3_batch_job::S3BatchJobEvent"
    "s3::S3Event"
    "secretsmanager::SecretsManagerSecretRotationEvent"
    "serde_json::Value"
    "ses::SimpleEmailEvent"
    "sns::CloudWatchAlarmPayload"
    "sns::SnsEvent"
    "sqs::SqsEvent"
    "sqs::SqsApiEvent"
    "sqs::SqsApiEventObj"
]

# Workspace packages, binaries and features, read from Cargo.toml.
@refresh --watch [Cargo.toml]
def cargo-lambda-workspace [--manifest-path: string]: nothing -> table<name: string, kind: string, description: string> {
    mut at = if ($manifest_path | is-empty) { $env.PWD } else { $manifest_path | path dirname }
    mut roots = []
    loop {
        let candidate = $at | path join Cargo.toml
        if ($candidate | path exists) { $roots = ($roots | append $candidate) }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    let members = $roots | each {|m|
        let dir = $m | path dirname
        let globs = try { open $m | get -o workspace.members | default [] } catch { [] }
        $globs | each {|g| try { glob ($dir | path join $g "Cargo.toml") } catch { [] } } | flatten
    } | flatten
    (($roots ++ $members) | uniq) | each {|f|
        try {
            let d = open $f
            let pkg = $d | get -o package.name | default ""
            let pkg_rows = if ($pkg | is-empty) { [] } else {
                [{name: $pkg, kind: package, description: $"Package in ($f | path dirname | path basename)"}]
            }
            let bins = ($d | get -o bin | default []) | each {|b|
                if (($b.name? | default "") != "") {
                    {name: $b.name, kind: bin, description: $"Binary target in ($pkg)"}
                } else { null }
            } | compact
            let default_bin = if ($pkg | is-not-empty) and (($f | path dirname | path join "src/main.rs") | path exists) {
                [{name: $pkg, kind: bin, description: $"Default binary of ($pkg)"}]
            } else { [] }
            let feats = ($d | get -o features | default {} | columns) | each {|ft|
                {name: $ft, kind: feature, description: $"Feature of ($pkg)"}
            }
            $pkg_rows ++ $bins ++ $default_bin ++ $feats
        } catch { [] }
    } | flatten | uniq-by name
}

# The AWS profiles of ~/.aws/config and ~/.aws/credentials.
@refresh --watch [~/.aws/config ~/.aws/credentials]
def cargo-lambda-aws-profiles []: nothing -> table<value: string, description: string> {
    let cfg_file = $env.AWS_CONFIG_FILE? | default ($nu.home-dir | path join .aws config)
    let cred_file = $env.AWS_SHARED_CREDENTIALS_FILE? | default ($nu.home-dir | path join .aws credentials)
    let from_cfg = if ($cfg_file | path exists) {
        try {
            open --raw $cfg_file | lines
            | parse --regex '^\[(?:profile\s+)?(?<value>[^\]\s]+)\]'
            | each {|r| {value: $r.value, description: "~/.aws/config"} }
        } catch { [] }
    } else { [] }
    let from_cred = if ($cred_file | path exists) {
        try {
            open --raw $cred_file | lines
            | parse --regex '^\[(?<value>[^\]\s]+)\]'
            | each {|r| {value: $r.value, description: "~/.aws/credentials"} }
        } catch { [] }
    } else { [] }
    ($from_cfg ++ $from_cred) | uniq-by value
}


# Example payloads `cargo lambda invoke` can fetch; any other example name is fine too.
const CARGO_LAMBDA_DATA_EXAMPLES = {
    "apigw-request": "API Gateway REST request"
    "apigw-v2": "API Gateway HTTP request"
    "alb-request": "Application Load Balancer request"
    "s3-event": "S3 notification"
    "sqs-event": "SQS message batch"
    "sns-event": "SNS notification"
    "dynamodb-event": "DynamoDB stream record"
    "eventbridge-event": "EventBridge event"
    "cloudwatch-logs": "CloudWatch Logs subscription event"
}

# `KEY=VALUE`
type cargo-lambda-kv = [key: string "=" value: string]

# AWS options
type cargo-lambda-remote-flags = (
    --profile(-p): string@cargo-lambda-aws-profiles  # AWS profile
    --region(-r): string@$CARGO_LAMBDA_REGIONS | string  # AWS region
    --alias(-a --qualifier): string  # Function alias
    --retry-attempts: int  # Attempts for each AWS call (default: 1)
    --endpoint-url: string  # AWS endpoint to use
)

# Environment options
type cargo-lambda-env-flags = (
    --env-var(--env-vars)*: list<cargo-lambda-kv>  # Environment variables, KEY=VALUE
    --env-file: path  # File of KEY=VALUE environment variables
)

# TLS options
type cargo-lambda-tls-flags = (
    --tls-cert: path  # Path to a TLS certificate PEM file
    --tls-key: path  # Path to a TLS private key PEM file
    --tls-ca: path  # Path to a TLS CA bundle PEM file
)

# Cargo build options
type cargo-lambda-common-cargo-flags = (
    --quiet(-q)  # Do not print cargo log messages
    --jobs(-j): int  # Number of parallel jobs
    --keep-going  # Do not abort the build as soon as there is an error
    --profile: string  # Build artifacts with the specified Cargo profile
    --features(-F)*: list<string@cargo-lambda-workspace.name(kind: feature)>  # Space or comma separated features
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --target?*: string  # Build for this target triple
    --target-dir: directory  # Directory for all generated artifacts
    --message-format*: list<string@$CARGO_LAMBDA_MESSAGE_FORMATS>  # Diagnostic error format
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --config*: string  # Override a Cargo configuration value (KEY=VALUE or path)
    -Z*: string  # Unstable nightly-only Cargo flags
    --timings  # Output a build timing report at the end of the build
    --manifest-path: path  # Path to Cargo.toml
    --release(-r)  # Build artifacts in release mode
    --ignore-rust-version  # Ignore `rust-version` specification in packages
    --unit-graph  # Output build graph in JSON (unstable)
)

# Template options of `cargo lambda new` and `init`
type cargo-lambda-template-flags = (
    --template: string  # Template: a directory, a ZIP file or a ZIP URL
    (
        --extension  # Create an extension, not a function
        | --http  # Create a function for HTTP events
        | --http-feature: string@$CARGO_LAMBDA_HTTP_FEATURES  # Create a function for these HTTP events
        | --event-type: string@$CARGO_LAMBDA_EVENTS | string  # Create a function for this event type
    )?
    --logs  # Give the extension a Logs processor
    --telemetry  # Give the extension a Telemetry processor
    --events  # Give the extension an Events processor
    --open(-o)  # Open the project in $EDITOR
    --bin-name(--function-name): string  # Name of the binary, if not the package's
    --no-interactive(-y --default)  # Take the template's defaults without asking
    --render-file*: path  # Another template file to render
    --render-var*: cargo-lambda-kv  # Another template variable, KEY=VALUE
    --ignore-file*: path  # Template file to leave out
)

# --- cargo lambda ---------------------------------------------------------------------------------

# Build, run and deploy AWS Lambda functions.
@global [--verbose --color --global --context --admerge]
export extern "cargo lambda" [
    --verbose(-v)*  # Enable debug (-v) or trace (-vv) logs
    --color: string@$CARGO_LAMBDA_COLORS  # Control colored output (default: auto)
    --global: path  # Path to the global Cargo Lambda configuration file
    --context(-x): string  # Configuration context name to use
    --admerge  # Merge configuration arrays instead of overriding them
]

# Print help or the version.
export extern "cargo lambda" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Compile AWS Lambda functions and extensions natively or via Zig/cross.
@at-most-one [--arm64 --x86-64]
@at-most-one [--release --profile]
@requires [--internal] [--extension]
export extern "cargo lambda build" [
    --output-format(-o): string@$CARGO_LAMBDA_BUILD_FORMATS  # Output artifact format (binary or zip)
    --lambda-dir(-l): directory  # Base directory where Lambda binaries will be placed
    --arm64  # Shortcut for --target aarch64-unknown-linux-gnu
    --x86-64  # Shortcut for --target x86_64-unknown-linux-gnu
    --extension  # Build code as an AWS Lambda Extension
    --internal  # Mark the Lambda Extension as internal (requires --extension)
    --flatten: string@cargo-lambda-workspace.name(kind: bin)  # Place bootstrap directly in lambda-dir for this binary
    --skip-target-check  # Skip target toolchain check
    --compiler(-c): string@$CARGO_LAMBDA_COMPILERS  # Compiler backend (cargo-zigbuild, cargo, cross)
    --disable-optimizations  # Disable all default release optimizations
    --include(-i)*: path  # Extra files or directories to bundle into the output ZIP
    ...cargo-lambda-env-flags
    ...cargo-lambda-common-cargo-flags
    --package(-p)?*: string@cargo-lambda-workspace.name(kind: package)  # Package to build
    --workspace(--all)                                             # Build all packages in the workspace
    --exclude*: string@cargo-lambda-workspace.name(kind: package)  # Exclude packages from the build
    --lib  # Build only this package's library
    --bin?*: string@cargo-lambda-workspace.name(kind: bin)  # Build only the specified binary
    --bins  # Build all binaries
    --example?*: string  # Build only the specified example
    --examples  # Build all examples
    --test*: string  # Build only the specified test target
    --tests  # Build all test targets
    --bench*: string  # Build only the specified benchmark target
    --benches  # Build all benchmark targets
    --all-targets  # Build all targets
    --artifact-dir: directory  # Copy final artifacts to this directory (unstable)
    --future-incompat-report  # Output a future incompatibility report
    --help(-h)  # Print help
]

# Upload and configure functions and extensions on AWS Lambda.
@at-most-one [--binary-name --binary-path]
@at-most-one [--enable-function-url --disable-function-url]
@requires [--internal --compatible-runtimes] [--extension]
export extern "cargo lambda deploy" [
    name?: string@cargo-lambda-workspace.name(kind: bin)  # Name of the function or extension to deploy
    ...cargo-lambda-remote-flags
    --enable-function-url  # Enable public HTTPS Function URL for this function
    --disable-function-url  # Disable Function URL for this function
    --memory(--memory-size): int  # Allocated function memory in MB (128..10240)
    --timeout: int  # Function execution timeout in seconds
    ...cargo-lambda-env-flags
    --tracing: string@$CARGO_LAMBDA_TRACING  # AWS X-Ray tracing mode
    --role(--iam-role): string               # IAM Role ARN associated with the function
    --layer(--layer-arn)*: list<string>  # Lambda Layer ARNs to attach
    --subnet-ids*: list<string>  # VPC Subnet IDs to associate with the function
    --security-group-ids*: list<string>  # VPC Security Group IDs to associate
    --ipv6-allowed-for-dual-stack  # Allow outbound IPv6 traffic on dual-stack VPC subnets
    --runtime: string@$CARGO_LAMBDA_RUNTIMES  # Lambda runtime identifier (default: provided.al2023)
    --description: string  # Description for the published function version
    --log-retention: int  # CloudWatch log group retention in days
    --lambda-dir(-l): directory  # Directory where built Lambda binaries are located
    --manifest-path: path  # Path to Cargo.toml
    --binary-name: string@cargo-lambda-workspace.name(kind: bin)  # Local binary name when different from deployed name
    --binary-path: path  # Explicit local path to the binary or ZIP to deploy
    --s3-bucket: string  # S3 bucket to upload function code through
    --s3-key: string  # S3 object key / prefix for uploaded code
    --extension  # Deploy as an AWS Lambda Extension
    --internal  # Deploy as an internal Lambda Extension (requires --extension)
    --compatible-runtimes*: list<string@$CARGO_LAMBDA_RUNTIMES>  # Compatible runtimes for the extension
    --output-format(-o): string@$CARGO_LAMBDA_OUTPUT_FORMATS  # Output format (text or json)
    --tag(--tags)*: list<cargo-lambda-kv>  # Tags in KEY=VALUE format to apply to resources
    --include(-i)*: path  # Additional files or directories to bundle into the uploaded ZIP
    --dry(--dry-run)  # Package the binary without performing the final deployment
    --merge-env  # Merge environment variables with existing remote ones instead of overwriting
    --help(-h)  # Print help
]

# Create a Lambda package in an existing directory.
@requires [--logs --telemetry --events] [--extension]
export extern "cargo lambda init" [
    path?: directory  # Target directory to initialize (default: .)
    --name: string  # Name of the Rust package (defaults to directory name)
    ...cargo-lambda-template-flags
    --help(-h)  # Print help
]

# Create a Lambda package in a new directory.
@requires [--logs --telemetry --events] [--extension]
export extern "cargo lambda new" [
    name?: string  # Name of the Rust package and directory to create
    ...cargo-lambda-template-flags
    --help(-h)  # Print help
]

# Send invoke requests to the local emulator or a deployed AWS Lambda function.
@at-most-one [--remote --tls-cert]
@at-most-one [--remote --tls-key]
@at-most-one [--remote --tls-ca]
@requires [--identity-id] [--identity-pool-id]
@requires [--identity-pool-id] [--identity-id]
export extern "cargo lambda invoke" [
    function_name?: string@cargo-lambda-workspace.name(kind: bin)  # Name of the function to invoke
    --invoke-address: string  # Local host address (IPv4 or IPv6) to send invoke requests (default: ::1)
    --invoke-port(-P): int  # Local port to send invoke requests (default: 9000)
    (
        --data-file(-F): path  # Read the JSON invoke payload from this file
        | --data-ascii(-A): string  # Inline JSON invoke payload string
        | --data-example(-E): string@$CARGO_LAMBDA_DATA_EXAMPLES | string  # Payload of this example
    )?
    --remote(-R)  # Invoke the function deployed on AWS Lambda
    ...cargo-lambda-remote-flags
    (
        --client-context-ascii: string  # Inline JSON string for the client context
        | --client-context-file: path  # File containing JSON client context
    )?
    --output-format(-o): string@$CARGO_LAMBDA_OUTPUT_FORMATS  # Output format (text or json)
    --identity-id: string  # Cognito identity ID (requires --identity-pool-id)
    --identity-pool-id: string  # Cognito identity pool ID (requires --identity-id)
    --skip-cache  # Ignore cached example payloads and re-download
    ...cargo-lambda-tls-flags
    --help(-h)  # Print help
]

# Show Zig installation status and workspace Cargo Lambda configuration.
export extern "cargo lambda system(config)" [
    --setup(--install-zig --install)  # Install and set up Zig if not already installed
    --manifest-path(-m): path  # Manifest path to show configuration for
    --output-format(-o): string@$CARGO_LAMBDA_OUTPUT_FORMATS  # Output format (text or json)
    --package(-p): string@cargo-lambda-workspace.name(kind: package)  # Workspace package to inspect
    --help(-h)  # Print help
]

# Boot a local AWS Lambda control-plane emulator with live code reloading.
@at-most-one [--release --profile]
export extern "cargo lambda watch(start)" [
    --ignore-changes(--no-reload)  # Do not reload the function automatically when code changes
    --only-lambda-apis  # Start only the Lambda runtime APIs without launching the function
    --invoke-address(-A): string  # Local address to listen for invoke requests (default: ::)
    --invoke-port(-P): int  # Local port to listen for invoke requests (default: 9000)
    --print-traces  # Print OpenTelemetry traces after each invocation
    --wait(-w)  # Wait for the first invocation before compiling the function
    --disable-cors  # Disable the default permissive CORS headers
    --timeout: int  # Maximum seconds an invoke request waits for a response
    --concurrency: int  # Maximum concurrent instances per function (default: 1)
    ...cargo-lambda-common-cargo-flags
    --package(-p)?*: string@cargo-lambda-workspace.name(kind: package)  # Package with the target to run
    --bin?*: string@cargo-lambda-workspace.name(kind: bin)  # Binary target to run
    --example?*: string  # Example target to run
    ...cargo-lambda-env-flags
    ...cargo-lambda-tls-flags
    --help(-h)  # Print help
    --
    ...args: string  # Arguments passed to the binary or example
]
