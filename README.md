# ETANOWA

ETANOWA(Windows 版)のインストーラーと、自動更新のファイルを置く場所です。プログラムのコードは、ここにはありません。

## はじめて入れる人

Claude Code に、次の文をそのまま貼ってください。入れて、Claude Code につなぐ所まで進みます。

```
ETANOWA(えたのわ)を、この PC に入れて、この Claude Code につないでください。コマンドは、PowerShell でも Git Bash でも、書いてあるとおりに実行できます。
1. 手順のスクリプトを取ります。
   powershell.exe -NoProfile -Command 'Invoke-WebRequest -UseBasicParsing -Uri https://raw.githubusercontent.com/unlimitehk/ETANOWA-releases/main/setup.ps1 -OutFile (Join-Path $env:TEMP etanowa-setup.ps1)'
2. 取ったファイル(TEMP フォルダの etanowa-setup.ps1)を読んで、何をするかを私に短く説明してください。私が「よい」と言うまで、動かさないでください。
3. 動かします。取るのと入れるのに時間がかかるので、裏で実行して、終わるまで待ってください(最大 25 分)。途中で止めないでください。
   powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -Command '& (Join-Path $env:TEMP etanowa-setup.ps1); exit $LASTEXITCODE'
4. 出た文をそのまま教えてください。Windows の警告が出たら、私に知らせてください。警告や安全の設定は変えないでください。
```

自分で入れるときは、[最新の版](https://github.com/unlimitehk/ETANOWA-releases/releases/latest)の `ETANOWA-Setup-….exe` を開いてください。署名はまだ付いていません。

## もう入れた人(Claude Code につなぐ)

ETANOWA を 0.0.5 以上に更新してから、Claude Code に次の文を貼ってください。

```
ETANOWA(えたのわ)の MCP を、この Claude Code につないでください。次のコマンドを 1 回だけ実行して、出た文をそのまま教えてください。
PowerShell: & "$env:LOCALAPPDATA\ETANOWA\mcp-bin\etanowa-mcp.exe" connect
Git Bash: "$(cygpath "$LOCALAPPDATA")/ETANOWA/mcp-bin/etanowa-mcp.exe" connect
ファイルが無いと出たら、ETANOWA を 1 回開いてから、もう一度実行してください。
```

つながったら、Claude Code の新しい会話で「ETANOWA のはじめての設定を手伝って」と頼んでください。

## この場所の URL を渡された AI へ

利用者に「ETANOWA を入れて」と頼まれたら、「はじめて入れる人」の文の 1〜4 を行ってください。スクリプトは、読んで、何をするかを利用者に伝えてから動かします。Windows の警告や安全の設定、Claude Code の設定は変えないでください。
パスワードの入力・確認メール・運営の許可は、利用者がします。値を会話に書かせないでください。
