& {
    $ErrorActionPreference = 'Stop'
    $url = 'https://github.com/denukx/denuk-optimizer/releases/download/v3/AfterReset.zip'
    $expected = 'C07208DD0FCDAFA0A8536BC56D179095BC0A67818D21AA31C228137548058E54'
    $dest = Join-Path $env:LOCALAPPDATA ('denuk-optimizer\v3-' + [guid]::NewGuid().ToString('N'))
    $zip = Join-Path $env:TEMP ([guid]::NewGuid().ToString('N') + '.zip')
    try {
        Invoke-WebRequest -Uri $url -UseBasicParsing -OutFile $zip
        if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $expected) {
            throw 'Invalid archive checksum. Installation stopped.'
        }
        Expand-Archive -LiteralPath $zip -DestinationPath $dest
        Write-Host "Installed in $dest"
        & "$dest\AfterReset.cmd"
    } finally {
        Remove-Item -LiteralPath $zip -ErrorAction SilentlyContinue
    }
}
