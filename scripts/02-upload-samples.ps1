param(
    [string]$Region = "us-east-1",
    [string]$StackName = "detect-sensitive-macie-lab",
    [string]$BucketName = "",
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

$samplePath = Join-Path $PSScriptRoot "..\sample-data"
$samplePath = Resolve-Path $samplePath

Write-Host "Uploading sample files from '$samplePath' to s3://$BucketName/sample-data/ ..."
Invoke-Aws s3 cp $samplePath "s3://$BucketName/sample-data/" --recursive --region $Region

Write-Host ""
Write-Host "Current objects:"
Invoke-Aws s3 ls "s3://$BucketName/sample-data/" --recursive --region $Region
