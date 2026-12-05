import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// 把页面转场的起点推迟到首帧画完。
///
/// 新页面推入的那一帧要先构建、布局，页面重的时候这一步就要几十毫秒。
/// 动画若从这一帧开始计时，下一帧会直接跳过一大截，看起来就是「卡一下」。
/// 推迟起点后动画从 0 平滑播到 1（总时长不变），代价只是起步晚一两帧。
abstract final class TransitionStart {
  static bool _holding = false;

  /// 当前是否处在「首帧还没画完」的那一帧里。
  static bool get holding => _holding;

  /// 在路由的 `didPush` 里调用：这一帧之内新起的前进动画都停在起点。
  static void hold() {
    if (_holding) return;
    _holding = true;
    SchedulerBinding.instance.addPostFrameCallback((_) => _holding = false);
  }

  static final Expando<_DeferredStart> _cache = Expando<_DeferredStart>();

  /// 包装转场动画：推入时延后起步（见 [hold]），手势与反向动画照常跟手。
  ///
  /// 必须按 [parent] 缓存：`transitionsBuilder` 每次重建都会重新调用这里，
  /// 每次返回新包装就会丢掉「首帧走到哪了」的记录，动画会原地跳一下。
  static Animation<double> of(Animation<double> parent) =>
      _cache[parent] ??= _DeferredStart(parent);
}

class _DeferredStart extends Animation<double>
    with AnimationWithParentMixin<double> {
  _DeferredStart(this.parent) {
    parent.addStatusListener((status) {
      if (status == AnimationStatus.forward && parent.value == 0) {
        // 从 0 起步的前进动画（页面推入）才需要推迟；中途续播不推迟。
        _fromZero = true;
      }
      if (status != AnimationStatus.forward) {
        _fromZero = false;
        _start = null;
      }
    });
  }

  @override
  final Animation<double> parent;

  /// 这次前进是从 0 开始的（只有推入时是这样，才延后起步）。
  bool _fromZero = false;

  /// 首帧画完之后原动画已经走到的位置；之后把 [_start]..1 映射成 0..1。
  double? _start;

  @override
  double get value {
    final current = parent.value;
    if (parent.status != AnimationStatus.forward) return current;
    if (TransitionStart._holding) return _fromZero ? 0 : current;
    if (!_fromZero) return current;
    final start = _start ??= current;
    return start >= 1 ? 1 : ((current - start) / (1 - start)).clamp(0.0, 1.0);
  }
}
