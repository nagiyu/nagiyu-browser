#!/usr/bin/env bash
# pack した tarball を別のディレクトリに入れ、使う側と同じ形で読めるかを確かめる。
# files や exports、ビルドの書き損じは、リポジトリの中のファイルを直接見ても気づけず、publish してから表に出るため、tarball で見る
set -euo pipefail

repo_dir=$(cd "$(dirname "$0")/.." && pwd)
work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT

# npm pack は prepack でビルドするので、publish と同じ中身になる
tarball=$(cd "$repo_dir" && npm pack --silent --pack-destination "$work_dir" | tail -n 1)

consumer="$work_dir/consumer"
mkdir -p "$consumer"
cd "$consumer"
# package.json に type を書かず、既定の CommonJS の使う側にする。ESM の確認は .mjs で行う
npm init -y >/dev/null
# 依存の @nagiyu/common も一緒に入る (npm から取れる公開済みの版)
npm install --silent --no-save --no-package-lock "$work_dir/$tarball" typescript@6 @types/node@26

# exports の入口を、require と import の両方で読む。
# CJS 版は dist/cjs の {"type": "commonjs"} が無いと ESM として読まれて壊れるので、require で見る。
# ESM 版は相対 import に拡張子が無いと Node が解決できないので、バンドラーを通さない素の Node の import で見る。
# 読み込みだけでは window や navigator に触れないので、Node (ブラウザ無し) でも読める
cat > check.cjs <<'CJS'
const browser = require('@nagiyu/browser');
if (typeof browser.getItem !== 'function') throw new Error('require: getItem が読めない');
if (typeof browser.writeToClipboard !== 'function') throw new Error('require: writeToClipboard が読めない');
CJS
cat > check.mjs <<'MJS'
import * as browser from '@nagiyu/browser';
if (typeof browser.getItem !== 'function') throw new Error('import: getItem が読めない');
if (typeof browser.writeToClipboard !== 'function') throw new Error('import: writeToClipboard が読めない');
MJS
node check.cjs
node check.mjs

# 配った型で検査されていることを、間違った型の引数が型エラーになることで見る。型が any に落ちると、ここで気づける
cat > types-check.ts <<'TYPES'
import { getItem, writeToClipboard } from '@nagiyu/browser';

getItem<string>('key');
// @ts-expect-error キーに数値を渡すと型エラーになる
getItem(1);
void writeToClipboard;
TYPES
# browser の型は DOM の型 (PushSubscription など) を使うので、lib に dom を足す
npx --no-install tsc --noEmit --strict --module nodenext --moduleResolution nodenext --lib es2022,dom --types node types-check.ts

echo "ok: @nagiyu/browser"
