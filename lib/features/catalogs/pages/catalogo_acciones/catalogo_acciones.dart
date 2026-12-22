import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';

import '../../../../core/services/session_storage.dart';
import '../../../../shared/widgets/navbar/navbar.dart';
import '../../../../shared/widgets/sidebar/sidebar.dart';
import '../../../login/models/auth_exception.dart';
import '../../models/acciones.dart';
import '../../services/acciones_service.dart';
import '../../services/catalogos_service.dart';
import '../../widgets/add_acciones.dart';
import '../../widgets/catalog_sort_label.dart';
import '../../widgets/edit_acciones.dart';

class CatalogoAccionesPage extends StatefulWidget {
  const CatalogoAccionesPage({
    super.key,
    required this.onLogout,
    required this.onNavigate,
    this.service,
    this.accionesService,
  });

  static const sidebarRoute = '/dashboard/dashboard/acciones';

  final VoidCallback onLogout;
  final ValueChanged<String> onNavigate;
  final CatalogosService? service;
  final AccionesService? accionesService;

  @override
  State<CatalogoAccionesPage> createState() => _CatalogoAccionesPageState();
}

class _CatalogoAccionesPageState extends State<CatalogoAccionesPage> {
  static const _pageSizes = [5, 10, 25, 100];

  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _filterController = TextEditingController();
  final _session = SessionStorage();
  late final _service = widget.service ?? CatalogosService(session: _session);
  late final AccionesService _accionesService;
  late Future<List<Acciones>> _items;
  String _filter = '';
  String? _sortColumn;
  bool _sortAscending = true;
  bool _saving = false;
  int _rowsPerPage = 5;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _accionesService =
        widget.accionesService ?? AccionesService(session: _session);
    _items = _loadData();
  }

  @override
  void dispose() {
    _filterController.dispose();
    if (widget.service == null) {
      _service.dispose();
    }
    if (widget.accionesService == null) {
      _accionesService.dispose();
    }
    super.dispose();
  }

  Future<List<Acciones>> _loadData() =>
      _service.getDataCatalogos<Acciones>('acciones');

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

  Future<void> _addAccion() async {
    final accion = await showAddAccionesDialog(context: context);
    if (accion == null || !mounted) return;
    await _save(
      () => _accionesService.createAccion(accion),
      'Acción agregada.',
    );
  }

  Future<void> _editAccion(Acciones accion) async {
    final result = await showEditAccionesDialog(
      context: context,
      accion: accion,
    );
    if (result == null || !mounted) return;
    await _save(() => _accionesService.updateAccion(result), 'Acción editada.');
  }

  Future<void> _changeStatus(Acciones accion, bool active) async {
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
            title: Text('¿Quieres ${operation.toLowerCase()} esta acción?'),
            content: Text(
              '${active ? 'Se deshabilitará' : 'Se habilitará'}: '
              '${accion.descAccion}',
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
      () => _accionesService.setAccionStatus(accion, active ? '0' : '1'),
      active ? 'Acción deshabilitada.' : 'Acción habilitada.',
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
      await _showOperationResult(successMessage);
    } on AuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _showOperationResult(String message) => showDialog<void>(
    context: context,
    builder:
        (context) => AlertDialog(
          icon: const Icon(
            Icons.check_circle_outline,
            color: Color(0xFF01A65B),
          ),
          title: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Aceptar'),
            ),
          ],
        ),
  );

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
        selectedRoute: CatalogoAccionesPage.sidebarRoute,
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
                    'CATALOGO DE ACCIONES',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: const Color(0xFF18212A),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (constraints.maxWidth < 700) ...[
                    _buildFilterField(),
                    const SizedBox(height: 12),
                    _buildAddButton(),
                  ] else
                    Row(
                      children: [
                        Expanded(flex: 3, child: _buildFilterField()),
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
                      child: FutureBuilder<List<Acciones>>(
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
      onPressed: _saving ? null : _addAccion,
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF47885B),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      child: const Text('Agregar', style: TextStyle(fontSize: 16)),
    ),
  );

  Widget _buildFilterField() => TextField(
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
    AsyncSnapshot<List<Acciones>> snapshot,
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
                  (accion) => [
                    accion.idAccion.toString(),
                    accion.descAccion,
                    accion.activo == '1' ? 'Activo' : 'Inactivo',
                    _formatDate(accion.fechaRegistro),
                    _formatDate(accion.fechaActualizacion),
                  ].any((value) => value.toLowerCase().contains(query)),
                )
                .toList();
    if (filtered.isEmpty) {
      return const Center(child: Text('No se encontraron resultados.'));
    }

    if (_sortColumn != null) {
      filtered.sort((first, second) {
        final comparison = switch (_sortColumn) {
          'descAccion' => first.descAccion.toLowerCase().compareTo(
            second.descAccion.toLowerCase(),
          ),
          'activo' => first.activo.compareTo(second.activo),
          'fechaRegistro' => first.fechaRegistro.compareTo(
            second.fechaRegistro,
          ),
          'fechaActualizacion' => first.fechaActualizacion.compareTo(
            second.fechaActualizacion,
          ),
          _ => first.idAccion.compareTo(second.idAccion),
        };
        return _sortAscending ? comparison : -comparison;
      });
    }

    final pageCount = (filtered.length + _rowsPerPage - 1) ~/ _rowsPerPage;
    final start = _page * _rowsPerPage;
    final end = (start + _rowsPerPage).clamp(0, filtered.length);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _buildTable(filtered.sublist(start, end))),
        _buildPagination(start + 1, end, filtered.length, pageCount),
      ],
    );
  }

  Widget _buildTable(List<Acciones> items) => DataTable2(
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
      _column('Descripción de Acciones', 'descAccion', size: ColumnSize.L),
      _column('Estatus', 'activo', size: ColumnSize.S),
      _column('Fecha de Registro', 'fechaRegistro'),
      _column('Fecha de Actualización', 'fechaActualizacion'),
    ],
    rows: items.map(_buildRow).toList(),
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

  DataRow _buildRow(Acciones accion) {
    final active = accion.activo == '1';
    final status = active ? 'Activo' : 'Inactivo';
    return DataRow(
      cells: [
        DataCell(_buildRowActions(accion, active)),
        DataCell(Text(accion.descAccion)),
        DataCell(
          Text(
            status,
            style: TextStyle(
              color: active ? const Color(0xFF188654) : const Color(0xFFB54735),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        DataCell(Text(_formatDate(accion.fechaRegistro))),
        DataCell(Text(_formatDate(accion.fechaActualizacion))),
      ],
    );
  }

  Widget _buildPagination(int first, int last, int total, int pageCount) =>
      SizedBox(
        height: 64,
        child: Align(
          alignment: Alignment.centerRight,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Acciones por página:'),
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
                  Text('$first - $last de $total'),
                  IconButton(
                    tooltip: 'Primera página',
                    onPressed:
                        _page > 0 ? () => setState(() => _page = 0) : null,
                    icon: const Icon(Icons.first_page),
                  ),
                  IconButton(
                    tooltip: 'Página anterior',
                    onPressed: _page > 0 ? () => setState(() => _page--) : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  IconButton(
                    tooltip: 'Página siguiente',
                    onPressed:
                        _page + 1 < pageCount
                            ? () => setState(() => _page++)
                            : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                  IconButton(
                    tooltip: 'Última página',
                    onPressed:
                        _page + 1 < pageCount
                            ? () => setState(() => _page = pageCount - 1)
                            : null,
                    icon: const Icon(Icons.last_page),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _buildRowActions(Acciones accion, bool active) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (active)
        IconButton(
          tooltip: 'Editar',
          color: const Color(0xFFF39C12),
          onPressed: _saving ? null : () => _editAccion(accion),
          icon: const Icon(Icons.edit_outlined),
        ),
      IconButton(
        tooltip: active ? 'Deshabilitar' : 'Habilitar',
        color: active ? const Color(0xFFDD4B39) : const Color(0xFF01A65B),
        onPressed: _saving ? null : () => _changeStatus(accion, active),
        icon: Icon(active ? Icons.block : Icons.check_box),
      ),
    ],
  );

  String _formatDate(DateTime date) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(date.day)}/${twoDigits(date.month)}/${date.year} '
        '${twoDigits(date.hour)}:${twoDigits(date.minute)}';
  }
}
