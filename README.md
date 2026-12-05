# card_expand_route

Container-transform route transitions for [go_router](https://pub.dev/packages/go_router): a tapped card morphs into a full-screen page, then collapses back into the exact same card. Extracted from the [Koyze](https://github.com/kiseding/Koyze) app, where these behaviors were tuned against real production jank and route-stack bugs.

**What you get**

- **Rect morph** — the page lerps from the card's on-screen rect to full screen. Width tracks the card, height follows proportionally, so short cards are never squashed.
- **go_router native** — returns a `CustomTransitionPage`. Source rects are remembered per `Page.key`, so a `pageBuilder` re-run (any route-stack change) does not lose the transition.
- **Bitmap snapshots** — during the flight the page is drawn once into a texture and re-blitted per frame instead of being rebuilt.
- **Custom edge-swipe dismiss** — the same left-edge back-swipe on every platform, because a custom `PageRoute` never gets iOS's system gesture for free.
- **Same-frame hand-off** — the snapshot swaps back to the live card on the final frame: no blank frame, no flash.

```dart
GoRoute(
  path: '/detail/:id',
  parentNavigatorKey: rootNavigatorKey,
  pageBuilder: (context, state) => expandablePage(
    state.pageKey,
    DetailScreen(id: state.pathParameters['id']!),
  ),
)
```

Without a captured card rect it degrades gracefully to a horizontal slide, so every second-level route in an app can use it. See the [example](example) for the full setup. Apache-2.0.

---

卡片「长成」全屏页的 go_router 转场。从 [Koyze](https://github.com/kiseding/Koyze) 应用中拆出，保留其在真实应用里反复打磨过的行为。

与 Material `OpenContainer` 或 `morphing_sheet` 相比，这个包解决的是**路由级**的问题：

| 能力 | 说明 |
| --- | --- |
| 矩形 morph | 从卡片的屏幕矩形 lerp 到全屏，宽度跟随、高度按同比例，不会把矮卡压扁 |
| go_router 深度集成 | 返回 `CustomTransitionPage`；按 `Page.key` 记住源矩形，兼容改栈时 `pageBuilder` 的重跑 |
| 位图快照 | 转场期间把页面画成一张位图，每帧只贴图一次；结束后立即换回实时绘制 |
| 自绘右滑返回 | 自定义 `PageRoute` 拿不到 iOS 系统手势，因此所有平台统一自绘左缘返回 |
| 快照交棒 | 收拢到源卡片时同帧换回真实卡片，不空帧、不闪切 |

## 安装

```yaml
dependencies:
  card_expand_route: ^0.1.0
  go_router: ^14.8.1
```

## 快速开始

### 1. 用 `expandablePage` 作为二级页的 `pageBuilder`

```dart
GoRoute(
  path: '/detail/:id',
  parentNavigatorKey: rootNavigatorKey,
  pageBuilder: (context, state) => expandablePage(
    state.pageKey,
    DetailScreen(id: state.pathParameters['id']!),
  ),
)
```

没有捕获卡片矩形时会自动退化为横向滑入，所以同一个 app 里所有二级页都可以用它。

### 2. 在卡片点击处捕获原点

给源卡片包一层 `RepaintBoundary` + `CardExpandSourceVisibility`，并在跳转前调用 `captureCardExpandOrigin`：

```dart
CardExpandSourceVisibility(
  sourceKey: cardKey,
  child: RepaintBoundary(
    key: cardKey,
    child: GestureDetector(
      onTap: () async {
        await captureCardExpandOrigin(context);
        if (context.mounted) context.push('/detail/42');
      },
      child: const YourCard(),
    ),
  ),
)
```

`captureCardExpandOrigin` 同时记录几何矩形和一张设备像素密度的位图快照（上限 2x）。GPU 回读是异步的，包内用「代次」机制保证晚到的快照不会配错下一次点击的矩形。

如果只要几何 morph、不要快照（例如列表项频繁变动），可以只调用同步的 `captureCardExpandRect(context)`。

### 3. 特殊页面

```dart
// 整页右滑返回（用于无横向滚动内容的页面）
expandablePage(state.pageKey, const SettingsScreen(), fullWidthSwipe: true)

// 明确不做卡片 morph（丢弃残留原点，避免被下一个页面误用）
expandablePage(state.pageKey, const FullScreenPage(), expandFromCard: false)
```

## 简化动效

宿主可以接入自己的低内存检测或「减少动效」设置：

```dart
CardExpandMotion.effectsEnabled = false; // 所有时长归零
```

系统 Reduce Motion（`MediaQuery.disableAnimations` / `accessibleNavigation`）始终单独生效。

## API

| 符号 | 用途 |
| --- | --- |
| `expandablePage` | 构造带转场的 `CustomTransitionPage` |
| `captureCardExpandOrigin` | 捕获卡片矩形 + 异步位图快照 |
| `captureCardExpandRect` | 只捕获矩形（同步） |
| `CardExpandSourceVisibility` | 收拢期间隐藏真实源卡片，避免与快照重叠 |
| `EdgeSwipeDismiss` | 可单独使用的左缘右滑返回组件 |
| `TransitionSnapshot` | 可单独使用的位图快照组件 |
| `TransitionStart` | 把动画起点推迟到首帧之后 |
| `debugResetCardExpandOrigins` | 测试中清理按路由记住的展开原点 |

## 设计说明

### 为什么按 `Page.key` 记住原点

go_router 每次改路由栈都会重跑整栈的 `pageBuilder`，而 `consumeCardExpandRect` 是一次性的。如果不按 `Page.key` 缓存第一次吃到的源矩形，从叠在上面的设置页返回后会变成不透明普通页：卡片 morph 和自绘右滑都会丢。层级越深越明显（设置 → 本地音乐 → 文件管理）。包内用 `_expandPageSeen` 保证只有 `Page.key` 第一次出现时才消费原点。

### 为什么反向曲线必须线性

`_CardRevealTransition` 里 `t = 1 - animation.value`，反向曲线直接决定收拢节奏。用 `easeInCubic` 时 `animation.value` 在前三分之一被压得很低，窗口在 180ms 动画的第 136ms 就已缩到源卡片大小，剩下 44ms 无事可做，观感是「动效不完整 + 收尾闪一下」。线性把行程摊满整段时间，配合按尺寸判定交棒，每帧都有可见变化。

### 为什么关掉路由级快照

Flutter 默认会把「已稳定」的页面缓存成图层贴图供过渡复用。卡片页是自绘 morph：窗口矩形、内容缩放、快照交接每帧都在变，路由快照与实时绘制交替会在收尾几帧产生「旧画面闪一下」。因此 `_CardExpandRoute.allowSnapshotting` 返回 `false`。

## License

Apache-2.0，与原项目 Koyze 一致。详见 [LICENSE](LICENSE)。
