# nagiyu-browser

`@nagiyu/browser` は、ブラウザの API (クリップボード、localStorage、Web Push) を、エラー処理と SSR への対応つきで使うためのラッパーのパッケージ。

運用ルール・skill・agent・docs の正本は [nagiyu-platform](https://github.com/nagiyu/nagiyu-platform) にある。

## 入口

| specifier | 中身 | 外部依存 |
|---|---|---|
| `@nagiyu/browser` | クリップボードの読み書き、localStorage の読み書き、Web Push のブラウザ側 (購読・解除・再購読と Service Worker の登録) | `@nagiyu/common` |

ESM (`import`) と CommonJS (`require`) の両方で読める。

各機能の振る舞いは [`docs/`](./docs/) にあり、[サイト](https://nagiyu.github.io/nagiyu-browser/) でも読める。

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

## docs のサイト

`docs/` の文書を、VitePress のサイト (`docs-site/`) で、このリポジトリの GitHub Pages に公開する。公開先は `https://nagiyu.github.io/nagiyu-browser/`。

- PR では、`.github/workflows/check.yml` の `docs-site` ジョブが、サイトの lint・整形・テスト・型・ビルドを確かめる。文書が `docs/layout.json` の配置に当たらないと、ビルドが落ちる
- `develop` への push で、`.github/workflows/docs-pages-deploy.yml` が公開する
- `docs-site/` は、ルートとは別の npm プロジェクトである。サイトの依存を、配るパッケージの依存と lockfile に混ぜないためである
- 手元で見るときは、`docs-site/` で `npm ci` と `npm run dev` を実行する

## ブランチとリリース

ブランチの扱いとリリースの流れは、nagiyu-platform の [仕事の進め方](https://github.com/nagiyu/nagiyu-platform/blob/develop/docs/platform/rules/how-we-work.md) と [ブランチの規約](https://github.com/nagiyu/nagiyu-platform/blob/develop/docs/platform/rules/branching.md) に従う。このリポジトリに固有のことは次のとおり。

- 既定のブランチは `develop`
- 版は `package.json` の `version` に持つ。リリースのときに、`release` に向けた PR で上げる (`npm version X.Y.Z --no-git-tag-version` で `package-lock.json` もそろう)
- `master` に入ると、その版が未公開なら npmjs.com へ publish される。公開済みなら何もしない
- dev 環境へデプロイする資材を持たないので、dev のロックは使わない
- 依存には、ほかのパッケージの公開済みの版だけを使う

## ライセンス

MIT と Apache-2.0 のどちらかを選んで使える (`MIT OR Apache-2.0`)。

- [MIT License](./MIT_LICENSE)
- [Apache License 2.0](./Apache_LICENSE)
