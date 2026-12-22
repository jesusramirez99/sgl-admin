import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

class PowerBiReportView extends StatefulWidget {
  const PowerBiReportView({
    super.key,
    required this.url,
    required this.title,
    this.interactive = true,
  });

  final String url;
  final String title;

  /// Cuando es `false` el iframe deja pasar los clics a los widgets de Flutter
  /// que se dibujan encima (por ejemplo, el Sidebar).
  final bool interactive;

  @override
  State<PowerBiReportView> createState() => _PowerBiReportViewState();
}

class _PowerBiReportViewState extends State<PowerBiReportView> {
  web.HTMLIFrameElement? _iframe;

  void _applyPointerEvents() {
    _iframe?.style.pointerEvents = widget.interactive ? 'auto' : 'none';
  }

  @override
  void didUpdateWidget(PowerBiReportView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.interactive != widget.interactive) _applyPointerEvents();
  }

  @override
  Widget build(BuildContext context) => HtmlElementView.fromTagName(
    key: ValueKey(widget.url),
    tagName: 'iframe',
    onElementCreated: (element) {
      final iframe = element as web.HTMLIFrameElement;
      iframe
        ..title = widget.title
        ..src = widget.url
        ..allowFullscreen = true
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.border = '0';
      _iframe = iframe;
      _applyPointerEvents();
    },
  );
}
