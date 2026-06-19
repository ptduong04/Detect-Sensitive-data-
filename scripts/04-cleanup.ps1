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
    try {
        $BucketName = Invoke-Aws cloudformation describe-stacks `
            --region $Region `
            --stack-name $StackName `
            --query "Stacks[0].Outputs[?OutputKey=='LabBucketName'].OutputValue | [0]" `
            --output text
    } catch {
        $BucketName = ""
    }
}

if (-not [string]::IsNullOrWhiteSpace($BucketName) -and $BucketName -ne "None") {
    Write-Host "Removing objects from s3://$BucketName ..."
    Invoke-Aws s3 rm "s3://$BucketName" --recursive --region $Region
}

Write-Host "Deleting CloudFormation stack '$StackName' in region '$Region'..."
Invoke-Aws cloudformation delete-stack --region $Region --stack-name $StackName
Invoke-Aws cloudformation wait stack-delete-complete --region $Region --stack-name $StackName

Write-Host "Stack deleted."
Write-Host "If this was only for lab, review Amazon Macie settings and disable Macie manually if your account policy allows it."
