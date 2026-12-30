$string = [System.Text.StringBuilder]::new()

while (1) {
    do {
        $length = Read-Host "Length"
    } until (
        $length -match "^([1-9][0-9]{0,5}|1[0-2][0-9]{5}|130[0-9]{4}|131[01][0-9]{3}|1312000|max)$"
    )
    if ($length -match "^max$") {
        $length = 1312000
    }
    do {
        $loop = (Read-Host "loop text").ToLower()
    } until (
        $loop -cmatch "^[a-z,.: ]+$" -and
        $loop.Length -le $length
    )
    while ($string.Length -le [int]$length) {
        $null = $string.Append($loop)
    }
    $string.ToString().Substring(0, [int]$length) | Out-File "${PSScriptRoot}\babel.txt" -Force -NoNewline
    $null = $string.Clear()
}