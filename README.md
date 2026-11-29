# nagiyu-browser

`@nagiyu/browser` は、ブラウザの API (クリップボード、localStorage、Web Push) を、エラー処理と SSR への対応つきで使うためのラッパーのパッケージ。

運用ルール・skill・agent・docs の正本は [nagiyu-platform](https://github.com/nagiyu/nagiyu-platform) にある。

## 入口

| specifier | 中身 | 外部依存 |
|---|---|---|
| `@nagiyu/browser` | クリップボードの読み書き、localStorage の読み書き、Web Push のブラウザ側 (購読・解除・再購読と Service Worker の登録) | `@nagiyu/common` |

CommonJS (`require`) と、バンドラー (Next.js など) を通した `import` で読める。Node の ESM から直接 `import` すると、相対 import に拡張子が無いため `ERR_MODULE_NOT_FOUND` になる (0.2.0 から同じ)。

各機能の振る舞いは [`docs/`](./docs/) にある。

## 開発

```sh
npm ci
npm run build          # dist/src (ESM と型) と dist/cjs (CommonJS) を作る
npm run test:coverage  # カバレッジが 80% を下回ると失敗する
npm run lint
npm run format:check
npm run check:package  # pack した tarball を、使う側と同じ形で読めるかを確かめる
```

PR では `.github/workflows/check.yml` が同じ検査を流す。

## 作った直後にやること

<!-- やり終えたら、この節は消す -->

### npmjs.com の設定

`@nagiyu/browser` は公開済みで、0.2.0 までは nagiyu-platform から publish していた。このリポジトリの `.github/workflows/publish.yml` から出せるように、npmjs.com の @nagiyu/browser の Settings → Trusted Publisher に、GitHub Actions として次を追加で登録する。nagiyu-platform 向けの登録は消さない。トークンは使わない。

- Organization or user: `nagiyu`
- Repository: `nagiyu-browser`
- Workflow filename: `publish.yml` (登録に使うので、ファイル名を変えない)
- allowed actions に `npm publish` を付ける。付けないと publish が 403 になる

## ブランチとリリース

- 既定のブランチは `develop`。作業ブランチから `develop` へ PR で入れる
- リリースするときは、`develop` から `release/vX.Y.Z` を切って `package.json` の `version` を上げ (`npm version X.Y.Z --no-git-tag-version` で `package-lock.json` もそろう)、`master` へ PR を出す
- `master` に入ると、その版が未公開なら npmjs.com へ publish される。公開済みなら何もしない
- 依存には、ほかのパッケージの公開済みの版だけを使う
- 考え方は nagiyu-platform の [ブランチの規約](https://github.com/nagiyu/nagiyu-platform/blob/develop/docs/platform/rules/branching.md) と同じ

## ライセンス

MIT と Apache-2.0 のどちらかを選んで使える (`MIT OR Apache-2.0`)。

- [MIT License](./MIT_LICENSE)
- [Apache License 2.0](./Apache_LICENSE)
