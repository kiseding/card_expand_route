## 0.1.0

- 从 Koyze 应用拆出首个公开版本。
- `expandablePage`：卡片矩形 → 全屏的 morph 转场，兼容 go_router 的 pageBuilder 重跑与嵌套路由。
- `EdgeSwipeDismiss`：所有平台统一的自绘左缘右滑返回，支持整页右滑。
- `TransitionSnapshot`：转场期间以位图代替实时页面，减少每帧重绘。
- `TransitionStart`：把页面转场起点推迟到首帧画完，避免「点下去卡一下」。
- `CardExpandMotion.effectsEnabled`：宿主可接入自己的低内存 / 简化动效开关。
