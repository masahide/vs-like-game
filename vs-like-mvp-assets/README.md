# Vampire Survivors ライク MVP アセット収集キット

このキットは、MVPに必要な画像アセットを公式配布元から取得し、プロジェクトに入れるためのマニフェストと取得スクリプトです。

実画像ファイルは同梱していません。理由は、配布元の公式ZIPをユーザーの環境で取得する形にした方が、最新版とライセンスファイルをそのまま保持でき、二次配布の扱いも避けられるためです。

## 推奨アセット構成

- ベース素材: Kenney Tiny Dungeon
- 攻撃、魔法、爆発、発光エフェクト: Kenney Particle Pack
- レベルアップ選択肢、武器、ステータスUIアイコン: Game-icons.net

Kenney素材はCC0です。Game-icons.netはCC BY 3.0です。Game-icons.netを使う場合はクレジット表記が必要です。

## 使い方

### Windows PowerShell

```powershell
cd path\to\this\kit
powershell -ExecutionPolicy Bypass -File .\scripts\fetch-assets.ps1
```

### macOS / Linux / WSL

```bash
cd path/to/this/kit
bash ./scripts/fetch-assets.sh
```

取得後は `public/assets/raw` に公式ZIPの展開結果が入ります。そこから `asset-map.tsv` を見ながら、実際に使うスプライトを `public/assets` 以下へコピーしてください。

## 最初の実装方針

最初から個別PNGを全部切り出すより、スプライトシートとして読み込む方が実装が速いです。Canvas 2Dなら `drawImage(image, sx, sy, sw, sh, dx, dy, dw, dh)` でアトラス座標を指定するだけで済みます。

MVPではまず以下だけで十分です。

- プレイヤー 1体
- 通常敵 5種
- ミニボス 1種
- 20分ボス 1種
- XPジェム 3色
- 武器アイコン 6種
- 攻撃エフェクト 6種
- 背景タイル 1テーマ
- HUDアイコン 5から10個

## 推奨ディレクトリ

```text
public/assets/
  characters/
  enemies/
  bosses/
  gems/
  weapons/
  projectiles/
  effects/
  tiles/
  ui/
  raw/
```

## 注意

- Game-icons.netを使う場合は `licenses/THIRD_PARTY_NOTICES.md` をREADMEやゲーム内クレジットに転記してください。
- itch.io素材はダウンロード方式や利用条件が作品ごとに異なるため、このキットでは自動取得対象から外しています。
- 画像名は実装側の参照を安定させるため、最終的には `player_01.png` や `enemy_zombie_01.png` のようにプロジェクト側で統一してください。
