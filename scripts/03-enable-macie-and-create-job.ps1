param(
    [string]$Region = "us-east-1",
    [string]$StackName = "detect-sensitive-macie-lab",
    [string]$BucketName = "",
    [string]$JobName = "detect-sensitive-lab-job",
    [string]$Profile = ""
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\common.ps1"
Set-AwsProfile -Profile $Profile

if ([string]::IsNullOrWhiteSpace($BucketName)) {
    $BucketName = Invoke-Aws cloudformation describe-stacks `
        --region $Region `
        --stack-name $StackName `
        --query "Stacks[0].Outputs[?OutputKey=='LabBucketName'].OutputValue | [0]" `
        --output text
}

if ([string]::IsNullOrWhiteSpace($BucketName) -or $BucketName -eq "None") {
    throw "Cannot resolve LabBucketName. Pass -BucketName or check stack outputs."
}

$accountId = Invoke-Aws sts get-caller-identity --query Account --output text

Write-Host "Enabling Amazon Macie in region '$Region' if it is not already enabled..."
$sessionStatus = ""
try {
    $sessionStatus = Invoke-Aws macie2 get-macie-session --region $Region --query "status" --output text
} catch {
    $sessionStatus = ""
}

if ($sessionStatus -ne "ENABLED") {
    Invoke-Aws macie2 enable-macie --region $Region | Out-Null
    Start-Sleep -Seconds 10
}

Write-Host "Creating one-time Macie classification job '$JobName' for bucket '$BucketName'..."
$s3JobDefinition = @{
    bucketDefinitions = @(
        @{
            accountId = $accountId
            buckets = @($BucketName)
        }
    )
} | ConvertTo-Json -Compress -Depth 10

$s3JobDefinitionFile = Join-Path ([System.IO.Path]::GetTempPath()) "macie-s3-job-definition-$PID.json"
Set-Content -Path $s3JobDefinitionFile -Value $s3JobDefinition -Encoding ascii

Invoke-Aws macie2 create-classification-job `
    --region $Region `
    --job-type ONE_TIME `
    --name $JobName `
    --description "One-time Macie scan for S3 sensitive data lab" `
    --s3-job-definition "file://$s3JobDefinitionFile" `
    --managed-data-identifier-selector RECOMMENDED `
    --output json

Remove-Item -LiteralPath $s3JobDefinitionFile -Force -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "Monitor job:"
Write-Host "AWS Console -> Amazon Macie -> Jobs -> $JobName"
