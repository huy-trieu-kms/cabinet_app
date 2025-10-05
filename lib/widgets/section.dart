import 'package:flutter/material.dart';

class Section extends StatefulWidget {
  final String title;
  final Widget child;

  /// Optional widget shown on the right side of the header row
  final Widget? trailing;

  /// If true, the section can be expanded/collapsed.
  final bool collapsible;

  /// Initial collapsed state when [collapsible] = true.
  final bool initiallyCollapsed;

  /// Visual tweaks
  final EdgeInsetsGeometry padding;
  final double elevation;
  final BorderRadiusGeometry borderRadius;

  const Section({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.collapsible = false,
    this.initiallyCollapsed = false,
    this.padding = const EdgeInsets.fromLTRB(14, 12, 14, 14),
    this.elevation = 1,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
  });

  @override
  State<Section> createState() => _SectionState();
}

class _SectionState extends State<Section> {
  late bool _collapsed = widget.initiallyCollapsed;

  @override
  Widget build(BuildContext context) {
    final content = Card(
      elevation: widget.elevation,
      shape: RoundedRectangleBorder(borderRadius: widget.borderRadius),
      child: Padding(
        padding: widget.padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // header
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (widget.trailing != null && !_collapsed) widget.trailing!,
                if (widget.collapsible)
                  IconButton(
                    icon: Icon(
                      _collapsed ? Icons.expand_more : Icons.expand_less,
                    ),
                    onPressed: () => setState(() => _collapsed = !_collapsed),
                    tooltip: _collapsed ? 'Expand' : 'Collapse',
                  ),
              ],
            ),
            if (!_collapsed) ...[const SizedBox(height: 8), widget.child],
          ],
        ),
      ),
    );

    return content;
  }
}
