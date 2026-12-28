# GAS（gas/ の中身）を Apps Script に入れる

画面（index.html・app.js など）は main に入ると GitHub Pages に自動で出る。GAS は自動では入らないので、次のどちらかで入れる。
どちらも clasp（Google 公式の Apps Script 用コマンド、3.x）を使い、**アプリ専用の Google アカウント**の鍵で動く。

| | A：GitHub の承認ボタン | B：パソコンでダブルクリック |
|---|---|---|
| 入れる人 | GitHub で「Approve」を押すだけ（スマホでも可） | パソコンで .bat を開いて y |
| 鍵の置き場 | GitHub の Secrets（暗号化。画面にもログにも出ない） | 自分のパソコンだけ |
| 向く人 | AI に直してもらい、承認だけしたい | 鍵を外に預けたくない |

どちらの場合も、鍵は**アプリ専用の Google アカウント**のもの（個人のアカウントの鍵は使わない）。その鍵でできるのは、このスプレッドシートと GAS の操作まで。

## 共通の準備（最初の1回・パソコンで）
1. Node.js（22 以上）と Git を入れる
   - Windows：PowerShell で `winget install OpenJS.NodeJS.LTS` と `winget install Git.Git`、以後は「Git Bash」で打つ
   - Mac：https://nodejs.org/ から入れる（Git は最初から入っている）。以後は「ターミナル」で打つ
2. `npm i -g @google/clasp` → `clasp --version` で確かめる
3. **アプリ専用の Google アカウント**で https://script.google.com/home/usersettings を開き、「Google Apps Script API」をオン
4. `clasp login` → 開いたブラウザで**アプリ専用のアカウント**を選ぶ。ホームフォルダに `.clasprc.json`（鍵）ができる
5. Apps Script のエディタの「プロジェクトの設定」→「スクリプト ID」を控える
6. 「デプロイ」→「デプロイを管理」→ 今のウェブアプリの「デプロイ ID」を控える（`clasp list-deployments` でも見られる。`@HEAD` ではない方）
7. 最初の1回だけ：入れると Apps Script の中身が丸ごと置き換わる。エディタのファイルが「コード.gs」と appsscript.json だけか見ておく（ほかにあると消える）

## A：GitHub の承認ボタンで入れる
準備（1回）：
1. GitHub のリポジトリ →「Settings」→「Environments」→「New environment」→ 名前 `gas-production`（すでにあれば、それを開く）
   - 「Required reviewers」にチェックし、承認する人（自分＝持ち主のアカウント）を入れる → 保存
   - 「Prevent self-review」はオンにしない（PR をマージするのも承認するのも持ち主なので、オンにすると誰も承認できなくなる。AI 用のアカウントは承認者に入れないので、これで AI は承認できない）
   - 「Deployment branches and tags」は「Selected branches」で `main` だけにする
2. 同じ画面の「Environment secrets」に3つ足す（値は画面に貼るだけ。チャットや AI には渡さない）
   - `CLASPRC_JSON`：共通の準備4でできた `.clasprc.json` の中身を丸ごと
   - `CLASP_SCRIPT_ID`：スクリプト ID
   - `CLASP_DEPLOYMENT_ID`：デプロイ ID
3. 「Settings」→「Secrets and variables」→「Actions」→「Variables」タブ →「New repository variable」で、名前 `GAS_DEPLOY`、値 `on`（これを置くまでワークフローは走らない。先に置くと、承認の無い環境が自動でできてしまう）
4. 足したら、パソコンの `.clasprc.json` は消してよい（B も使うなら残す）

使い方：
1. `gas/` を変えた PR が main に入ると、ワークフロー「GAS を入れる」が「承認待ち」で止まる（GitHub からメールとアプリの通知が来る）
2. 「Review deployments」→ `gas-production` にチェック →「Approve and deploy」
3. テスト（`node tests/gas_test.js`）が通った時だけ、`clasp push` → 今のデプロイを新しい版にする（URL は変わらない）
4. 手で入れ直したい時：「Actions」→「GAS を入れる」→「Run workflow」（これも承認待ちになる）

