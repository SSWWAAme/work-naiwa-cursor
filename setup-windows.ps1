param([string]$Archive, [switch]$QuickOnly, [switch]$DownloadOnly)
$ErrorActionPreference = 'Stop'
function Hash-Archive([string]$File) {
    $s = [IO.File]::OpenRead($File)
    $alg = [Security.Cryptography.SHA256]::Create()
    try { return [BitConverter]::ToString($alg.ComputeHash($s)).Replace('-','').ToLowerInvariant() } finally { $s.Dispose(); $alg.Dispose() }
}
$name = 'Work-Naiwa-Cursor-Windows.zip'
    $expected = '6fb9cafeab69ae65d818151ced9faf6dc2bc75a8870f62cb4f0c01f7163a2481'
    $parts = @(
        ,@('Work-Naiwa-Cursor-Windows.zip.001','65a433456e565258a489844001b64f49b802111815013af8d425dcb30a8dca4c')
        ,@('Work-Naiwa-Cursor-Windows.zip.002','ea421e26d5b23071ce7279db44ba8c0176564e0ae6f8f983bd2f3563835831d4')
        ,@('Work-Naiwa-Cursor-Windows.zip.003','896c3482c26e74cdbbd859fc330e299901db7d60bb7c8e32b2f18b442aaad020')
        ,@('Work-Naiwa-Cursor-Windows.zip.004','c1b4c5816d316030b2bec7df495e49fb46140a09af7288de26459605ba39d3be')
        ,@('Work-Naiwa-Cursor-Windows.zip.005','7562b97641959268b684f41f2e8ec7bd1154b2a8deef4f97ed22d40f49a328b3')
        ,@('Work-Naiwa-Cursor-Windows.zip.006','11b4965365841dee576c493904223f81f600a7668a2dcd904721336114d78efe')
        ,@('Work-Naiwa-Cursor-Windows.zip.007','47482e4d86d559972678c68844a7327c798ecdb5bd24de13f0d324ca40e8d826')
        ,@('Work-Naiwa-Cursor-Windows.zip.008','d152dac3f3fc3ed291af4eb6ce35bf1f967c8fa7b63dffb79390a30af9daf6d5')
        ,@('Work-Naiwa-Cursor-Windows.zip.009','6c1ccda5e81c5033c278687658e617800fd953df7e1c40f430b24547dcb118d0')
        ,@('Work-Naiwa-Cursor-Windows.zip.010','6c6fc5461a678810e097e996d96c2a1c2d626e1b121a8d6b7609d61e6f8705b7')
        ,@('Work-Naiwa-Cursor-Windows.zip.011','2b5e7b52514cbdc00fb9b3b87dac014bef226b4cea270c15ed456d6b84c8585d')
        ,@('Work-Naiwa-Cursor-Windows.zip.012','d43d55f87a0a948012d88c1f3fbb7cffbb335750a2bee91e286da247e311221c')
        ,@('Work-Naiwa-Cursor-Windows.zip.013','04206ffc617041f6daa2afc13dbb313d76c172de0ce09f39803b0a75b6e50f13')
        ,@('Work-Naiwa-Cursor-Windows.zip.014','de73798c04a71a4488087bfc59e77116d6a5916894789ecf746556dad7d4cf23')
        ,@('Work-Naiwa-Cursor-Windows.zip.015','43470893d7baa6c3f77e882f0138f6ddb1eac9713386a80de2ec5db1d9b75bf0')
        ,@('Work-Naiwa-Cursor-Windows.zip.016','ed27f5cbb95bab44f67f6728af1c47bc40df2b95d60a46822df01b9ef448f863')
        ,@('Work-Naiwa-Cursor-Windows.zip.017','ff132dd1820fa25609bb584c73e3775a9673c7c0ab5bed055045ef2a178d963d')
    )
if ($QuickOnly) { throw '此主题的快速安装 ZIP 包含在 Windows 文件夹中' }
$cache = Join-Path $env:LOCALAPPDATA 'CursorThemes\Downloads\work-naiwa-cursor\v1.1.0'
[void][IO.Directory]::CreateDirectory($cache)
if (!$Archive) {
    $Archive = Join-Path $cache $name
    if (!(Test-Path -LiteralPath $Archive) -or (Hash-Archive $Archive) -ne $expected) {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072
        $pieces = @()
        foreach ($part in $parts) {
            $file = Join-Path $cache $part[0]
            if (!(Test-Path -LiteralPath $file) -or (Hash-Archive $file) -ne $part[1]) {
                $download = $file + '.' + [guid]::NewGuid().ToString('N')
                for ($attempt=0; $attempt -lt 4; $attempt++) {
                    try {
                        (New-Object Net.WebClient).DownloadFile(('https://github.com/SSWWAAme/work-naiwa-cursor/releases/download/v1.1.0/' + $part[0]), $download)
                        if ((Hash-Archive $download) -ne $part[1]) { throw '分段下载校验失败' }
                        Move-Item -LiteralPath $download -Destination $file -Force
                        break
                    } catch { if ($attempt -eq 3) { throw }; Start-Sleep -Seconds 2 }
                }
            }
            $pieces += $file
        }
        $joined = $Archive + '.' + [guid]::NewGuid().ToString('N')
        $target = [IO.File]::Open($joined,'CreateNew','Write','None')
        try {
            $buf=New-Object byte[] 1048576
            foreach ($file in $pieces) {
                $s=[IO.File]::OpenRead($file)
                try { while (($n=$s.Read($buf,0,$buf.Length)) -gt 0) { $target.Write($buf,0,$n) } } finally { $s.Dispose() }
            }
        } finally { $target.Dispose() }
        if ((Hash-Archive $joined) -ne $expected) { throw '合并后的 ZIP 未通过完整性检查' }
        Move-Item -LiteralPath $joined -Destination $Archive -Force
        foreach ($file in $pieces) { Remove-Item -LiteralPath $file -Force }
    }
}
if ((Hash-Archive $Archive) -ne $expected) { throw '完整包 SHA-256 校验失败' }
if ($QuickOnly -or $DownloadOnly) { Write-Output $Archive; return }
$tmp = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($tmp)
try {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::ExtractToDirectory($Archive,$tmp)
    & (Join-Path $tmp 'Windows（需要全部下载本文件夹）\install-windows.ps1')
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force
}
