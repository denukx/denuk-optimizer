& {
    $ErrorActionPreference = 'Stop'
    $url = 'https://github.com/denukx/denuk-optimizer/releases/download/v3.1/AfterReset-v3.1.zip'
    $expected = 'EB082756F6BFA27D598E37EA504DBC705E515DE76878B954AE73B2E82B074905'
    $dest = Join-Path $env:LOCALAPPDATA ('denuk-optimizer\v3.1-' + [guid]::NewGuid().ToString('N'))
    $zip = Join-Path $env:TEMP ([guid]::NewGuid().ToString('N') + '.zip')
    try {
        Invoke-WebRequest -Uri $url -UseBasicParsing -OutFile $zip
        if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $expected) {
            throw 'Invalid archive checksum. Installation stopped.'
        }
        Expand-Archive -LiteralPath $zip -DestinationPath $dest
        $app = Join-Path $dest 'denuk-optimizer'
        # Unblock scripts only after validating the pinned release checksum.
        Get-ChildItem -LiteralPath $app -File -Filter '*.ps1' | Unblock-File
        Write-Host "Installed in $app"
        & "$app\AfterReset.cmd"
        if ($LASTEXITCODE -ne 0) {
            throw "AfterReset failed with exit code $LASTEXITCODE."
        }
    } finally {
        Remove-Item -LiteralPath $zip -ErrorAction SilentlyContinue
    }
}
