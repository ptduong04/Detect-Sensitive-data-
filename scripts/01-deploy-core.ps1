param(
    [string]$Region = "us-east-1",
    [Parameter(Mandatory = $true)]
    [string]$EmailAddress,
    [string]$StackName = "detect-sensitive-macie-lab",
    [string]$LabBucketName = "",
    [string]$Profile = ""
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\common.ps1"
Set-AwsProfile -Profile $Profile

$templatePath = Join-Path $PSScriptRoot "..\templates\macie-s3-sns-eventbridge.yaml"
$templatePath = Resolve-Path $templatePath

$params = @(
    "EmailAddress=$EmailAddress"
)

if (-not [string]::IsNullOrWhiteSpace($LabBucketName)) {
    $params += "LabBucketName=$LabBucketName"
}

Write-Host "Deploying CloudFormation stack '$StackName' in region '$Region'..."
Invoke-Aws cloudformation deploy `
    --region $Region `
    --stack-name $StackName `
    --template-file $templatePath `
    --parameter-overrides $params `
    --no-fail-on-empty-changeset

Write-Host ""
Write-Host "Stack outputs:"
Invoke-Aws cloudformation describe-stacks `
    --region $Region `
    --stack-name $StackName `
    --query "Stacks[0].Outputs[*].[OutputKey,OutputValue]" `
    --output table

Write-Host ""
Write-Host "Next: open your mailbox and confirm the Amazon SNS subscription."
