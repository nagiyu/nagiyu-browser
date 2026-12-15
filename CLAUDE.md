# CLAUDE.md

## 運用ルール

運用ルール・skill・agent・docs は [nagiyu-platform](https://github.com/nagiyu/nagiyu-platform) にある。
このリポジトリだけでセッションが始まったら、nagiyu-platform を add_repo で足して、その CLAUDE.md を読むこと。

## このリポジトリ固有のこと

- `@nagiyu/browser` を出す。中身は nagiyu-platform の `libs/browser` から移したもので、0.2.0 までは nagiyu-platform から publish していた
- `docs/` の文書は frontmatter の `sources` に出典を持ち、`sources_hash` で出典のコードに追従しているかを PR で検査する (`.github/workflows/docs-sources.yml`)。出典のコードを変えたら、文書の本文が今のコードと合っているかを確かめ、push の前に手元でハッシュを計算して書く (計算の仕方は nagiyu-workflows の README の「sources_hash の更新」)。PR のコメントに出るハッシュは、検査が落ちたときの確かめに使う
