/// 卡片展开成全屏页的 go_router 转场。
///
/// 从 Koyze 应用中抽出的转场实现，保留其全部关键行为：
/// - 卡片矩形 → 全屏的 lerp morph，按 Page.key 记住源矩形，
///   兼容 go_router 改栈时 pageBuilder 的重跑
/// - 转场期间以位图快照代替实时页面，避免每帧重绘整页
/// - 自定义 PageRoute 的自绘左缘右滑返回
/// - 快照与真实落点的同帧交棒，无闪切
library;

export 'src/card_expand.dart' show
    CardExpandSourceVisibility,
    EdgeSwipeDismiss,
    captureCardExpandOrigin,
    captureCardExpandRect,
    cardDismissLocked,
    cardDismissOffset,
    cardDismissProgress,
    cardExpandHiddenKey,
    cardExpandSourceHidden,
    consumeCardExpandRect,
    consumeCardExpandSnapshot,
    debugResetCardExpandOrigins,
    edgeDragActive,
    expandablePage;
export 'src/motion_tokens.dart' show
    CardExpandMotion,
    MotionCurve,
    MotionDuration,
    effectsAnimationStyle,
    effectsDuration,
    motionDuration,
    reduceMotion;
export 'src/transition_snapshot.dart' show TransitionSnapshot;
export 'src/transition_start.dart' show TransitionStart;
