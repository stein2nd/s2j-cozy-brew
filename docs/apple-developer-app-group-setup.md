# Apple Developer — App Group `group.com.s2j.maintenance`

CozyBrew と [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) 共有用。Team **PJWXCWS5U5**。

手順の正本は CLI Manager 側の同名ドキュメントと同一内容です。

[CLI Manager: apple-developer-app-group-setup.md](https://github.com/stein2nd/s2j-cli-manager/blob/main/docs/apple-developer-app-group-setup.md)

ローカル作業:

1. Identifiers で `group.com.s2j.maintenance` を作成
2. `com.s2j.CozyBrew` / `com.s2j.CLIManager` の App Groups を有効化
3. `npm run xcode:generate` のあと Xcode でビルド・再インストール
4. **リポジトリ設定:** `npm run lint:swift` に含まれる `lint:maintenance-app-group` (`verify-maintenance-app-group.sh --sources-only`) で `CozyBrewApp.entitlements` と `project.yml` を確認
5. **ビルド後 (ローカル):** `npm run verify:maintenance-app-group` で署名済み `.app` の entitlements と Group コンテナを確認