# 実装プラン — Vampire Survivors ライクブラウザゲーム

## 1. 概要と目的 Overview and Purpose

### What
ブラウザ上で動作する Vampire Survivors ライクなアクション・ローグライトゲーム。
プレイヤーは自動攻撃し、敵の群れから生き延びながら経験値を集めて強化していく。

### Why
- TypeScript ベストプラクティスに沿ったゲーム開発の学習・実験プロジェクト
- Canvas API を用いたブラウザゲームのアーキテクチャ習得
- 拡張可能なゲームフレームワークの構築

### How
- **Vite** で TypeScript プロジェクトを構築
- **Canvas 2D API** で描画（DOM + CSS で UI オーバーレイ）
- `requestAnimationFrame` ベースのゲームループ
- 階層的なエンティティ設計（`Entity` → `Player` / `Enemy` / `Gem` / `Projectile`）
- 武器はオープン・クローズドの原則に従い、`IWeapon` インターフェース + 具象クラス

---

## 2. 仕様と受け入れ条件 Specification and Acceptance Criteria

### 2.1 スコープ Scope

- **今回やること**
  - プレイヤーの WASD / アローキーによる移動
  - 敵の自動スポーンとプレイヤー追跡
  - 自動攻撃（初期武器「ホーリーレイ」を含む全6武器）
  - XP ジェムのドロップ・回収・消滅
  - レベルアップシステム（3選択肢ランダム提案 → 選択）
  - タイマーと難易度段階変化
  - ゲームオーバー・リスタート
  - ゲームクリア（20分）
- **成果物**
  - 単一 HTML + JS でブラウザ動作可能なゲーム
  - TypeScript strict モード + ESLint + Prettier
  - ユニットテスト（Vitest）
- **制約**
  - PC ブラウザのみ（1920×1080 基準）
  - キーボード入力のみ
  - マルチプレイ・外部API・サウンドなし

### 2.2 非スコープ Non Scope

- マウス操作
- リランデ（強化継承）
- 複数のステージ
- スコアランキング（ローカルストレージ）
- パワーアップアイテム（HP 回復 / スロータイム）
- BGM / エフェクト音

### 2.3 ユースケース Use Cases

| # | ユースケース | シナリオ |
|---|-------------|---------|
| UC-01 | プレイヤー移動 | WASD を押すと画面中央のプレイヤーが対応する方向に移動。背景がスクロール（または敵が流れてくる）。 |
| UC-02 | 自動攻撃 | プレイヤーは装備中の武器で、範囲内の敵に対してクールダウンに従い自動攻撃を行う。 |
| UC-03 | 敵接触ダメージ | 敵とプレイヤーが接触すると、プレイヤー HP が減少。HP が 0 でゲームオーバー。 |
| UC-04 | 敵死亡・ジェムドロップ | 敵 HP が 0 になると消滅し、XP ジェムをドロップ。ジェムは一定時間画面内に残留。 |
| UC-05 | ジェム回収 | プレイヤーがジェムに触れると、XP が加算されジェムは消滅。 |
| UC-06 | レベルアップ | XP がレベルの上限に達するとレベルアップ。3 選択肢が表示され、選択すると対応する強化が適用されゲーム再開。 |
| UC-07 | ゲームオーバー | HP 0 で一時停止、結果表示、リスタートボタン。 |
| UC-08 | ゲームクリア | 20 分生存で一時停止、クリア画面表示。 |

### 2.4 受け入れ条件 Acceptance Criteria

- [ ] **AC-01**: プレイヤーは WASD / アローキーで 60 FPS で滑らかに移動できる
- [ ] **AC-02**: 敵は一定間隔で画面外からスポーンし、プレイヤーへ向かって移動する
- [ ] **AC-03**: 装備中の武器は、クールダウン時間に従い範囲内の敵を自動攻撃する
- [ ] **AC-04**: 敵を倒すと XP ジェムがドロップし、プレイヤーが触れると回収される
- [ ] **AC-05**: レベルアップ時に 3 つの選択肢が表示され、クリック/キーで選択できる
- [ ] **AC-06**: HP が 0 になるとゲームオーバー画面が表示され、リスタートできる
- [ ] **AC-07**: タイマーはカウントアップし、10 分でミニボス、20 分でスケアボスが出現
- [ ] **AC-08**: 20 分生存するとクリア画面が表示される
- [ ] **AC-09**: すべてのテストがパスし、ESLint/Prettier エラーがない

