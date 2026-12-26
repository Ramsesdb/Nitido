import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Shrinks its [child], down to [minScale], so that its longest word fits in a
/// line instead of being broken. With a longer word, the child wraps as usual.
class FitWords extends SingleChildRenderObjectWidget {
  const FitWords({
    super.key,
    required this.minScale,
    required Widget super.child,
  });

  final double minScale;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFitWords(minScale);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderFitWords).minScale = minScale;
  }
}

class _RenderFitWords extends RenderProxyBox {
  _RenderFitWords(this._minScale);

  double _minScale;
  set minScale(double value) {
    if (value == _minScale) return;
    _minScale = value;
    markNeedsLayout();
  }

  /// The one of the last layout.
  double _scale = 1;

  double _scaleFor(double width) {
    final word = child!.getMinIntrinsicWidth(double.infinity);
    return word > width ? max(width / word, _minScale) : 1;
  }

  Matrix4 get _transform => Matrix4.diagonal3Values(_scale, _scale, 1);

  @override
  double computeMinIntrinsicHeight(double width) {
    final scale = _scaleFor(width);
    return child!.getMinIntrinsicHeight(width / scale) * scale;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final scale = _scaleFor(width);
    return child!.getMaxIntrinsicHeight(width / scale) * scale;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final scale = _scaleFor(constraints.maxWidth);
    return constraints.constrain(
      child!.getDryLayout(constraints / scale) * scale,
    );
  }

  @override
  double? computeDryBaseline(BoxConstraints constraints, TextBaseline type) {
    final scale = _scaleFor(constraints.maxWidth);
    final baseline = child!.getDryBaseline(constraints / scale, type);
    return baseline == null ? null : baseline * scale;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final distance = child!.getDistanceToActualBaseline(baseline);
    return distance == null ? null : distance * _scale;
  }

  @override
  void performLayout() {
    _scale = _scaleFor(constraints.maxWidth);
    child!.layout(constraints / _scale, parentUsesSize: true);
    size = constraints.constrain(child!.size * _scale);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_scale == 1) {
      layer = null;
      super.paint(context, offset);
      return;
    }

    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      super.paint,
      oldLayer: layer as TransformLayer?,
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(_transform);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return result.addWithPaintTransform(
      transform: _transform,
      position: position,
      hitTest: (result, position) =>
          super.hitTestChildren(result, position: position),
    );
  }
}
