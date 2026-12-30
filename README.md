# ETANOWA

ETANOWA(Windows 版)のインストーラーと、自動更新のファイルを置く場所です。プログラムのコードは、ここにはありません。

## はじめて使う人

Claude Code に、次の文をそのまま送ってください。入れる所から、使えるようになる所まで進みます。

```
https://github.com/unlimitehk/ETANOWA-releases の Starter Kit を使って、ETANOWA を始めたい。インストールから eBay の連携まで進めて。
```

**招待コードをもらった人は、運営から届いた文をそのまま送ってください。** 登録とログインも、Claude Code が済ませます。

```
https://github.com/unlimitehk/ETANOWA-releases から ETANOWA を入れて、招待コード ETNW-… で初期設定を最後まで進めて
```

招待コードが無い人が自分でするのは、パスワード・確認メール・eBay のログインと同意などだけです。新しく作った eBay のデベロッパーキーは、eBay の側の設定が別に要るため、まだつながらないことがあります。

うまく進まないときは、下の「くわしい文」を送ってください。自分で入れるときは、[最新の版](https://github.com/unlimitehk/ETANOWA-releases/releases/latest)の `ETANOWA-Setup-….exe` を開いてください。署名はまだ付いていません。

### Starter Kit とは

ETANOWA を Claude Code で使うための、手順書のフォルダです。出品・在庫管理・毎日のまとめのやり方が入っていて、お店の方針や自分の決まりも覚えておけます。

もう ETANOWA を入れた人は、[ETANOWA-Starter-Kit.zip](https://github.com/unlimitehk/ETANOWA-releases/raw/main/ETANOWA-Starter-Kit.zip) を開いて、出てきたフォルダを Claude Code で開き、「はじめます」と送ってください。新しいキットを上から重ねても、自分の物(`my` フォルダ)は消えません。

## もう入れた人(Claude Code につなぐ)

ETANOWA を 0.0.6 以上に更新してから、Claude Code に次の文を貼ってください。

```
ETANOWA(えたのわ)の MCP を、この Claude Code につないでください。次のコマンドを 1 回だけ実行して、出た文をそのまま教えてください。
PowerShell: & "$env:LOCALAPPDATA\ETANOWA\mcp-bin\etanowa-mcp.exe" connect
Git Bash: "$(cygpath "$LOCALAPPDATA")/ETANOWA/mcp-bin/etanowa-mcp.exe" connect
ファイルが無いと出たら、ETANOWA を 1 回開いてから、もう一度実行してください。
```

つながったら、Claude Code の新しい会話で「ETANOWA のはじめての設定を手伝って」と頼んでください。

## AI(Claude Code など)へ: 入れてから使えるまで

ETANOWA は Windows のアプリです。利用者の頼みが「入れて、つないで、設定して」なら、次の順に進めてください。コマンドは、PowerShell でも Git Bash でも、書いてあるとおりに実行できます。

0. Starter Kit を取って、ドキュメントのフォルダに置く(もうあれば、`my` を残して新しくなる)。そのあと、中の `CLAUDE.md` と `.claude/skills/start/SKILL.md` を読み、その手順で進める。「3. 入れて、つなぐ」は、下の 1〜3 のこと。
   ```
   powershell.exe -NoProfile -Command '$z = Join-Path $env:TEMP ETANOWA-Starter-Kit.zip; Invoke-WebRequest -UseBasicParsing -Uri https://raw.githubusercontent.com/unlimitehk/ETANOWA-releases/main/ETANOWA-Starter-Kit.zip -OutFile $z; $d = [Environment]::GetFolderPath([Environment+SpecialFolder]::MyDocuments); Expand-Archive -LiteralPath $z -DestinationPath $d -Force; Join-Path $d ETANOWA-Starter-Kit'
   ```
1. 手順のスクリプトを取る。
   ```
   powershell.exe -NoProfile -Command 'Invoke-WebRequest -UseBasicParsing -Uri https://raw.githubusercontent.com/unlimitehk/ETANOWA-releases/main/setup.ps1 -OutFile (Join-Path $env:TEMP etanowa-setup.ps1)'
   ```
2. 取ったファイル(TEMP フォルダの `etanowa-setup.ps1`)を読む。何をするかを利用者に短く説明し、「よい」と言われてから動かす。
3. 動かす。最大 25 分かかるので、裏で実行して待つ。途中で止めない。
   ```
   powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -Command '& (Join-Path $env:TEMP etanowa-setup.ps1); exit $LASTEXITCODE'
   ```
4. 今の状態を見る。「次にすること」が 1 つ出る。
   ```
   powershell.exe -NoProfile -Command '[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false; & (Join-Path $env:LOCALAPPDATA ETANOWA\mcp-bin\etanowa-mcp.exe) call etanowa_setup_state; exit $LASTEXITCODE'
   ```
   頼みの文に招待コード(`ETNW-…`)があれば、先にこれを 1 回だけ実行する(「招待コード」の所をコードに替える)。登録・メールの確認・運営の許可・ログインが済む。「もうログインしています」なら、そのまま進む。
   ```
   powershell.exe -NoProfile -Command '[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false; & (Join-Path $env:LOCALAPPDATA ETANOWA\mcp-bin\etanowa-mcp.exe) call etanowa_join code=招待コード; exit $LASTEXITCODE'
   ```
5. 「次にすること」を 1 つ進めて、4 をもう一度。「設定は終わりです」と出るまでくり返す。「eBay のほかは終わりです」（eBay をあとにする人）か「今日はここまで」（待つだけの時）が出たら、そこで終わってよい。やり方の詳しい説明は、4 の `call etanowa_setup_state` を `call etanowa_guide topic=setup` に変えると出る。
6. 終わったら、できた所を短く伝えて、「依頼と在庫管理が使えます。どちらから始めますか」と聞く。

ほかの道具も、同じ形で使える: `call etanowa_open what=login`、一覧は `tools`、引数の形は `tools 道具の名前`。長い引数や日本語は、UTF-8 の JSON のファイルに書いて `call 道具の名前 --file ファイル`。新しい会話からは、MCP の道具(`etanowa`)としてそのまま使える。

守ること:
- 利用者にしかできないのは、パスワードを用意すること・確認メールのリンク・eBay のログインと同意。運営の許可は、待つだけ(その日はそこで終わってよい)。
- eBay は道具で進める(`call etanowa_guide topic=ebay_connect`)。利用者がするのは、パスワード・2 段階の確認・同意(と、持っていない人はデベロッパーの登録の入力)だけ。
- 頼むのは 1 回に 1 つ。どの画面に何を入れるかを短く言う。
- パスワードやキーを、会話に書いてもらわない・コマンドに書かない。パスワードは、利用者が画面に打つか、コピーしてもらって `call etanowa_paste`。eBay のキーは、あなたが利用者のブラウザで「コピー」を押して `call hub_ebay_keys_paste`(Cert ID は、値の文字や画像があなたに返らない押し方のときだけ。できなければ、その「コピー」だけ利用者に頼む)。
- 会話に書いてよいのは、招待コードだけ(1 回しか使えない)。ほかの所には書き写さない。
- Windows やセキュリティソフトの警告が出たら、利用者に知らせて止まる。警告や安全の設定は変えない。
- Claude Code の設定や許可を書きかえない。実行の確認が出たら、利用者に決めてもらう。

## くわしい文(短い文でうまく進まないとき)

```
ETANOWA(えたのわ)を、この PC に入れて、この Claude Code につないでください。コマンドは、PowerShell でも Git Bash でも、書いてあるとおりに実行できます。
1. 手順のスクリプトを取ります。
   powershell.exe -NoProfile -Command 'Invoke-WebRequest -UseBasicParsing -Uri https://raw.githubusercontent.com/unlimitehk/ETANOWA-releases/main/setup.ps1 -OutFile (Join-Path $env:TEMP etanowa-setup.ps1)'
2. 取ったファイル(TEMP フォルダの etanowa-setup.ps1)を読んで、何をするかを私に短く説明してください。私が「よい」と言うまで、動かさないでください。
3. 動かします。取るのと入れるのに時間がかかるので、裏で実行して、終わるまで待ってください(最大 25 分)。途中で止めないでください。
   powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -Command '& (Join-Path $env:TEMP etanowa-setup.ps1); exit $LASTEXITCODE'
4. 出た文を教えてください。Windows の警告が出たら、私に知らせてください。警告や安全の設定は変えないでください。
5. 続けて、出た文の「次に AI がすること」のとおりに、初期設定が終わるまで進めてください。私がすることは、1 つずつ頼んでください。
```
