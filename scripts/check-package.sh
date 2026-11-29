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

# exports の入口を require で読む。
# import (ESM) では読めない: dist/src の相対 import に拡張子が無く (`./clipboard`)、Node の ESM が解決できない。
# src を変えない移し替えの間は ESM の実行確認を外してあり、拡張子を付ける修正を入れたら .mjs での確認を足す。
# CJS 版は dist/cjs の {"type": "commonjs"} が無いと ESM として読まれて壊れるので、require で見る。
# 読み込みだけでは window や navigator に触れないので、Node (ブラウザ無し) でも読める
cat > check.cjs <<'CJS'
const browser = require('@nagiyu/browser');
if (typeof browser.getItem !== 'function') throw new Error('require: getItem が読めない');
if (typeof browser.writeToClipboard !== 'function') throw new Error('require: writeToClipboard が読めない');
CJS
node check.cjs

# 配った型で検査されていることを、間違った型の引数が型エラーになることで見る。型が any に落ちると、ここで気づける
cat > types-check.ts <<'TYPES'
import { getItem, writeToClipboard } from '@nagiyu/browser';

getItem<string>('key');
// @ts-expect-error キーに数値を渡すと型エラーになる
getItem(1);
void writeToClipboard;
TYPES
# browser の型は DOM の型 (PushSubscription など) を使うので、lib に dom を足す。
# 型の宣言も相対 import に拡張子が無く nodenext では解決できないので、bundler の解決で見る (ESM の拡張子を直したら nodenext に戻す)
npx --no-install tsc --noEmit --strict --module esnext --moduleResolution bundler --lib es2022,dom --types node types-check.ts

echo "ok: @nagiyu/browser"