### 2.5 既知の制約 Known Limitations

- マウス操作は実装しない（キーボードのみ）
- サウンドはなし
- 1920×1080 解像度を基準に描画。レスポンシブ対応なし
- 敵数上限は 500 匹（パフォーマンスの観点）
- ジェム数上限は 200 個（画面外でもデータは保持、消滅しない）

---

## 3. 前提技術スタック Context and Tech Stack

### Language Framework
- TypeScript 5.x（strict モード）
- Vite 6.x
- Canvas 2D API（描画）
- DOM + CSS（UI オーバーレイ用）

### Libraries
- 状態管理: 自前（Game クラス内の状態管理）
- テスト: Vitest + @vitest/ui
- Lint: ESLint + Prettier
- 型チェック: TypeScript コンパイラ

### Style Guide
- ESLint: `@typescript-eslint/recommended`, `@typescript-eslint/strict`
- Prettier: singleQuote, semi: true, tabWidth: 2
- ファイル名: kebab-case
- インポート: グループ分け（標準 → 外部 → 内部 → 相対）

### Runtime Deployment
- 開発: `npm run dev`（Vite dev server, localhost:5173）
- ビルド: `npm run build`（production bundle）
- 出力: `dist/index.html` + JS/CSS

### Testing
- Vitest（ユニットテスト）
- テスト対象: ゲームロジック、エンティティステータス、武器攻撃ロジック、レベルアップロジック

---

## 4. インターフェース契約 Interface Contracts

### 4.1 公開 API または外部 I/O 一覧

| I/O | 説明 |
|-----|------|
| キーボード入力 | `keydown` / `keyup` イベント → `InputManager` が状態を保持 |
| Canvas 2D | 毎フレーム描画用 |
| DOM/CSS | HUD、レベルアップ UI、ゲームオーバー/クリア UI |
| ローカルストレージ | （オプション）スコア記録用 |

### 4.2 データモデルとスキーマ

```typescript
// エンティティ基底
interface IPosition {
  x: number;
  y: number;
}

interface ISize {
  width: number;
  height: number;
}

interface IEntity {
  position: IPosition;
  size: ISize;
  speed: number;
  hp: number;
  maxHp: number;
  isAlive: boolean;
  update(dt: number, game: Game): void;
  draw(ctx: CanvasRenderingContext2D, cameraX: number, cameraY: number): void;
}

// プレイヤー固有
interface IPlayer extends IEntity {
  level: number;
  xp: number;
  xpToNextLevel: number;
  damageMultiplier: number;
  attackSpeedMultiplier: number;
  weapons: IWeapon[];
  addXp(amount: number): void;
  levelUp(): boolean; // true if leveled up
}

// 武器
interface IWeapon {
  id: string;
  name: string;
  level: number;
  maxLevel: number;
  damage: number;
  cooldown: number;
  range: number;
  cooldownTimer: number;
  // 強化可能なパラメータ一覧
  upgradeParams: WeaponUpgradeParam[];
  // 攻撃実行
  attack(playerPos: IPosition, enemies: IEnemy[], dt: number): void;
  // レベルアップ（ランダムに1パラメータ強化）
  upgrade(): void;
}

// 武器の強化パラメータ
interface WeaponUpgradeParam {
  name: string;
  // 強化適用関数（武器自身のパラメータを更新）
  apply(weapon: IWeapon): void;
}

// 敵
interface IEnemy extends IEntity {
  enemyType: EnemyType;
  damage: number;
  moveTowardPlayer(playerPos: IPosition, dt: number): void;
  takeDamage(amount: number): void;
}

type EnemyType = 'zombie' | 'skeleton' | 'dragon' | 'miniBoss' | 'squealerBoss';

// ジェム
interface IGem extends IPosition {
  xpValue: number;
  isCollected: boolean;
  update(dt: number, playerPos: IPosition): void;
}
```