守ること：
- AI（Muse など）に「承認」を押させない。承認は人だけ
- `gas-production` の Required reviewers を外さない
- 鍵が漏れたかもと思ったら：https://myaccount.google.com/permissions でアプリ専用アカウントの「clasp」へのアクセスを外し、共通の準備4からやり直して Secret を入れ替える

## A の鍵を、手伝う人のパソコンで作る時（自分のパソコンを持ち出せない時）
立ち上げを手伝う人のパソコン（Windows の Git Bash）で、**一時フォルダ**に鍵を作る。手伝う人自身の clasp の鍵（`~/.clasprc.json`）は上書きしない。
```
ls -l ~/.clasprc.json 2>/dev/null          # 手伝う人の鍵の日時を控える（無ければ何も出ない）
T=$(mktemp -d)
USERPROFILE="$T" clasp login                # 開いたブラウザで、アプリ専用のアカウントを本人が選ぶ
clip < "$T/.clasprc.json"                   # 中身をコピー → GitHub の Secret「CLASPRC_JSON」に貼る（ほかには貼らない）
rm -rf "$T"                                 # すぐ消す
ls -l ~/.clasprc.json 2>/dev/null          # 日時が最初と同じなら、手伝う人の鍵は無事
```
Mac なら `USERPROFILE` の代わりに `HOME="$T"`、`clip <` の代わりに `pbcopy <`。

**後日、自分のパソコンで鍵を作り直す**（人のパソコンを通った鍵を使い続けないため。5分）
1. アプリ専用のアカウントで https://myaccount.google.com/permissions を開き、「clasp」へのアクセスを削除する（当日の鍵が止まる。**必ず先に**。後にすると新しい鍵まで止まる）
2. 自分のパソコンで共通の準備1・2のあと `clasp login`（アプリ専用のアカウント）
3. GitHub の Secret `CLASPRC_JSON` を新しい中身で上書きする → パソコンの `.clasprc.json` を消す（B も使うなら残す）
4. 「Actions」→「GAS を入れる」→「Run workflow」→ 承認 → 緑になれば完了

## B：パソコンでダブルクリック
準備（1回）：
1. このリポジトリをパソコンに置く：`git clone https://github.com/あなた/futable.git ~/Documents/futable && cd ~/Documents/futable`
2. `echo '{"scriptId":"スクリプトID","rootDir":"gas"}' > .clasp.json`
3. `echo 'デプロイID' > .clasp-deploy`
   - `.clasp.json`・`.clasp-deploy` は .gitignore 済み（公開リポジトリに入らない）
4. Windows なら `tools/gas-deploy.bat` をデスクトップなどにコピーしておく

使い方：
- Windows：`gas-deploy.bat` をダブルクリック → y
- Mac：ターミナルで `cd ~/Documents/futable && ./tools/gas-deploy.sh` → y

中身：main を取り込む → テスト → 確認（y）→ `clasp push -f` → `clasp update-deployment`（URL は変わらない）

## 入れた後
新しいシート・列・権限が増える変更の時だけ、エディタで関数 `setup` を1回実行する（今ある行は消さない）。AI は PR の説明にそう書く決まり（`AGENTS.md`）。

## 困った時
- `clasp: command not found`：ターミナル（Git Bash）を開き直す
- `$'\r': command not found`：改行が Windows 式。`git pull` で最新にする（.gitattributes で LF に固定）
- 401・ログインが切れた：共通の準備4をやり直す（A なら Secret の `CLASPRC_JSON` も入れ替える）
- 「Apps Script API が有効でない」：共通の準備3
- どうしても動かない時：エディタに `gas/Code.gs` を貼って保存 →「デプロイ」→「デプロイを管理」→ 鉛筆 → バージョン「新バージョン」→「デプロイ」
