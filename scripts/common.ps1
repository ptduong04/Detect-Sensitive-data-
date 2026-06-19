function Use-WorkspaceAwsFiles {
    $awsLocalDir = Join-Path $PSScriptRoot "..\.aws-local"
    $credentialsFile = Join-Path $awsLocalDir "credentials"
    $configFile = Join-Path $awsLocalDir "config"

    if ((Test-Path $credentialsFile) -and (Test-Path $configFile)) {
        $env:AWS_SHARED_CREDENTIALS_FILE = (Resolve-Path $credentialsFile).Path
        $env:AWS_CONFIG_FILE = (Resolve-Path $configFile).Path
    }
}

function Set-AwsProfile {
    param([string]$Profile = "")
    Use-WorkspaceAwsFiles
    $script:AwsProfile = $Profile
}

function Invoke-Aws {
    $allArgs = @()
    if (-not [string]::IsNullOrWhiteSpace($script:AwsProfile)) {
        $allArgs += @("--profile", $script:AwsProfile)
    }
    foreach ($arg in $args) {
        if ($arg -is [System.Array]) {
            $allArgs += $arg
        } else {
            $allArgs += $arg
        }
    }

    & aws @allArgs
    if ($LASTEXITCODE -ne 0) {
        throw "AWS CLI command failed with exit code ${LASTEXITCODE}: aws $($allArgs -join ' ')"
    }
}