### 4.3 エラーと例外 Error Handling

| エラー分類 | 対応方針 |
|-----------|---------|
| キー入力重複 | キー状態は `Set<string>` で管理、重複押し無効 |
| 敵数超過 | 500 匹でスポーン停止、古い敵から削除 |
| ジェム数超過 | 200 個で古いジェムから削除（ただしジェムは消滅しない、データ保持） |
| レベルアップ選択肢不足 | 有効な選択肢が 3 つ未満の場合は空選択肢を補完 |
| Canvas コンテキスト取得失敗 | フォールバックでエラー画面表示 |
| 入力デバイスなし | ゲームループは動作し続ける（敵がプレイヤーに追従） |

### 4.4 代表的な例 Examples

**武器の攻撃実行**
```typescript
// ホーリーレイ: プレイヤー前面の敵を貫通
const rayOrigin = { x: player.x, y: player.y };
const rayEnd = { x: player.x + rayLength * facingX, y: player.y + rayLength * facingY };
enemies.forEach(enemy => {
  if (isInRangeOfRay(enemy, rayOrigin, rayEnd) && !enemy.hitByRay) {
    enemy.takeDamage(weapon.damage * player.damageMultiplier);
    enemy.hitByRay = true;
  }
});
```

**レベルアップ選択肢生成**
```typescript
function generateLevelUpChoices(player: Player): LevelUpChoice[] {
  const pool: LevelUpChoice[] = [];

  // 装備中の武器でレベルアップ可能なもの
  player.weapons.forEach(w => {
    if (w.level < w.maxLevel) pool.push({ type: 'weaponUp', weapon: w });
  });

  // 未装備の武器
  ALL_WEAPONS.filter(w => !player.weapons.some(pw => pw.id === w.id)).forEach(w => {
    pool.push({ type: 'newWeapon', weapon: w });
  });

  // コアステータス強化
  pool.push({ type: 'stat', stat: 'speed', value: 5 });
  pool.push({ type: 'stat', stat: 'damage', value: 10 });
  pool.push({ type: 'stat', stat: 'attackSpeed', value: 10 });

  // シャッフルして 3 つ返す
  shuffle(pool);
  return pool.slice(0, 3);
}
```

**武器レベルアップ時のランダム強化**
```typescript
function upgradeWeapon(weapon: IWeapon): void {
  const param = weapon.upgradeParams[Math.floor(Math.random() * weapon.upgradeParams.length)];
  param.apply(weapon);
  weapon.level++;
}
```

**レベルアップ XP 閾値計算**
```typescript
// baseXP = 100, exponential: 100 * 2^(level-1)
// Lv1→2: 100, Lv2→3: 200, Lv3→4: 400, Lv4→5: 800, ...
function xpToNextLevel(level: number): number {
  return 100 * Math.pow(2, level - 1);
}
```

**敵スポーン間隔**
```typescript
// タイマー経過時間に応じて間隔変更
function getSpawnInterval(elapsedSeconds: number): number {
  if (elapsedSeconds < 600) return 2.0;    // 0-10分
  if (elapsedSeconds < 1200) return 1.0;  // 10-20分
  return 0.5;                            // 20分以降
}
```

---

## 5. アーキテクチャと設計図 Architecture and Diagrams

### 5.1 図の選択方針

- メインゲームループとエンティティの関係 → **クラス図**
- ゲーム状態遷移（プレイ中 / レベルアップ / ゲームオーバー / クリア） → **状態遷移図**
- レベルアップ UI のデータフロー → **シーケンス図**

### 5.2 クラス図 Class Diagram

