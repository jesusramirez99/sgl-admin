import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';

import '../../../../core/services/session_storage.dart';
import '../../../../shared/widgets/navbar/navbar.dart';
import '../../../../shared/widgets/sidebar/sidebar.dart';
import '../../../login/models/auth_exception.dart';
import '../../models/banios.dart';
import '../../services/banios_service.dart';
import '../../services/catalogos_service.dart';
import '../../widgets/add_banio.dart';
import '../../widgets/catalog_sort_label.dart';
import '../../widgets/edit_banio.dart';

class CatalogoBaniosPage extends StatefulWidget {
  const CatalogoBaniosPage({
    super.key,
    required this.onLogout,
    required this.onNavigate,
    this.service,
    this.baniosService,
  });

  static const sidebarRoute = '/dashboard/dashboard/banios';

  final VoidCallback onLogout;
  final ValueChanged<String> onNavigate;
  final CatalogosService? service;
  final BaniosService? baniosService;

  @override
  State<CatalogoBaniosPage> createState() => _CatalogoBaniosPageState();
}

class _CatalogoBaniosPageState extends State<CatalogoBaniosPage> {
  static const _pageSizes = [5, 10, 25, 100];

  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _filterController = TextEditingController();
  final _session = SessionStorage();
  late final _service = widget.service ?? CatalogosService(session: _session);
  late final BaniosService _baniosService;
  late Future<List<Banio>> _items;
  String _filter = '';
  String? _sortColumn;
  bool _sortAscending = true;
  bool _saving = false;
  int _rowsPerPage = _pageSizes.first;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _baniosService = widget.baniosService ?? BaniosService(session: _session);
    _items = _loadData();
  }

  @override
  void dispose() {
    _filterController.dispose();
    if (widget.service == null) _service.dispose();
    if (widget.baniosService == null) _baniosService.dispose();
    super.dispose();
  }

  Future<List<Banio>> _loadData() => _service.getDataCatalogos<Banio>('banios');

  void _reloadData() {
    final items = _loadData();
    setState(() {
      _items = items;
      _page = 0;
    });
  }

  void _setFilter(String value) {
    setState(() {
      _filter = value;
      _page = 0;
    });
  }

  void _sortBy(String column) {
    setState(() {
      _sortAscending = _sortColumn == column ? !_sortAscending : true;
      _sortColumn = column;
    });
  }

  Future<void> _addBanio() async {
    final banio = await showAddBanioDialog(context: context);
    if (banio == null || !mounted) return;
    await _save(() => _baniosService.createBanio(banio), 'Baño agregado.');
  }

  Future<void> _editBanio(Banio banio) async {
    final edited = await showEditBanioDialog(context: context, banio: banio);
    if (edited == null || !mounted) return;
    await _save(() => _baniosService.updateBanio(edited), 'Baño editado.');
  }

  Future<void> _changeStatus(Banio banio) async {
    final active = banio.activo == '1';
    final operation = active ? 'Deshabilitar' : 'Habilitar';
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            icon: const Icon(
              Icons.warning_amber_rounded,
              color: Color(0xFFE6A23C),
            ),
            title: Text('¿Quieres ${operation.toLowerCase()} este baño?'),
            content: Text(
              '${active ? 'Se deshabilitará' : 'Se habilitará'}: ${banio.descBanio}',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF3085D6),
                ),
                child: Text(operation),
              ),
            ],
          ),
    );
    if (confirmed != true || !mounted) return;
    await _save(
      () => _baniosService.setBanioStatus(banio, active ? '0' : '1'),
      active ? 'Baño deshabilitado.' : 'Baño habilitado.',
    );
  }

  Future<void> _save(
    Future<String> Function() operation,
    String successMessage,
  ) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await operation();
      if (!mounted) return;
      _reloadData();
      await showDialog<void>(
        context: context,
        builder:
            (context) => AlertDialog(
              icon: const Icon(
                Icons.check_circle_outline,
                color: Color(0xFF01A65B),
              ),
              title: Text(successMessage),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Aceptar'),
                ),
              ],
            ),
      );
    } on AuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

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
      //onSelectCil: null,
      onLogout: widget.onLogout,
    ),
    body: Scaffold(
      key: _scaffoldKey,
      drawer: Sidebar(
        session: _session,
        selectedRoute: CatalogoBaniosPage.sidebarRoute,
        onNavigate: (route) {
          _scaffoldKey.currentState?.closeDrawer();
          widget.onNavigate(route);
        },
      ),
      body: _buildCatalog(),
    ),
  );

  Widget _buildCatalog() => LayoutBuilder(
    builder:
        (context, constraints) => ColoredBox(
          color: const Color(0xFFFAFAFA),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(constraints.maxWidth < 700 ? 16 : 34),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'CATÁLOGO DE BAÑOS',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: const Color(0xFF18212A),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (constraints.maxWidth < 700) ...[
                    _buildFilter(),
                    const SizedBox(height: 12),
                    _buildAddButton(),
                  ] else
                    Row(
                      children: [
                        Expanded(flex: 3, child: _buildFilter()),
                        SizedBox(width: constraints.maxWidth * 0.065),
                        Expanded(child: _buildAddButton()),
                      ],
                    ),
                  const SizedBox(height: 38),
                  Expanded(
                    child: Material(
                      color: Colors.white,
                      elevation: 7,
                      shadowColor: const Color(0x44000000),
                      child: FutureBuilder<List<Banio>>(
                        future: _items,
                        builder: _buildResults,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
  );

  Widget _buildAddButton() => SizedBox(
    height: 55,
    child: FilledButton(
      onPressed: _saving ? null : _addBanio,
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF47885B),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      child: const Text('Agregar', style: TextStyle(fontSize: 16)),
    ),
  );

  Widget _buildFilter() => TextField(
    controller: _filterController,
    onChanged: _setFilter,
    decoration: InputDecoration(
      prefixIcon: const Icon(Icons.search),
      labelText: 'Buscar',
      filled: true,
      fillColor: const Color(0xFFF3F3F3),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      suffixIcon:
          _filter.isEmpty
              ? null
              : IconButton(
                tooltip: 'Limpiar filtro',
                onPressed: () {
                  _filterController.clear();
                  _setFilter('');
                },
                icon: const Icon(Icons.close),
              ),
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Color(0xFF777777)),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Color(0xFF455560), width: 2),
      ),
    ),
  );

  Widget _buildResults(
    BuildContext context,
    AsyncSnapshot<List<Banio>> snapshot,
  ) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const Center(child: CircularProgressIndicator());
    }
    if (snapshot.hasError) {
      final error = snapshot.error;
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              error is AuthException
                  ? error.message
                  : 'Ocurrió un error. Intenta de nuevo.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _reloadData,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    final items = snapshot.requireData;
    if (items.isEmpty) {
      return const Center(child: Text('No hay información disponible.'));
    }

    final query = _filter.trim().toLowerCase();
    final filtered =
        query.isEmpty
            ? items.toList()
            : items
                .where(
                  (banio) => [
                    banio.idBanio.toString(),
                    ..._cellValues(banio),
                  ].any((value) => value.toLowerCase().contains(query)),
                )
                .toList();
    if (filtered.isEmpty) {
      return const Center(child: Text('No se encontraron resultados.'));
    }

    if (_sortColumn != null) {
      filtered.sort((first, second) {
        final comparison = switch (_sortColumn) {
          'descBanio' => first.descBanio.toLowerCase().compareTo(
            second.descBanio.toLowerCase(),
          ),
          'activo' => first.activo.compareTo(second.activo),
          'fechaRegistro' => first.fechaRegistro.compareTo(
            second.fechaRegistro,
          ),
          'fechaActualizacion' => first.fechaActualizacion.compareTo(
            second.fechaActualizacion,
          ),
          _ => first.idBanio.compareTo(second.idBanio),
        };
        return _sortAscending ? comparison : -comparison;
      });
    }

    final start = _page * _rowsPerPage;
    final end = (start + _rowsPerPage).clamp(0, filtered.length);
    final lastPage = (filtered.length - 1) ~/ _rowsPerPage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _buildTable(filtered.sublist(start, end))),
        _buildPagination(start + 1, end, filtered.length, lastPage),
      ],
    );
  }

  Widget _buildTable(List<Banio> items) => DataTable2(
    fixedTopRows: 1,
    headingRowColor: WidgetStateProperty.resolveWith<Color?>(
      (states) =>
          states.contains(WidgetState.hovered) ? Colors.transparent : null,
    ),
    minWidth: 850,
    headingRowHeight: 56,
    dataRowHeight: 51,
    horizontalMargin: 16,
    columnSpacing: 24,
    headingTextStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: const Color(0xFF20252B),
        fontWeight: FontWeight.w600,
    ),
    dataTextStyle: Theme.of(
        context,
    ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF17212B)),
    columns: [
      const DataColumn2(label: Text('Acciones'), fixedWidth: 112),
      _column('Descripción del baño', 'descBanio', size: ColumnSize.L),
      _column('Estatus', 'activo', size: ColumnSize.S),
      _column('Fecha de Registro', 'fechaRegistro'),
      _column('Fecha de Actualización', 'fechaActualizacion'),
    ],
    rows: [
      for (final banio in items)
        DataRow(
          cells: [
            DataCell(_buildRowActions(banio)),
            for (final value in _cellValues(banio)) DataCell(Text(value)),
          ],
        ),
    ],
  );

  DataColumn2 _column(
    String label,
    String key, {
    ColumnSize size = ColumnSize.M,
  }) => DataColumn2(
    label: CatalogSortLabel(label: label, ascending: _sortAscending),
    size: size,
    onSort: (_, __) => _sortBy(key),
    tooltip: 'Ordenar por $label',
  );

  Widget _buildRowActions(Banio banio) {
    final active = banio.activo == '1';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (active)
          IconButton(
            tooltip: 'Editar',
            color: const Color(0xFFF39C12),
            onPressed: _saving ? null : () => _editBanio(banio),
            icon: const Icon(Icons.edit_outlined),
          ),
        IconButton(
          tooltip: active ? 'Deshabilitar' : 'Habilitar',
          color: active ? const Color(0xFFDD4B39) : const Color(0xFF01A65B),
          onPressed: _saving ? null : () => _changeStatus(banio),
          icon: Icon(active ? Icons.block : Icons.check_box),
        ),
      ],
    );
  }

  Widget _buildPagination(int first, int end, int total, int lastPage) =>
      SizedBox(
        height: 64,
        child: Align(
          alignment: Alignment.centerRight,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Baños por página:'),
                const SizedBox(width: 10),
                DropdownButton<int>(
                  value: _rowsPerPage,
                  items: [
                    for (final size in _pageSizes)
                      DropdownMenuItem(value: size, child: Text('$size')),
                  ],
                  onChanged: (size) {
                    if (size == null) return;
                    setState(() {
                      _rowsPerPage = size;
                      _page = 0;
                    });
                  },
                ),
                const SizedBox(width: 28),
                Text('$first - $end de $total'),
                _pageButton(
                  Icons.first_page,
                  'Primera página',
                  _page > 0 ? 0 : null,
                ),
                _pageButton(
                  Icons.chevron_left,
                  'Página anterior',
                  _page > 0 ? _page - 1 : null,
                ),
                _pageButton(
                  Icons.chevron_right,
                  'Página siguiente',
                  _page < lastPage ? _page + 1 : null,
                ),
                _pageButton(
                  Icons.last_page,
                  'Última página',
                  _page < lastPage ? lastPage : null,
                ),
              ],
            ),
          ),
        ),
      );

  Widget _pageButton(IconData icon, String tooltip, int? page) => IconButton(
    icon: Icon(icon),
    tooltip: tooltip,
    onPressed: page == null ? null : () => setState(() => _page = page),
  );

  List<String> _cellValues(Banio banio) => [
    banio.descBanio,
    banio.activo == '1' ? 'Activo' : 'Inactivo',
    _formatDate(banio.fechaRegistro),
    _formatDate(banio.fechaActualizacion),
  ];

  String _formatDate(DateTime date) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(date.day)}/${twoDigits(date.month)}/${date.year} '
        '${twoDigits(date.hour)}:${twoDigits(date.minute)}';
  }
}
