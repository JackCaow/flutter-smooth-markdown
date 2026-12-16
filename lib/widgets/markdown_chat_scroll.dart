import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A scroll controller for one chat viewport. Content follows the newest end
/// until the reader scrolls away. Scrolling back or calling [jumpToLatest]
/// resumes following. Works with a ListView or a CustomScrollView of slivers.
class MarkdownChatScrollController extends ScrollController {
  MarkdownChatScrollController({
    bool initiallyFollowing = true,
    this.resumeDistance = 16,
    this.followDuration = Duration.zero,
    super.initialScrollOffset,
    super.keepScrollOffset = false,
    super.debugLabel,
  }) : assert(resumeDistance >= 0),
       _following = ValueNotifier(initiallyFollowing);

  /// Distance in logical pixels at which scrolling toward the end reattaches.
  final double resumeDistance;

  /// Optional glide for incremental growth at the latest edge.
  ///
  /// Initial placement, explicit jumps, large changes, and reduced motion
  /// stay immediate. Use e.g. 135 ms for a streaming chat.
  final Duration followDuration;
  final ValueNotifier<bool> _following;
  bool _scheduled = false;
  bool _immediate = false;
  bool _disposed = false;

  /// Listen to this to show a jump-to-latest action while reading history.
  ValueListenable<bool> get following => _following;

  /// Stops automatic jumps without changing the current offset.
  void pauseFollowing() {
    _following.value = false;
    if (positions.length == 1) (position as _ChatPosition).cancelFollow();
  }

  /// Reattaches to the latest content, including content laid out next frame.
  void jumpToLatest() {
    _following.value = true;
    _scheduleFollow(immediate: true);
  }

  void _scheduleFollow({required bool immediate}) {
    if (!_following.value || _disposed) return;
    _immediate |= immediate;
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      final jump = _immediate;
      _immediate = false;
      if (_disposed || !_following.value || positions.length != 1) return;
      final chat = position as _ChatPosition;
      if (!chat.hasContentDimensions) return;
      final end = chat.latest;
      final distance = end - chat.pixels;
      if (!end.isFinite || distance.abs() <= 0.5) return;
      if (!jump && followDuration > Duration.zero) {
        if (chat.interacting) return;
        if ((chat._reversed ? distance < 0 : distance > 0) &&
            distance.abs() <= chat.viewportDimension * .6 &&
            !chat.reduceMotion) {
          chat.glide(end);
          return;
        }
      }
      chat.jumpTo(end);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _ChatPosition(
    physics: physics,
    context: context,
    oldPosition: oldPosition,
    owner: this,
  );

  @override
  void dispose() {
    _disposed = true;
    _following.dispose();
    super.dispose();
  }
}

class _ChatPosition extends ScrollPositionWithSingleContext {
  _ChatPosition({
    required super.physics,
    required super.context,
    required this.owner,
    super.oldPosition,
  }) : super(
         initialPixels: owner.initialScrollOffset,
         keepScrollOffset: owner.keepScrollOffset,
       );

  final MarkdownChatScrollController owner;
  RenderViewportBase? _viewport;
  RenderBox? _historyRow;
  double _historyOffset = 0;

  // In a reversed list the streaming message precedes older messages in
  // layout order. Pin a visible history row using its measured layout offset.
  // Changes at the far end of the list must not move the reader.
  double? _rowOffset(RenderBox? row) {
    final sliver = row?.parent;
    final data = row?.parentData;
    if (row?.attached != true ||
        sliver is! RenderSliverMultiBoxAdaptor ||
        data is! SliverMultiBoxAdaptorParentData ||
        data.keptAlive ||
        data.layoutOffset == null) {
      return null;
    }
    return sliver.constraints.precedingScrollExtent + data.layoutOffset!;
  }

  void _rememberHistoryRow() {
    if (_viewport?.attached != true) {
      void findViewport(RenderObject object) {
        if (object is RenderViewportBase) {
          if (identical(object.offset, this)) _viewport = object;
          return;
        }
        if (_viewport?.attached != true) object.visitChildren(findViewport);
      }

      final root = context.notificationContext?.findRenderObject();
      if (root != null) findViewport(root);
    }
    _historyRow = null;
    final center = pixels + viewportDimension / 2;
    var nearest = double.infinity;
    void visit(RenderObject object) {
      if (object is RenderSliverMultiBoxAdaptor) {
        for (
          var row = object.firstChild;
          row != null;
          row = object.childAfter(row)
        ) {
          final offset = _rowOffset(row);
          if (offset == null) continue;
          final distance = (offset - center).abs();
          if (distance < nearest) {
            _historyRow = row;
            _historyOffset = offset;
            nearest = distance;
          }
        }
      } else if (object is RenderSliver) {
        object.visitChildren(visit);
      }
    }

    _viewport?.visitChildren(visit);
  }

  ScrollActivity? _glide;
  bool get interacting =>
      activity is DragScrollActivity || activity is HoldScrollActivity;
  bool get reduceMotion =>
      context.notificationContext
          ?.getInheritedWidgetOfExactType<MediaQuery>()
          ?.data
          .disableAnimations ??
      WidgetsBinding
          .instance
          .platformDispatcher
          .accessibilityFeatures
          .disableAnimations;

  void glide(double end) {
    unawaited(
      animateTo(end, duration: owner.followDuration, curve: Curves.easeOutQuad),
    );
    _glide = activity;
  }

  void cancelFollow() {
    if (_glide != null && identical(activity, _glide)) goIdle();
    _glide = null;
  }

  bool get _reversed =>
      axisDirection == AxisDirection.up || axisDirection == AxisDirection.left;
  double get latest => _reversed ? minScrollExtent : maxScrollExtent;

  void _trackMove(double previous) {
    if (!hasContentDimensions || pixels == previous || owner._disposed) return;
    final oldDistance = (latest - previous).abs();
    final distance = (latest - pixels).abs();
    if (outOfRange || (_glide != null && identical(activity, _glide))) return;
    if (distance > oldDistance) {
      owner._following.value = false;
    } else if (distance <= owner.resumeDistance) {
      owner._following.value = true;
    }
  }

  @override
  double setPixels(double newPixels) {
    final previous = pixels;
    final overscroll = super.setPixels(newPixels);
    _trackMove(previous);
    return overscroll;
  }

  @override
  void pointerScroll(double delta) {
    final previous = pixels;
    super.pointerScroll(delta);
    _trackMove(previous);
  }

  @override
  void jumpTo(double value) {
    final previous = pixels;
    super.jumpTo(value);
    _trackMove(previous);
  }

  @override
  bool applyContentDimensions(double minScrollExtent, double maxScrollExtent) {
    if (_reversed && !owner._following.value) {
      final offset = _rowOffset(_historyRow);
      if (offset != null && (offset - _historyOffset).abs() > 0.01) {
        final adjusted = (pixels + offset - _historyOffset).clamp(
          minScrollExtent,
          maxScrollExtent,
        );
        _historyOffset = offset;
        if (adjusted != pixels) {
          correctBy(adjusted - pixels);
          return false;
        }
      }
      _rememberHistoryRow();
    } else {
      _historyRow = null;
    }
    final initial = !hasContentDimensions;
    final changed =
        initial ||
        (_reversed
            ? this.minScrollExtent != minScrollExtent
            : this.maxScrollExtent != maxScrollExtent);
    final applied = super.applyContentDimensions(
      minScrollExtent,
      maxScrollExtent,
    );
    if (changed) owner._scheduleFollow(immediate: initial);
    return applied;
  }
}
