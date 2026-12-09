param(
    [Parameter(Position = 0, Mandatory = $true)]
    [string]$RemoteUrl
)

$SearchPaths = @(
    "$HOME\Documents",
    "$HOME\Desktop",
    "$HOME\source",
    "$HOME\repos",
    "$HOME\GitHub"
) | Where-Object { Test-Path $_ }

function Normalize-GitUrl {
    param([string]$Url)

    return $Url `
        -replace '\.git$', '' `
        -replace '^git@github\.com:', 'https://github.com/' `
        -replace '/$', ''
}

$target = Normalize-GitUrl $RemoteUrl

foreach ($basePath in $SearchPaths) {
    Get-ChildItem -Path $basePath -Directory -Recurse -Force -ErrorAction SilentlyContinue |
    Where-Object {
        Test-Path (Join-Path $_.FullName ".git")
    } |
    ForEach-Object {
        $repoPath = $_.FullName
        $origin = git -C $repoPath remote get-url origin 2>$null

        if ($origin -and (Normalize-GitUrl $origin) -eq $target) {
            Write-Output $repoPath
            exit 0
        }
    }
}

Write-Error "Repositório não encontrado."
exit 1
