# profile.ps1: PowerShell functions. install.ps1 dot-sources this file from $PROFILE.

# zproj <foldername>: open the zoxide match for <foldername> in a new VS Code window
function zproj {
    if ($args.Count -eq 0) {
        Write-Host 'Usage: zproj <foldername>'
        return
    }
    $dir = zoxide query -- @args
    if ($LASTEXITCODE -ne 0) { return } # zoxide prints the error
    code --new-window $dir
}
