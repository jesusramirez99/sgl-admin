import 'package:flutter/material.dart';

class PowerBiReportView extends StatelessWidget {
  const PowerBiReportView({
    super.key,
    required this.url,
    required this.title,
    this.interactive = true,
  });

  final String url;
  final String title;
  final bool interactive;

  @override
  Widget build(BuildContext context) => const Center(
    child: Text(
      'El reporte solo está disponible en la versión web.',
      textAlign: TextAlign.center,
    ),
  );
}
