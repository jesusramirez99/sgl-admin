import 'package:flutter/material.dart';

class CatalogSortLabel extends StatefulWidget {
  const CatalogSortLabel({
    super.key,
    required this.label,
    required this.ascending,
  });

  final String label;
  final bool ascending;

  @override
  State<CatalogSortLabel> createState() => _CatalogSortLabelState();
}

class _CatalogSortLabelState extends State<CatalogSortLabel> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    onEnter: (_) => setState(() => _hovered = true),
    onExit: (_) => setState(() => _hovered = false),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: Text(widget.label)),
        const SizedBox(width: 4),
        AnimatedOpacity(
          opacity: _hovered ? 1 : 0,
          duration: const Duration(milliseconds: 150),
          child: Icon(
            widget.ascending ? Icons.arrow_upward : Icons.arrow_downward,
            size: 16,
          ),
        ),
      ],
    ),
  );
}
