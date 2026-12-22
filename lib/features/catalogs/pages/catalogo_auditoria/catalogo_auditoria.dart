import 'package:flutter/material.dart';

import '../../../../core/services/session_storage.dart';
import '../../../../shared/widgets/navbar/navbar.dart';
import '../../../../shared/widgets/sidebar/sidebar.dart';
import '../../widgets/power_bi_report/power_bi_report_view.dart';

class CatalogoAuditoriaPage extends StatefulWidget {
  const CatalogoAuditoriaPage({
    super.key,
    required this.onLogout,
    required this.onNavigate,
  });

  static const sidebarRoute = '/dashboard/dashboard/auditoria';
  static const reportTitle = 'Desempeno diario';
  static const reportUrl =
      'https://app.powerbi.com/reportEmbed'
      '?reportId=9e88dcf6-a7d3-42b8-ab6b-cd3616065254'
      '&autoAuth=true'
      '&ctid=e877d174-099c-4491-97d8-d655a7c6b3d4';

  final VoidCallback onLogout;
  final ValueChanged<String> onNavigate;

  @override
  State<CatalogoAuditoriaPage> createState() => _CatalogoAuditoriaPageState();
}

class _CatalogoAuditoriaPageState extends State<CatalogoAuditoriaPage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _session = SessionStorage();
  bool _drawerOpen = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: Navbar(
      onSideNavToggled: (_) {
        final scaffold = _scaffoldKey.currentState;
        if (scaffold == null) return;
        if (scaffold.isDrawerOpen) {
          scaffold.closeDrawer();
        } else {
          scaffold.openDrawer();
        }
      },
      onLogout: widget.onLogout,
    ),
    body: Scaffold(
      key: _scaffoldKey,
      onDrawerChanged: (isOpen) => setState(() => _drawerOpen = isOpen),
      drawer: Sidebar(
        session: _session,
        selectedRoute: CatalogoAuditoriaPage.sidebarRoute,
        onNavigate: (route) {
          _scaffoldKey.currentState?.closeDrawer();
          widget.onNavigate(route);
        },
      ),
      body: LayoutBuilder(
        // Equivalente a `.container { padding-top: 2% }` e
        // `iframe { width: 100%; height: 85vh; border: 0 }`.
        builder:
            (context, constraints) => SingleChildScrollView(
              padding: EdgeInsets.only(top: constraints.maxWidth * 0.02),
              child: SizedBox(
                width: double.infinity,
                height: MediaQuery.sizeOf(context).height * 0.85,
                // El iframe captura los clics aunque el Sidebar esté encima.
                child: PowerBiReportView(
                  title: CatalogoAuditoriaPage.reportTitle,
                  url: CatalogoAuditoriaPage.reportUrl,
                  interactive: !_drawerOpen,
                ),
              ),
            ),
      ),
    ),
  );
}