```mermaid
classDiagram
    class Game {
        +player: Player
        +enemies: Enemy[]
        +gems: Gem[]
        +projectiles: Projectile[]
        +timer: Timer
        +spawner: Spawner
        +levelManager: LevelManager
        +isPaused: boolean
        +isGameOver: boolean
        +isClear: boolean
        +update(dt: number): void
        +draw(ctx: CanvasRenderingContext2D): void
        +handleLevelUp(choices: LevelUpChoice[]): void
        +handleRestart(): void
    }

    class Player {
        <<implements IEntity>>
        +position: Position
        +hp: number
        +maxHp: number
        +level: number
        +xp: number
        +xpToNextLevel: number
        +speed: number
        +damageMultiplier: number
        +attackSpeedMultiplier: number
        +weapons: Weapon[]
        +update(dt: number, game: Game): void
        +addXp(amount: number): void
        +levelUp(): boolean
    }

    class Enemy {
        <<implements IEntity>>
        +position: Position
        +speed: number
        +hp: number
        +maxHp: number
        +damage: number
        +enemyType: EnemyType
        +update(dt: number, playerPos: Position): void
        +takeDamage(amount: number): void
    }

    class Gem {
        +position: Position
        +xpValue: number
        +isCollected: boolean
        +update(dt: number, playerPos: Position): void
    }

    class Weapon {
        <<interface>>
        +id: string
        +name: string
        +level: number
        +maxLevel: number
        +damage: number
        +cooldown: number
        +range: number
        +cooldownTimer: number
        +upgradeParams: WeaponUpgradeParam[]
        +attack(playerPos: Position, enemies: Enemy[], dt: number): void
        +upgrade(): void
    }

    class WeaponUpgradeParam {
        <<interface>>
        +name: string
        +apply(weapon: Weapon): void
    }

    class HolyRay {
        +direction: Direction
        +rayLength: number
    }

    class AcidBottle {
        +explosionRadius: number
        +projectileSpeed: number
    }

    class Gatling {
        +bulletSpeed: number
        +bulletLifetime: number
    }

    class Cannon {
        +swingRadius: number
        +swingAngle: number
    }

    class MagicMista {
        +mistRadius: number
        +poisonDamagePerTick: number
    }

    class DragonsEye {
        +chainCount: number
        +chainRange: number
    }

    class Spawner {
        +spawnInterval: number
        +spawnTimer: number
        +maxEnemies: number
        +spawnCount: number
        +spawn(game: Game): void
    }

    class LevelManager {
        +pendingLevelUp: boolean
        +choices: LevelUpChoice[]
        +generateChoices(player: Player): LevelUpChoice[]
        +applyChoice(choice: LevelUpChoice, player: Player): void
    }

    class Timer {
        +elapsed: number
        +update(dt: number): void
    }

    class InputManager {
        +keysDown: Set~string~
        +keydown(e: KeyboardEvent): void
        +keyup(e: KeyboardEvent): void
        +isDown(key: string): boolean
        +consumeDirection(): Direction|null
    }

    class Renderer {
        +canvas: HTMLCanvasElement
        +ctx: CanvasRenderingContext2D
        +render(game: Game): void
    }

    class HUD {
        +render(game: Game, ctx: CanvasRenderingContext2D): void
    }

    class LevelUpUI {
        +render(choices: LevelUpChoice[], ctx: CanvasRenderingContext2D): void
        +onSelect(index: number): void
    }

    class GameOverUI {
        +render(game: Game, ctx: CanvasRenderingContext2D): void
    }

    class ClearUI {
        +render(game: Game, ctx: CanvasRenderingContext2D): void
    }

    %% Relationships
    Game "1" --> "1" Player : contains
    Game "1" --> "*" Enemy : contains
    Game "1" --> "*" Gem : contains
    Game "1" --> "*" Projectile : contains
    Game "1" --> "1" Timer : contains
    Game "1" --> "1" Spawner : contains
    Game "1" --> "1" LevelManager : contains

    Player "1" --> "*" Weapon : has

    Weapon <|-- HolyRay : implements
    Weapon <|-- AcidBottle : implements
    Weapon <|-- Gatling : implements
    Weapon <|-- Cannon : implements
    Weapon <|-- MagicMista : implements
    Weapon <|-- DragonsEye : implements

    Game "1" --> "1" Renderer : uses
    Renderer --> HUD : uses
    Renderer --> LevelUpUI : uses
    Renderer --> GameOverUI : uses
    Renderer --> ClearUI : uses
```

