<#
ETANOWA(えたのわ)を入れて、AI(Claude Code)につなぐ手順。Windows PowerShell 5.1 と PowerShell 7 で動く。

やること(上から順)
  1. ETANOWA が入っているか、どの版かを見る
  2. 無いか古ければ、公開の最新版の latest.yml を読み、インストーラーを一時フォルダに取り、sha512 が合うことを確かめて、入れる(/S)
  3. ETANOWA を開き、AI とつなぐ部品ができるのを待つ
  4. etanowa-mcp.exe connect を動かして、AI に登録する
しないこと
  管理者の権限を求める・動いている ETANOWA を止める・Windows の警告や安全の設定を変える・パスワードを聞く
通信するのは GitHub(unlimitehk/ETANOWA-releases)だけ。
#>
[CmdletBinding()]
param(
  [ValidateSet('claude', 'codex')][string]$Client = 'claude',
  # ここから下は、試験のための値。ふだんは変えない(取り先は、GitHub かこの PC の中だけ)
  [string]$Source = 'https://github.com/unlimitehk/ETANOWA-releases/releases',
  [string]$ProcessName = 'ETANOWA',
  [int]$WaitSeconds = 90
)

$ErrorActionPreference = 'Stop'
# -ProcessName は試験用。取り先が GitHub のときは、いつも本物の名前を見る
if ($Source -cnotmatch '^http://127\.0\.0\.1:\d+$') { $ProcessName = 'ETANOWA' }
$ProgressPreference = 'SilentlyContinue'   # 進みの表示があると、5.1 の取り込みがとても遅くなる

function Say([string]$Text) { [Console]::Out.WriteLine($Text) }
function Stop-Setup([string]$Text) { throw (New-Object System.ApplicationException $Text) }

$installDir = Join-Path $env:LOCALAPPDATA 'Programs\etanowa'
$appExe = Join-Path $installDir 'ETANOWA.exe'
$bundled = Join-Path $installDir 'resources\bin\etanowa-mcp.exe'
$mcpExe = Join-Path $env:LOCALAPPDATA 'ETANOWA\mcp-bin\etanowa-mcp.exe'

function Get-InstalledVersion {
  # 部品がそろっていないもの(途中で止まったインストール)は、入っていないとみなして入れ直す
  foreach ($need in $appExe, (Join-Path $installDir 'resources\app.asar'), $bundled) {
    if (-not (Test-Path -LiteralPath $need)) { return $null }
  }
  $info = (Get-Item -LiteralPath $appExe).VersionInfo
  return New-Object System.Version $info.FileMajorPart, $info.FileMinorPart, $info.FileBuildPart
}

function Get-LatestRelease {
  $response = Invoke-WebRequest -UseBasicParsing -Uri "$Source/latest/download/latest.yml" -TimeoutSec 60
  $text = $response.Content
  if ($text -is [byte[]]) { $text = [Text.Encoding]::UTF8.GetString($text) }
  $found = @{}
  foreach ($line in ($text -split "`r?`n")) {
    if ($line -cmatch '^(version|path|sha512): (\S+)\s*$') { $found[$Matches[1]] = $Matches[2] }
  }
  # 形が違う物は使わない(取り先の道や、ファイル名をここで決めさせない)
  if ($found.version -cnotmatch '^\d+\.\d+\.\d+$' -or $found.path -cne "ETANOWA-Setup-$($found.version).exe" -or $found.sha512 -cnotmatch '^[A-Za-z0-9+/]{86}==$') {
    Stop-Setup '公開されている版の情報が、決めた形ではありません。何も入れていません。'
  }
  return $found
}

function Get-Sha512([string]$Path) {
  $stream = [IO.File]::OpenRead($Path)
  try { return [Convert]::ToBase64String([Security.Cryptography.SHA512]::Create().ComputeHash($stream)) }
  finally { $stream.Dispose() }
}

function Start-Blockable([hashtable]$Options) {
  try { return Start-Process @Options }
  catch { Stop-Setup 'ETANOWA の起動ができませんでした。Windows かセキュリティソフトが止めた可能性があります。設定は変えずに、この文を運営に知らせてください。' }
}

function Test-Running { return [bool](Get-Process -Name $ProcessName -ErrorAction SilentlyContinue) }

