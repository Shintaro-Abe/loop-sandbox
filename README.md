# loop-sandbox

自律実装ループ（要件Issue → 検証済みPR）の受け入れテスト用サンドボックスです。

## 構成

- `src/calc.js` — 電卓ライブラリ（加算・減算・乗算・除算）
- `test/calc.test.js` — 単体テスト（node:test）

## 開発コマンド

- `npm run typecheck` — 型チェック（tsc + JSDoc）
- `npm run lint` — リンター（eslint）
- `npm test` — 単体テスト

このリポジトリは自立実装ループの動作テストのために作られました。
