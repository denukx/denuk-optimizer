& {
    $ErrorActionPreference = 'Stop'
    $url = 'https://github.com/denukx/denuk-optimizer/releases/download/v3.1/AfterReset-v3.1.zip'
    $expected = '1E22CA6858D0D482959EDEF79775336010F78CF471FECD24DB967ED01FEE9D91'
    $dest = Join-Path $env:LOCALAPPDATA ('denuk-optimizer\v3.1-' + [guid]::NewGuid().ToString('N'))
    $zip = Join-Path $env:TEMP ([guid]::NewGuid().ToString('N') + '.zip')
    try {
        Invoke-WebRequest -Uri $url -UseBasicParsing -OutFile $zip
        if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $expected) {
            throw 'Invalid archive checksum. Installation stopped.'
        }
        Expand-Archive -LiteralPath $zip -DestinationPath $dest
        # Unblock scripts only after validating the pinned release checksum.
        Get-ChildItem -LiteralPath $dest -File -Filter '*.ps1' | Unblock-File
        Write-Host "Installed in $dest"
        & "$dest\AfterReset.cmd"
        if ($LASTEXITCODE -ne 0) {
            throw "AfterReset failed with exit code $LASTEXITCODE."
        }
    } finally {
        Remove-Item -LiteralPath $zip -ErrorAction SilentlyContinue
    }
}
