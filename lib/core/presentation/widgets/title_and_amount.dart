import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A title and its amount in one line, without breaking a word of the title:
/// when both do not fit, the amount goes below the title, at the end.
class TitleAndAmount extends MultiChildRenderObjectWidget {
  TitleAndAmount({
    super.key,
    required Widget title,
    required Widget amount,
    this.titleShare = 0.4,
    this.spacing = 8,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  }) : super(
         children: [
           title,
           // It can be a bit smaller before going below the title
           FittedBox(fit: BoxFit.scaleDown, child: amount),
         ],
       );

  /// The part of the width that a longer title keeps at least, when it is in
  /// the same line as the amount.
  final double titleShare;

  /// Between the title and the amount of the same line.
  final double spacing;

  /// How they are aligned in the same line: start, center or end.
  final CrossAxisAlignment crossAxisAlignment;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTitleAndAmount(
        titleShare,
        spacing,
        crossAxisAlignment,
        Directionality.of(context),
      );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderTitleAndAmount).update(
      titleShare,
      spacing,
      crossAxisAlignment,
      Directionality.of(context),
    );
  }
}

class _ChildData extends ContainerBoxParentData<RenderBox> {}

/// Where the title and the amount go, and the constraints that they had.
typedef _Arrangement = ({
  Size size,
  Offset title,
  Offset amount,
  BoxConstraints titleConstraints,
  BoxConstraints amountConstraints,
});

class _RenderTitleAndAmount extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ChildData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ChildData> {
  _RenderTitleAndAmount(
    this._titleShare,
    this._spacing,
    this._crossAxisAlignment,
    this._textDirection,
  );

  /// The amount is not drawn smaller than this next to the title.
  static const _minAmountScale = 0.8;

  double _titleShare;
  double _spacing;
  CrossAxisAlignment _crossAxisAlignment;
  TextDirection _textDirection;

  void update(
    double titleShare,
    double spacing,
    CrossAxisAlignment crossAxisAlignment,
    TextDirection textDirection,
  ) {
    if (titleShare == _titleShare &&
        spacing == _spacing &&
        crossAxisAlignment == _crossAxisAlignment &&
        textDirection == _textDirection) {
      return;
    }

    _titleShare = titleShare;
    _spacing = spacing;
    _crossAxisAlignment = crossAxisAlignment;
    _textDirection = textDirection;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ChildData) child.parentData = _ChildData();
  }

  _Arrangement _arrange(BoxConstraints constraints, ChildLayouter layoutChild) {
    final title = firstChild!;
    final amount = lastChild!;

    final amountWidth = amount.getMaxIntrinsicWidth(double.infinity);
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : title.getMaxIntrinsicWidth(double.infinity) + _spacing + amountWidth;

    // Enough for its longest word, and not squeezed
    final titleWidth = max(
      title.getMinIntrinsicWidth(double.infinity).ceilToDouble(),
      min(title.getMaxIntrinsicWidth(double.infinity), width * _titleShare),
    );
    final room = width - _spacing - titleWidth;
    final isOneLine = room >= amountWidth * _minAmountScale;

    final amountConstraints = BoxConstraints(
      maxWidth: isOneLine ? room : width,
    );
    final amountSize = layoutChild(amount, amountConstraints);

    final titleConstraints = BoxConstraints.tightFor(
      width: isOneLine ? width - _spacing - amountSize.width : width,
    );
    final titleSize = layoutChild(title, titleConstraints);

    final size = constraints.constrain(
      Size(
        width,
        isOneLine
            ? max(titleSize.height, amountSize.height)
            : titleSize.height + amountSize.height,
      ),
    );

    double alignY(Size child) => switch (_crossAxisAlignment) {
      CrossAxisAlignment.center => (size.height - child.height) / 2,
      CrossAxisAlignment.end => size.height - child.height,
      _ => 0,
    };
    final isLtr = _textDirection == TextDirection.ltr;

    return (
      size: size,
      title: Offset(
        isLtr ? 0 : size.width - titleSize.width,
        isOneLine ? alignY(titleSize) : 0,
      ),
      amount: Offset(
        isLtr ? size.width - amountSize.width : 0,
        isOneLine ? alignY(amountSize) : titleSize.height,
      ),
      titleConstraints: titleConstraints,
      amountConstraints: amountConstraints,
    );
  }

  @override
  void performLayout() {
    final arrangement = _arrange(constraints, ChildLayoutHelper.layoutChild);
    size = arrangement.size;
    (firstChild!.parentData! as _ChildData).offset = arrangement.title;
    (lastChild!.parentData! as _ChildData).offset = arrangement.amount;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _arrange(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  double? computeDryBaseline(BoxConstraints constraints, TextBaseline type) {
    final arrangement = _arrange(constraints, ChildLayoutHelper.dryLayoutChild);
    final title = BaselineOffset(
      firstChild!.getDryBaseline(arrangement.titleConstraints, type),
    );
    final amount = BaselineOffset(
      lastChild!.getDryBaseline(arrangement.amountConstraints, type),
    );

    return (title + arrangement.title.dy)
        .minOf(amount + arrangement.amount.dy)
        .offset;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  double computeMinIntrinsicWidth(double height) => max(
    firstChild!.getMinIntrinsicWidth(height),
    lastChild!.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      firstChild!.getMaxIntrinsicWidth(height) +
      _spacing +
      lastChild!.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
