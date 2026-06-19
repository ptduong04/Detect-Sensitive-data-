param(
    [string]$Profile = "codex-lab",
    [string]$Region = "us-east-1",
    [switch]$WorkspaceLocal
)

$ErrorActionPreference = "Stop"

Write-Host "Exporting credentials from the current AWS CLI session and saving them to profile '$Profile'..."
$raw = aws configure export-credentials
if ($LASTEXITCODE -ne 0) {
    throw "Cannot export credentials from the current AWS CLI session. Run this script in the same terminal where 'aws sts get-caller-identity' works."
}

$credentials = $raw | ConvertFrom-Json
if ([string]::IsNullOrWhiteSpace($credentials.AccessKeyId) -or [string]::IsNullOrWhiteSpace($credentials.SecretAccessKey)) {
    throw "Exported credentials did not include AccessKeyId and SecretAccessKey."
}

if ($WorkspaceLocal) {
    $awsLocalDir = Join-Path $PSScriptRoot "..\.aws-local"
    New-Item -ItemType Directory -Force -Path $awsLocalDir | Out-Null
    $credentialsFile = Join-Path $awsLocalDir "credentials"
    $configFile = Join-Path $awsLocalDir "config"

    $credentialLines = @(
        "[$Profile]",
        "aws_access_key_id = $($credentials.AccessKeyId)",
        "aws_secret_access_key = $($credentials.SecretAccessKey)"
    )
    if (-not [string]::IsNullOrWhiteSpace($credentials.SessionToken)) {
        $credentialLines += "aws_session_token = $($credentials.SessionToken)"
    }

    $configLines = @(
        "[profile $Profile]",
        "region = $Region",
        "output = json"
    )

    Set-Content -Path $credentialsFile -Value $credentialLines -Encoding ascii
    Set-Content -Path $configFile -Value $configLines -Encoding ascii
    $env:AWS_SHARED_CREDENTIALS_FILE = (Resolve-Path $credentialsFile).Path
    $env:AWS_CONFIG_FILE = (Resolve-Path $configFile).Path
} else {
    aws configure set aws_access_key_id $credentials.AccessKeyId --profile $Profile
    if ($LASTEXITCODE -ne 0) { throw "Failed to save aws_access_key_id." }

    aws configure set aws_secret_access_key $credentials.SecretAccessKey --profile $Profile
    if ($LASTEXITCODE -ne 0) { throw "Failed to save aws_secret_access_key." }

    if (-not [string]::IsNullOrWhiteSpace($credentials.SessionToken)) {
        aws configure set aws_session_token $credentials.SessionToken --profile $Profile
        if ($LASTEXITCODE -ne 0) { throw "Failed to save aws_session_token." }
    }

    aws configure set region $Region --profile $Profile
    if ($LASTEXITCODE -ne 0) { throw "Failed to save region." }
}

Write-Host "Validating saved profile '$Profile'..."
aws sts get-caller-identity --profile $Profile --region $Region
if ($LASTEXITCODE -ne 0) {
    throw "Saved profile validation failed."
}

Write-Host "Done. Codex can use this profile with: -Profile $Profile"