### 5.3 その他の図

#### 5.3.1 状態遷移図

```mermaid
stateDiagram-v2
    [*] --> Playing
    Playing --> LevelUp: XP がレベル上限に達する
    LevelUp --> Playing: 選択肢を選択
    Playing --> GameOver: HP が 0 に達する
    GameOver --> [*]: リスタート
    Playing --> Clear: タイマー 20 分到達
    Clear --> [*]: もう一度プレイ
```

#### 5.3.2 ゲームループシーケンス図

```mermaid
sequenceDiagram
    participant RAF as requestAnimationFrame
    participant Game
    participant InputManager
    participant Player
    participant Spawner
    participant Enemies
    participant Gems
    participant Renderer
    participant HUD
    participant UI as LevelUp/GameOver/Clear UI

    RAF->>Game: update(dt)
    Game->>InputManager: consumeDirection()
    InputManager-->>Game: Direction | null
    alt ゲーム進行中
        Game->>Player: update(dt, game)
        Game->>Spawner: spawn(game)
        Game->>Enemies: update(dt, playerPos)
        Game->>Gems: update(dt, playerPos)
        Game->>Player: checkWeaponCooldowns(dt)
        Game->>HUD: render(ctx)
    else レベルアップ中
        Game->>UI: renderLevelUp(choices, ctx)
        UI-->>Game: choiceIndex
        Game->>Player: applyUpgrade(choice)
    else ゲームオーバー
        Game->>UI: renderGameOver(game, ctx)
    else クリア
        Game->>UI: renderClear(game, ctx)
    end
    Game->>Renderer: render(ctx)
    Renderer->>Game: draw everything on canvas
```

---

## 6. テスト戦略 Test Strategy

### 6.1 テストの種類

| テスト種別 | モック対象 | テスト観点 |
|-----------|-----------|-----------|
| Unit | なし | エンティティ HP 計算、レベルアップ選択肢生成、タイマー遷移、入力状態管理 |
| Unit | Spawner | スポーン間隔、敵数上限、敵の種類比率 |
| Unit | LevelManager | 選択肢の生成ルール（最大レベル武器は除く等）、ステータス適用後の計算 |
| Unit | Collision | 矩形衝突、点と円の衝突 |
| Integration | 一部モック | Player + Weapon の連携（攻撃→敵 HP 減少→ジェムドロップ） |

### 6.2 カバレッジ対象

| 対象 | カバレッジ目標 |
|------|---------------|
| ゲームロジック（Game, Player, Enemy, Gem） | 100% |
| 武器攻撃ロジック | 100% |
| レベルアップロジック | 100% |
| 衝突判定 | 100% |
| UI 描画ロジック | 70%（描画自体はテスト困難なため） |

---

## 7. 実装タスクリスト Implementation Plan

### Phase 1: プロジェクト初期化と基盤

- [ ] **Task-01**: Vite + TypeScript プロジェクト作成 (`npm create vite`)、`package.json` 設定
- [ ] **Task-02**: ESLint + Prettier 設定（strict モード、型チェックルール）
- [ ] **Task-03**: `src/game/config.ts` にゲーム定数（敵パラメータ、レベルアップ値等）を定義
- [ ] **Task-04**: `src/input.ts` で `InputManager` 実装（キーボード状態管理）
- [ ] **Task-05**: `src/game/entities/entity.ts` で `IEntity` インターフェースと基底クラスを定義

**成果物**: `package.json`, `tsconfig.json`, `eslint.config.js`, `.prettierrc`, `src/game/config.ts`, `src/input.ts`, `src/game/entities/entity.ts`

### Phase 2: エンティティ実装

