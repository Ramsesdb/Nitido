import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// [label] and [value] at the two ends of a line, like a Row where the label
/// takes the rest of the width. The value goes below when the line is too short
/// for both, so a big amount never breaks the words of a name.
class LabelValueRow extends MultiChildRenderObjectWidget {
  LabelValueRow({
    super.key,
    required Widget label,
    required Widget value,
    this.alignBottom = false,
  }) : super(
         children: [
           label,
           // Smaller instead of broken when it is wider than the whole line
           FittedBox(fit: BoxFit.scaleDown, child: value),
         ],
       );

  /// Align the bottom of both in one line, instead of their centers
  final bool alignBottom;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLabelValueRow(alignBottom, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderLabelValueRow)
      ..alignBottom = alignBottom
      ..textDirection = Directionality.of(context);
  }
}

class _ParentData extends ContainerBoxParentData<RenderBox> {}

typedef _Offsets = ({Size size, Offset label, Offset value});

class _RenderLabelValueRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ParentData> {
  _RenderLabelValueRow(this._alignBottom, this._textDirection);

  static const _spacing = 8.0;

  bool _alignBottom;
  set alignBottom(bool value) {
    if (value == _alignBottom) return;
    _alignBottom = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _label => firstChild!;
  RenderBox get _value => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ParentData) child.parentData = _ParentData();
  }

  /// The constraints of both children and where they go in a line of [width].
  ({BoxConstraints label, BoxConstraints value, _Offsets offsets}) _arrange(
    double width,
    ChildLayouter layout,
  ) {
    var valueConstraints = const BoxConstraints();
    var value = layout(_value, valueConstraints);

    // One line, unless the label would break a word or get too narrow
    final rest = width - value.width - _spacing;
    final beside =
        rest >= _label.getMinIntrinsicWidth(double.infinity) &&
        (rest >= width * 0.4 ||
            rest >= _label.getMaxIntrinsicWidth(double.infinity));

    final labelConstraints = BoxConstraints.tightFor(
      width: beside ? rest : width,
    );
    final label = layout(_label, labelConstraints);

    if (!beside && value.width > width) {
      valueConstraints = BoxConstraints(maxWidth: width);
      value = layout(_value, valueConstraints);
    }

    final height = beside
        ? max(label.height, value.height)
        : label.height + value.height;
    final position = _alignBottom ? 1.0 : 0.5;

    Offset at(double x, double y, Size child) => Offset(
      _textDirection == TextDirection.ltr ? x : width - child.width - x,
      y,
    );

    return (
      label: labelConstraints,
      value: valueConstraints,
      offsets: (
        size: Size(width, height),
        label: at(0, beside ? (height - label.height) * position : 0, label),
        value: beside
            ? at(width - value.width, (height - value.height) * position, value)
            : at(0, label.height, value),
      ),
    );
  }

  @override
  void performLayout() {
    final offsets = _arrange(
      constraints.maxWidth,
      ChildLayoutHelper.layoutChild,
    ).offsets;

    (_label.parentData! as _ParentData).offset = offsets.label;
    (_value.parentData! as _ParentData).offset = offsets.value;
    size = constraints.constrain(offsets.size);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    _arrange(
      constraints.maxWidth,
      ChildLayoutHelper.dryLayoutChild,
    ).offsets.size,
  );

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final row = _arrange(
      constraints.maxWidth,
      ChildLayoutHelper.dryLayoutChild,
    );

    final label =
        BaselineOffset(_label.getDryBaseline(row.label, baseline)) +
        row.offsets.label.dy;
    final value =
        BaselineOffset(_value.getDryBaseline(row.value, baseline)) +
        row.offsets.value.dy;

    return label.minOf(value).offset;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  double computeMinIntrinsicWidth(double height) => max(
    _label.getMinIntrinsicWidth(height),
    _value.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _label.getMaxIntrinsicWidth(height) +
      _spacing +
      _value.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) => getDryLayout(
    BoxConstraints(
      maxWidth: width.isFinite ? width : getMaxIntrinsicWidth(double.infinity),
    ),
  ).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
