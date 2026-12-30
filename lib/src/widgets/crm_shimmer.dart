import 'package:flutter/material.dart';

const List<int> crmPageSizeOptions = [20, 50, 100];

class CrmShimmer extends StatefulWidget {
  const CrmShimmer({super.key, required this.child});

  final Widget child;

  @override
  State<CrmShimmer> createState() => _CrmShimmerState();
}

class _CrmShimmerState extends State<CrmShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void initState() {
    super.initState();
    _controller.repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) => LinearGradient(
          begin: Alignment(-1.5 + _controller.value * 3, 0),
          end: Alignment(-.5 + _controller.value * 3, 0),
          colors: const [
            Color(0xFFE4E7EC),
            Color(0xFFF8FAFC),
            Color(0xFFE4E7EC),
          ],
          stops: const [.2, .5, .8],
        ).createShader(bounds),
        child: child,
      ),
    );
  }
}

class CrmSkeletonBlock extends StatelessWidget {
  const CrmSkeletonBlock({
    super.key,
    this.width,
    required this.height,
    this.radius = 6,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: const Color(0xFFE4E7EC),
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

class CrmTableSkeleton extends StatelessWidget {
  const CrmTableSkeleton({
    super.key,
    this.rows = 7,
    this.rowHeight = 44,
    this.rowRadius = 6,
    this.showHeader = true,
  });

  final int rows;
  final double rowHeight;
  final double rowRadius;
  final bool showHeader;

  @override
  Widget build(BuildContext context) => CrmShimmer(
    child: Column(
      children: [
        if (showHeader) ...[
          CrmSkeletonBlock(height: 40, radius: rowRadius),
          const SizedBox(height: 8),
        ],
        for (var index = 0; index < rows; index++) ...[
          CrmSkeletonBlock(height: rowHeight, radius: rowRadius),
          if (index != rows - 1) const SizedBox(height: 6),
        ],
      ],
    ),
  );
}

class CrmFormSkeleton extends StatelessWidget {
  const CrmFormSkeleton({super.key, this.fields = 4});

  final int fields;

  @override
  Widget build(BuildContext context) => CrmShimmer(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < fields; i++) ...[
            const CrmSkeletonBlock(width: 140, height: 14, radius: 4),
            const SizedBox(height: 8),
            const CrmSkeletonBlock(height: 44, radius: 6),
            const SizedBox(height: 16),
          ],
          const CrmSkeletonBlock(width: 180, height: 42, radius: 6),
        ],
      ),
    ),
  );
}

class CrmCardGridSkeleton extends StatelessWidget {
  const CrmCardGridSkeleton({
    super.key,
    this.count = 12,
    this.tileWidth = 104,
    this.tileHeight = 68,
  });

  final int count;
  final double tileWidth;
  final double tileHeight;

  @override
  Widget build(BuildContext context) => CrmShimmer(
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < count; i++)
          CrmSkeletonBlock(width: tileWidth, height: tileHeight, radius: 6),
      ],
    ),
  );
}

class CrmInlineShimmer extends StatelessWidget {
  const CrmInlineShimmer({
    super.key,
    this.width = 16,
    this.height = 16,
    this.radius = 8,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => CrmShimmer(
    child: CrmSkeletonBlock(width: width, height: height, radius: radius),
  );
}

class CrmPaginationBar extends StatelessWidget {
  const CrmPaginationBar({
    super.key,
    required this.page,
    required this.pages,
    required this.total,
    required this.pageSize,
    required this.onPageChanged,
    required this.onPageSizeChanged,
    this.loading = false,
    this.visibleCount,
  });

  final int page;
  final int pages;
  final int total;
  final int pageSize;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onPageSizeChanged;
  final bool loading;
  final int? visibleCount;

  @override
  Widget build(BuildContext context) {
    final safePages = pages <= 0 ? 1 : pages;
    final safePage = page.clamp(1, safePages);
    final shown = visibleCount ?? 0;
    final start = total == 0 ? 0 : ((safePage - 1) * pageSize) + 1;
    final end = total == 0
        ? 0
        : (shown > 0 ? (start + shown - 1) : (safePage * pageSize)).clamp(
            0,
            total,
          );
    final selectedSize = crmPageSizeOptions.contains(pageSize)
        ? pageSize
        : crmPageSizeOptions.first;

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Wrap(
        spacing: 16,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            total == 0
                ? 'Showing 0 records'
                : 'Showing $start–$end of $total records',
            style: const TextStyle(
              color: Color(0xFF475467),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Rows per page:',
                    style: TextStyle(
                      color: Color(0xFF475467),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFD0D5DD)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: selectedSize,
                        isDense: true,
                        style: const TextStyle(
                          color: Color(0xFF101828),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        items: crmPageSizeOptions
                            .map(
                              (size) => DropdownMenuItem<int>(
                                value: size,
                                child: Text('$size'),
                              ),
                            )
                            .toList(),
                        onChanged: loading
                            ? null
                            : (value) {
                                if (value != null && value != pageSize) {
                                  onPageSizeChanged(value);
                                }
                              },
                      ),
                    ),
                  ),
                ],
              ),
              IconButton.outlined(
                tooltip: 'Previous page',
                visualDensity: VisualDensity.compact,
                onPressed: loading || safePage <= 1
                    ? null
                    : () => onPageChanged(safePage - 1),
                icon: const Icon(Icons.chevron_left_rounded, size: 20),
              ),
              Text(
                'Page $safePage of $safePages',
                style: const TextStyle(
                  color: Color(0xFF1D2939),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton.outlined(
                tooltip: 'Next page',
                visualDensity: VisualDensity.compact,
                onPressed: loading || safePage >= safePages
                    ? null
                    : () => onPageChanged(safePage + 1),
                icon: const Icon(Icons.chevron_right_rounded, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