- [ ] **Task-06**: `src/game/entities/player.ts` — Player クラス（移動、HP, XP, レベル、ステータス、`xpToNextLevel = 100 × 2^(level-1)`）
- [ ] **Task-07**: `src/game/entities/enemy.ts` — Enemy クラス（追跡、HP、タイプ別パラメータ: ゾンビ/スケルトン/ドラゴン/ミニボス/スケアボス）
- [ ] **Task-08**: `src/game/entities/gem.ts` — Gem クラス（ドロップ、回収、**消滅しない**、データ上限200個）
- [ ] **Task-09**: `tests/entities.test.ts` — エンティティのユニットテスト（移動、HP 計算、XP 加算、ジェム永駐確認）

**成果物**: `src/game/entities/player.ts`, `src/game/entities/enemy.ts`, `src/game/entities/gem.ts`, `tests/entities.test.ts`

### Phase 3: 武器システム

- [ ] **Task-10**: `src/game/weapons/weapon.ts` — `IWeapon` インターフェース、`WeaponUpgradeParam` インターフェース、`WeaponConfig` 型定義
- [ ] **Task-11**: `src/game/weapons/holy_ray.ts` — ホーリーレイ実装（`upgradeParams` 定義含む）
- [ ] **Task-12**: `src/game/weapons/acid_bottle.ts` — アキッドボタム実装
- [ ] **Task-13**: `src/game/weapons/gatling.ts` — ガトリング実装
- [ ] **Task-14**: `src/game/weapons/cannon.ts` — カンナ実装
- [ ] **Task-15**: `src/game/weapons/magic_mista.ts` — マジックミスタ実装
- [ ] **Task-16**: `src/game/weapons/dragons_eye.ts` — ドラゴンズアイ実装
- [ ] **Task-17**: `tests/weapons.test.ts` — 武器の攻撃ロジック + ランダム強化ロジックのテスト

**成果物**: `src/game/weapons/` 全ファイル, `tests/weapons.test.ts`

### Phase 4: ゲームシステム

- [ ] **Task-18**: `src/game/systems/spawner.ts` — 敵スポーン管理（2.0s/1.0s/0.5s の段階変化、敵数上限500、タイプ比率）
- [ ] **Task-19**: `src/game/systems/leveling.ts` — レベルアップ管理（3 選択肢生成、武器ランダム強化、ステータス適用）
- [ ] **Task-20**: `src/game/systems/collision.ts` — 衝突判定ユーティリティ（矩形、円、線）
- [ ] **Task-21**: `src/game/systems/timer.ts` — タイマー（経過時間管理、10 分/20 分のフェーズ切り替え）
- [ ] **Task-22**: `tests/systems.test.ts` — システムのユニットテスト

**成果物**: `src/game/systems/` 全ファイル, `tests/systems.test.ts`

### Phase 5: ゲームメインクラスとループ

- [ ] **Task-23**: `src/game/game.ts` — Game クラス（メインループ、状態管理、エンティティ統合）
- [ ] **Task-24**: `tests/game.test.ts` — Game クラスのユニットテスト

**成果物**: `src/game/game.ts`, `tests/game.test.ts`

### Phase 6: UI / レンダリング

- [ ] **Task-25**: `src/ui/renderer.ts` — Canvas リレンダラー（全体描画、カメラ位置追従）
- [ ] **Task-26**: `src/ui/hud.ts` — HUD（タイマー、HP バー、XP バー、武器アイコン）
- [ ] **Task-27**: `src/ui/levelup_ui.ts` — レベルアップ UI（3 選択肢表示、クリック/キー選択）
- [ ] **Task-28**: `src/ui/gameover_ui.ts` — ゲームオーバー UI
- [ ] **Task-29**: `src/ui/clear_ui.ts` — クリア UI
- [ ] **Task-30**: `public/index.html` — HTML テンプレート（Canvas 配置、スタイル）

**成果物**: `src/ui/` 全ファイル, `public/index.html`

### Phase 7: エントリポイントと統合

- [ ] **Task-31**: `src/main.ts` — エントリポイント（Game 起動、イベントリスナ設定）
- [ ] **Task-32**: 全テスト実行、ESLint/Prettier チェック
- [ ] **Task-33**: ビルド確認（`npm run build`）
- [ ] **Task-34**: ブラウザで動作確認（PC Chrome）

