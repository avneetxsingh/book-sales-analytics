$ErrorActionPreference = "Stop"

function Invoke-Dbt {
    & dbt @args

    if ($LASTEXITCODE -ne 0) {
        throw "dbt command failed: $args"
    }
}

Push-Location -LiteralPath $PSScriptRoot
try {
    Invoke-Dbt deps
    Invoke-Dbt debug
    Invoke-Dbt source freshness
    Invoke-Dbt build
    Invoke-Dbt docs generate
    Write-Host "Pipeline completed successfully!"
} finally {
    Pop-Location
}
