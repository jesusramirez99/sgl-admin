import 'package:flutter/material.dart';

import '../../../core/services/session_storage.dart';

class Sidebar extends StatefulWidget {
  const Sidebar({
    super.key,
    required this.onNavigate,
    this.session,
    this.selectedRoute,
  });

  final ValueChanged<String> onNavigate;
  final SessionStorage? session;
  final String? selectedRoute;

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  late Future<String?> _funcion;

  static const _entries = [
    (route: 'cil', label: 'CIL', icon: Icons.gite, restricted: true),
    (
      route: 'inspecciones',
      label: 'Inspecciones',
      icon: Icons.manage_search,
      restricted: true,
    ),
    (
      route: 'entregas',
      label: 'Entregas',
      icon: Icons.markunread_mailbox,
      restricted: true,
    ),
    (
      route: 'acciones',
      label: 'Acciones',
      icon: Icons.check_box,
      restricted: true,
    ),
    (route: 'banios', label: 'Ba\u00f1os', icon: Icons.wc, restricted: true),
    (
      route: 'empleados',
      label: 'Empleados',
      icon: Icons.badge,
      restricted: false,
    ),
    (
      route: 'locomotoras',
      label: 'Locomotoras GMXT',
      icon: Icons.directions_railway,
      restricted: false,
    ),
    (
      route: 'iniciales-locos',
      label: 'Locomotoras Externas',
      icon: Icons.train,
      restricted: true,
    ),
    (
      route: 'mantenedores',
      label: 'Mantenedores',
      icon: Icons.subway,
      restricted: true,
    ),
    (
      route: 'auditoria',
      label: 'Auditoria',
      icon: Icons.query_stats,
      restricted: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadFuncion();
  }

  @override
  void didUpdateWidget(covariant Sidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.session != oldWidget.session) {
      _loadFuncion();
    }
  }

  void _loadFuncion() {
    _funcion = (widget.session ?? SessionStorage()).readFuncion();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 270,
      backgroundColor: const Color(0xFF455560),
      surfaceTintColor: Colors.transparent,
      child: SafeArea(
        child: FutureBuilder<String?>(
          future: _funcion,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            }
            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'No se pudo cargar el menu.',
                      style: TextStyle(color: Colors.white),
                    ),
                    IconButton(
                      tooltip: 'Reintentar',
                      color: Colors.white,
                      onPressed: () => setState(_loadFuncion),
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
              );
            }
            final entries =
                _entries
                    .where((entry) => !entry.restricted || snapshot.data == '1')
                    .toList();
            return ListView.separated(
              padding: const EdgeInsets.all(10),
              itemCount: entries.length,
              separatorBuilder: (context, index) => const SizedBox(height: 5),
              itemBuilder: (context, index) {
                final entry = entries[index];
                final route = '/dashboard/dashboard/${entry.route}';
                return ListTile(
                  minTileHeight: 60,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                  horizontalTitleGap: 15,
                  minLeadingWidth: 25,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  iconColor: Colors.white,
                  textColor: Colors.white,
                  selectedColor: Colors.white,
                  selectedTileColor: const Color(0x33FFFFFF),
                  hoverColor: const Color(0x4DFFFFFF),
                  selected: widget.selectedRoute == route,
                  leading: Icon(entry.icon, size: 25),
                  title: Text(
                    entry.label,
                    style: const TextStyle(fontSize: 18),
                  ),
                  onTap: () => widget.onNavigate(route),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