function Install-Release($release) {
  $closeFirst = 'ETANOWA が動いています。ETANOWA の窓を全部閉じてから、もう一度この手順を実行してください(在庫管理が動いているときは、画面で止めてから閉じてください)。何も変えていません。'
  if (Test-Running) { Stop-Setup $closeFirst }
  $work = Join-Path ([IO.Path]::GetTempPath()) ('etanowa-setup-' + [Guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $work | Out-Null
  try {
    $file = Join-Path $work $release.path
    Say "版 $($release.version) を取っています(100MB 以上あります。数分かかることがあります)。"
    Invoke-WebRequest -UseBasicParsing -Uri "$Source/download/v$($release.version)/$($release.path)" -OutFile $file -TimeoutSec 600
    if ((Get-Sha512 $file) -cne $release.sha512) { Stop-Setup '取ったファイルが、公開されている物と合いません(sha512)。何も入れていません。もう一度ためして、同じなら運営に知らせてください。' }
    if (Test-Running) { Stop-Setup $closeFirst }   # 取っている間に開いたかもしれない(入れる側は、聞かずに止めてしまう)
    Say '入れています。'
    $process = Start-Blockable @{ FilePath = $file; ArgumentList = '/S'; PassThru = $true }
    $null = $process.Handle   # 5.1 で、終了コードを読めるようにする
    if (-not $process.WaitForExit(600000)) { Stop-Setup 'インストールが、10 分たっても終わりません。画面に何か出ていないか確かめてください。' }
    if ($process.ExitCode -ne 0) { Stop-Setup "インストールできませんでした(終了コード $($process.ExitCode))。" }
  }
  finally { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
}

# アプリを開くと、部品がこの版の物に写される。写し終わるまで待つ
function Test-McpReady {
  if (-not (Test-Path -LiteralPath $mcpExe)) { return $false }
  try { return (Get-Sha512 $mcpExe) -ceq (Get-Sha512 $bundled) } catch { return $false }
}

$code = 1
$before = [Console]::OutputEncoding
try {
  try { [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false } catch { }
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12   # この実行の中だけ
  if ($Source -cne 'https://github.com/unlimitehk/ETANOWA-releases/releases' -and $Source -cnotmatch '^http://127\.0\.0\.1:\d+$') { Stop-Setup '取り先が、決めた場所ではありません。' }

  $installed = Get-InstalledVersion
  $release = $null
  try { $release = Get-LatestRelease }
  catch [System.ApplicationException] { throw }
  catch {
    if (-not $installed) { Stop-Setup '公開されている版を確かめられませんでした。ネットの接続を確かめて、もう一度実行してください。' }
    Say '新しい版があるかは、確かめられませんでした。今の版のまま進みます。'
  }
  if ($release -and (-not $installed -or $installed -lt [version]$release.version)) {
    Install-Release $release
    $installed = Get-InstalledVersion
    if (-not $installed -or $installed -lt [version]$release.version) { Stop-Setup 'インストールは終わりましたが、ETANOWA が見つからないか、部品がそろっていません。' }
  }
  Say "ETANOWA は版 $installed が入っています。開きます。"

  Remove-Item Env:ELECTRON_RUN_AS_NODE -ErrorAction SilentlyContinue   # これがあると、窓が開かない(この実行の中だけ)
  Start-Blockable @{ FilePath = $appExe; WorkingDirectory = $installDir }
  $until = (Get-Date).AddSeconds($WaitSeconds)
  while (-not (Test-McpReady)) {
    if ((Get-Date) -ge $until) { Stop-Setup 'AI とつなぐ部品が、時間内にできませんでした。ETANOWA メニューが開いていることを確かめて、もう一度実行してください。' }
    Start-Sleep -Milliseconds 500
  }

  # 部品を写している最中や、ウイルス対策が調べている間は、1 回目の起動に失敗することがある。そのとき PowerShell は、部品の道を
  # 先頭に足して呼び直すので、言葉がずれて「使い方」(終了コード 2)が返る。何も変わっていないので、少し待って呼び直す
  for ($try = 1; ; $try++) {
    $out = $null
    try { $out = & $mcpExe connect $Client; $code = $LASTEXITCODE }
    catch { if ($try -ge 6) { throw }; $code = 2 }
    if ($code -ne 2 -or $try -ge 6) { break }
    Start-Sleep -Seconds 1
  }
  if ($code -eq 2) { Stop-Setup 'この版の ETANOWA は、この方法ではまだつなげません。ETANOWA メニューの「AI(MCP)とつなぐ」で「つなぐ」を押してください。' }
  $out | ForEach-Object { Say $_ }
  if ($code -eq 0) {
    Say ''
    Say '次に AI がすること(初期設定を手伝ってと頼まれているとき。新しい会話を開かず、この会話のまま続けられます):'
    Say '1. 次の命令で、今の状態と「次にすること」を見る(PowerShell でも Git Bash でも同じ):'
    Say '   powershell.exe -NoProfile -Command ''[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false; & (Join-Path $env:LOCALAPPDATA ETANOWA\mcp-bin\etanowa-mcp.exe) call etanowa_setup_state; exit $LASTEXITCODE'''
    Say '2. 出た「次にすること」を 1 つずつ進める。終わるたびに、同じ命令で確かめる。「設定は終わりです」「eBay のほかは終わりです」(eBay をあとにする人)「今日はここまで」が出たら、そこで止める。詳しい手順は、etanowa_setup_state を「etanowa_guide topic=setup」に変えると出る。'
    Say '3. 利用者に頼むときは、1 回に 1 つ、どの画面に何を入れるかを短く。パスワードやキーは会話に書いてもらわない。'
  }
}
catch [System.ApplicationException] { $code = 1; Say $_.Exception.Message }
catch { $code = 1; Say "思わぬ所で止まりました($($_.Exception.GetType().Name))。もう一度実行して、同じなら ETANOWA メニューの「不具合を報告」で知らせてください。" }
finally { try { [Console]::OutputEncoding = $before } catch { } }
exit $code