**成果物**: `src/main.ts`, `dist/` ビルド出力

### Phase 8: ドキュメント更新

- [ ] **Task-35**: `README.md` 作成（プロジェクト概要、ビルド方法、プレイ方法）
- [ ] **Task-36**: 計画書の状態更新（完了タスクをチェック）
- [ ] **Task-37**: 仕様書 `REQUIREMENTS.md` の見直し・更新

---

## 8. 完了の定義 Definition of Done

### 8.1 機能 DoD Functional DoD

- [ ] すべての AC が満たされていること
- [ ] Phase 1〜7 のタスクが全て [x] になっていること
- [ ] ブラウザ（Chrome 120+）で以下が動作すること:
  - プレイヤー移動が 60 FPS で滑らか
  - 敵がスポーンし追跡してくる
  - 自動攻撃がクールダウンに従い動作
  - XP ジェムのドロップ・回収
  - レベルアップ UI の表示・選択
  - ゲームオーバー/クリア画面の表示
  - リスタート動作

### 8.2 品質 DoD Quality DoD

- [ ] `npm run test` が全てパス
- [ ] `npm run lint` がエラーなし
- [ ] `npm run format` でフォーマット済み
- [ ] `npm run build` がエラーなし
- [ ] TypeScript strict モードで型エラーなし
- [ ] `docs/plans/260628-s01-vampire-survivors-game.md` のタスクリストが更新済み
- [ ] `docs/REQUIREMENTS.md` が最新

---

## 9. 懸念事項と未確定事項 Concerns and Questions

### 9.1 技術的な懸念点

| # | 懸念 | 対応方針 |
|---|------|---------|
| C-01 | 500 匹の敵 + 200 ジェム + エフェクトを 60 FPS で維持できるか | Canvas 2D の描画コストが問題になる可能性。描画は `ctx.save()`/`restore()` を使い、非表示エンティティはスキップ。必要に応じてオブジェクトプールを導入。 |
| C-02 | レベルアップ選択肢のランダム性が偏る（同じ武器が連続して選ばれる等） | 重なり制限（直前の選択肢と同一武器は除外）を検討。ただし MVP では簡易ランダムで。 |
| C-03 | ホーリーレイの貫通判定が複雑 | 簡易的な「方向 + 距離 + 角度」で判定。厳密な線分と円の交差は不要。 |

### 9.2 決定済み事項

| # | 事項 | 決定内容 |
|---|------|---------|
| Q-01 | レベルアップの XP 閾値計算式 | 案B: `xpToNextLevel = baseXP × 2^(level-1)`（100, 200, 400, 800, 1600…） |
| Q-02 | 敵の初期スポーン間隔 | 案B: 2.0s → 1.0s（10分）→ 0.5s（20分） |
| Q-03 | ジェムの消滅時間 | **消滅しない**（プレイヤーが回収するまで永駐、データ上限200個） |
| Q-04 | 武器のレベルアップ時のパラメータ変化 | 案C: レベルアップ時にランダムに1パラメータ強化（Vampire Survivors 方式） |

### 9.3 プロトタイプとして許容するリスク

- ゲームバランスの未調整（敵が強すぎたり弱すぎたり）
- エフェクトの簡易化（粒子エフェクトなし、簡易形状描画のみ）
- 衝突判定の簡易化（矩形ベース、厳密な形状判定はなし）

### 9.4 将来的な拡張に伴うリスク

- リランデ機能追加時にエンティティのシリアライズ/デシリアライズが必要になる可能性がある → 型設計時に `toJSON()`/`fromJSON()` を考慮可能だが、MVP では省略
- パワーアップアイテム追加時は `IPowerUp` インターフェースが必要 → 現時点では `IWeapon` と同様の拡張性を持たせておけば対応可能

---

## 10. 参考ドキュメント

| ドキュメント | パス |
|-------------|------|
| 要求仕様書 | `docs/REQUIREMENTS.md` |
| ゲーム定数 | `src/game/config.ts`（Phase 1 で作成予定） |
