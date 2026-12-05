import 'package:flutter/material.dart';

/// 转场时长与曲线的集中定义。
///
/// 所有页面动画统一引用这里，避免各页面自造 Duration/Curve。数值来自
/// card_expand_route 原宿主应用长期调校的结果，沿用可保持一致的观感。
abstract final class MotionDuration {
  /// 微交互（按压反馈、图标切换）。
  static const Duration micro = Duration(milliseconds: 150);

  /// 普通过渡（状态切换、开关）。
  static const Duration normal = Duration(milliseconds: 280);

  /// Container Transform 等页面过渡。
  static const Duration container = Duration(milliseconds: 400);

  /// 大型页面转场（普通全屏页面）。
  static const Duration page = Duration(milliseconds: 480);

  /// 任何普通动画都不应超过的上限。
  static const Duration max = Duration(milliseconds: 600);
}

/// 动效总开关。
///
/// 宿主可接入自己的「简化动效」设置或低内存检测：置为 false 后，本包
/// 所有时长归零、过渡退化为瞬时切换。系统 Reduce Motion 仍然单独生效。
abstract final class CardExpandMotion {
  static bool effectsEnabled = true;
}

/// 与 [CardExpandMotion.effectsEnabled] 联动的时长换算。
Duration effectsDuration(Duration duration) =>
    CardExpandMotion.effectsEnabled ? duration : Duration.zero;

AnimationStyle effectsAnimationStyle({
  Duration duration = MotionDuration.normal,
  Duration reverseDuration = MotionDuration.micro,
  Curve curve = MotionCurve.easeOut,
  Curve reverseCurve = MotionCurve.easeIn,
}) {
  return AnimationStyle(
    duration: effectsDuration(duration),
    reverseDuration: effectsDuration(reverseDuration),
    curve: curve,
    reverseCurve: reverseCurve,
  );
}

/// 集中管理的 reduced-motion 判定，供无法依赖隐式动画的组件使用。
bool reduceMotion(BuildContext context) {
  if (!CardExpandMotion.effectsEnabled) return true;
  final media = MediaQuery.maybeOf(context);
  return media?.disableAnimations == true ||
      media?.accessibleNavigation == true;
}

Duration motionDuration(BuildContext context, Duration duration) =>
    reduceMotion(context) ? Duration.zero : duration;

abstract final class MotionCurve {
  /// 默认缓出：进入/展开/出现。
  static const Curve easeOut = Curves.easeOutCubic;

  /// 缓入缓出：往返、收起。
  static const Curve easeInOut = Curves.easeInOutCubic;

  /// 缓入：退出/收起时用。
  static const Curve easeIn = Curves.easeInCubic;

  /// 强调感（点缀）。
  static const Curve emphasize = Curves.easeOutBack;

  /// iOS-like 的慢速减速曲线：接近原生 spring 的“有惯性但不弹”的观感。
  static const Curve iosSpring = Cubic(0.20, 0.00, 0.00, 1.00);
}
