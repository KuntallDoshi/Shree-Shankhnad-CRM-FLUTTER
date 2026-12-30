import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CrmScrollBehavior extends MaterialScrollBehavior {
  const CrmScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
    PointerDeviceKind.unknown,
  };

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (details.direction == AxisDirection.left ||
        details.direction == AxisDirection.right) {
      return Scrollbar(
        controller: details.controller,
        thumbVisibility: true,
        trackVisibility: true,
        interactive: true,
        child: child,
      );
    }
    return Scrollbar(
      controller: details.controller,
      thumbVisibility: details.controller != null,
      interactive: true,
      child: child,
    );
  }
}

class CrmHorizontalScroll extends StatefulWidget {
  const CrmHorizontalScroll({
    super.key,
    required this.child,
    this.expandToMinWidth = false,
    this.bottomPadding = 12,
  });

  final Widget child;
  final bool expandToMinWidth;
  final double bottomPadding;

  @override
  State<CrmHorizontalScroll> createState() => _CrmHorizontalScrollState();
}

class _CrmHorizontalScrollState extends State<CrmHorizontalScroll> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || !_controller.hasClients) return;
    final position = _controller.position;
    if (position.maxScrollExtent <= 0) return;

    final shiftPressed = HardwareKeyboard.instance.isShiftPressed;
    final delta = event.scrollDelta.dx.abs() > 0
        ? event.scrollDelta.dx
        : (shiftPressed ? event.scrollDelta.dy : 0.0);
    if (delta == 0) return;

    final target = (position.pixels + delta).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (target != position.pixels) {
      position.jumpTo(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerSignal: _handlePointerSignal,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final content = widget.expandToMinWidth && constraints.hasBoundedWidth
              ? ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: widget.child,
                )
              : widget.child;

          return Scrollbar(
            controller: _controller,
            thumbVisibility: true,
            trackVisibility: true,
            interactive: true,
            notificationPredicate: (notification) => notification.depth == 0,
            child: SingleChildScrollView(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              primary: false,
              child: Padding(
                padding: EdgeInsets.only(bottom: widget.bottomPadding),
                child: content,
              ),
            ),
          );
        },
      ),
    );
  }
}

class CrmScrollableTable extends StatefulWidget {
  const CrmScrollableTable({
    super.key,
    required this.child,
    this.maxHeight,
    this.bottomPadding = 12,
  });

  final Widget child;
  final double? maxHeight;
  final double bottomPadding;

  @override
  State<CrmScrollableTable> createState() => _CrmScrollableTableState();
}

class _CrmScrollableTableState extends State<CrmScrollableTable> {
  final ScrollController _verticalController = ScrollController();

  @override
  void dispose() {
    _verticalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = CrmHorizontalScroll(
      expandToMinWidth: true,
      bottomPadding: widget.bottomPadding,
      child: widget.child,
    );
    if (widget.maxHeight == null) return horizontal;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: widget.maxHeight!),
      child: Scrollbar(
        controller: _verticalController,
        thumbVisibility: true,
        trackVisibility: true,
        interactive: true,
        notificationPredicate: (notification) =>
            notification.metrics.axis == Axis.vertical &&
            notification.depth == 0,
        child: SingleChildScrollView(
          controller: _verticalController,
          scrollDirection: Axis.vertical,
          primary: false,
          child: horizontal,
        ),
      ),
    );
  }
}
