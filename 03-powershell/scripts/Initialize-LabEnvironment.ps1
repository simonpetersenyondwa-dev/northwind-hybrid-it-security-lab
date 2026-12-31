$LabRoot = "C:\Lab"

$Folders = @(
    "$LabRoot\Scripts"
    "$LabRoot\Reports"
    "$LabRoot\Logs"
    "$LabRoot\Config"
)

foreach ($Folder in $Folders) {
    if (-not (Test-Path -LiteralPath $Folder)) {
        New-Item -Path $Folder -ItemType Directory |
            Out-Null

        Write-Host "Created: $Folder" -ForegroundColor Green
    }
    else {
        Write-Host "Exists: $Folder" -ForegroundColor Cyan
    }
}

Get-ChildItem -Path $LabRoot -Directory