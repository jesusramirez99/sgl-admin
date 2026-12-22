import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';

import '../../../../core/services/session_storage.dart';
import '../../../../shared/widgets/navbar/navbar.dart';
import '../../../../shared/widgets/sidebar/sidebar.dart';
import '../../../login/models/auth_exception.dart';
import '../../models/iniciales_loco.dart';
import '../../services/catalogos_service.dart';
import '../../services/iniciales_loco_service.dart';
import '../../widgets/add_inicial_loco.dart';
import '../../widgets/catalog_sort_label.dart';
import '../../widgets/edit_iniciales_loco.dart';

class CatalogoInicialesLocosPage extends StatefulWidget {
  const CatalogoInicialesLocosPage({
    super.key,
    required this.onLogout,
    required this.onNavigate,
    this.service,
    this.inicialesLocoService,
  });

  static const sidebarRoute = '/dashboard/dashboard/iniciales-locos';

  final VoidCallback onLogout;
  final ValueChanged<String> onNavigate;
  final CatalogosService? service;
  final InicialesLocoService? inicialesLocoService;

  @override
  State<CatalogoInicialesLocosPage> createState() =>
      _CatalogoInicialesLocosPageState();
}

class _CatalogoInicialesLocosPageState
    extends State<CatalogoInicialesLocosPage> {
  static const _pageSizes = [5, 10, 25, 100];

  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _filterController = TextEditingController();
  final _session = SessionStorage();
  late final _service = widget.service ?? CatalogosService(session: _session);
  late Future<List<InicialesLoco>> _items;
  String _filter = '';
  String _sortColumn = 'id';
  bool _sortAscending = true;
  int _rowsPerPage = _pageSizes.first;
  int _page = 0;
  bool _changingStatus = false;

  @override
  void initState() {
    super.initState();
    _items = _loadData();
  }

  @override
  void dispose() {
    _filterController.dispose();
    if (widget.service == null) _service.dispose();
    super.dispose();
  }

  Future<List<InicialesLoco>> _loadData() =>
      _service.getDataCatalogos<InicialesLoco>('iniciales_locos');

  void _reloadData() {
    setState(() {
      _items = _loadData();
      _page = 0;
    });
  }

  Future<void> _addInicialLoco() async {
    final saved = await showAddInicialLocoDialog(
      context: context,
      service: widget.inicialesLocoService,
    );
    if (saved != true || !mounted) return;
    _reloadData();
    await _showSuccessDialog('Registro guardado!');
  }

  Future<void> _editInicialLoco(InicialesLoco inicial) async {
    final saved = await showEditInicialesLocoDialog(
      context: context,
      inicial: inicial,
      service: widget.inicialesLocoService,
    );
    if (saved != true || !mounted) return;
    _reloadData();
    await _showSuccessDialog('Registro editado!');
  }

  Future<void> _changeStatus(InicialesLoco inicial) async {
    final enabling = inicial.activo != '1';
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            icon: const Icon(
              Icons.warning_amber_rounded,
              color: Color(0xFFE6A23C),
            ),
            title: Text(
              enabling
                  ? '¿Quieres habilitar esta locomotora externa?'
                  : '¿Quieres deshabilitar esta locomotora externa?',
            ),
            content: Text(
              '${enabling ? 'Se habilitará' : 'Se deshabilitará'}: ${inicial.descInicialLoco}',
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
                child: Text(enabling ? 'Habilitar' : 'Deshabilitar'),
              ),
            ],
          ),
    );
    if (confirmed != true || !mounted || _changingStatus) return;

    setState(() => _changingStatus = true);
    final service =
        widget.inicialesLocoService ?? InicialesLocoService(session: _session);
    String? errorMessage;
    try {
      await service.setInicialLocoStatus(inicial, enabling ? '1' : '0');
    } on AuthException catch (error) {
      errorMessage = error.message;
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          context: ErrorDescription(
            'al cambiar el estatus de la locomotora externa',
          ),
        ),
      );
      errorMessage = 'Ocurrió un error al cambiar el estatus.';
    } finally {
      if (widget.inicialesLocoService == null) service.dispose();
    }

    if (!mounted) return;
    setState(() => _changingStatus = false);
    if (errorMessage != null) {
      await showDialog<void>(
        context: context,
        builder:
            (context) => AlertDialog(
              icon: Icon(
                Icons.error_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: const Text('No se pudo cambiar el estatus'),
              content: Text(errorMessage!),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Aceptar'),
                ),
              ],
            ),
      );
      return;
    }
    _reloadData();
    await _showSuccessDialog(
      enabling
          ? 'Locomotora externa habilitada'
          : 'Locomotora externa deshabilitada',
    );
  }

  Future<void> _showSuccessDialog(String title) => showDialog<void>(
    context: context,
    builder:
        (context) => AlertDialog(
          icon: const Icon(
            Icons.check_circle_outline,
            color: Color(0xFF01A65B),
          ),
          title: Text(title),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Aceptar'),
            ),
          ],
        ),
  );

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
      _page = 0;
    });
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
      onLogout: widget.onLogout,
    ),
    body: Scaffold(
      key: _scaffoldKey,
      drawer: Sidebar(
        session: _session,
        selectedRoute: CatalogoInicialesLocosPage.sidebarRoute,
        onNavigate: (route) {
          _scaffoldKey.currentState?.closeDrawer();
          widget.onNavigate(route);
        },
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 700;
          return ColoredBox(
            color: const Color(0xFFFAFAFA),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(compact ? 16 : 34),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'CATÁLOGO LOCOMOTORAS EXTERNAS',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(color: const Color(0xFF18212A)),
                    ),
                    const SizedBox(height: 18),
                    if (compact)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildFilter(),
                          const SizedBox(height: 12),
                          _buildAddButton(),
                        ],
                      )
                    else
                      Row(
                        children: [
                          Expanded(flex: 3, child: _buildFilter()),
                          SizedBox(width: constraints.maxWidth * 0.065),
                          Expanded(flex: 1, child: _buildAddButton()),
                        ],
                      ),
                    const SizedBox(height: 38),
                    Expanded(
                      child: Material(
                        color: Colors.white,
                        elevation: 7,
                        shadowColor: const Color(0x44000000),
                        child: FutureBuilder<List<InicialesLoco>>(
                          future: _items,
                          builder: _buildResults,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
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

  Widget _buildAddButton() => SizedBox(
    height: 55,
    child: FilledButton(
      onPressed: _changingStatus ? null : _addInicialLoco,
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF47885B),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      child: const Text('Agregar', style: TextStyle(fontSize: 16)),
    ),
  );

  Widget _buildResults(
    BuildContext context,
    AsyncSnapshot<List<InicialesLoco>> snapshot,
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
        items.where((item) {
          return [
            item.idInicialLoco.toString(),
            item.descInicialLoco,
            item.activo,
            _status(item),
            _formatDate(item.fechaRegistro),
            _formatDate(item.fechaActualizacion),
          ].any((value) => value.toLowerCase().contains(query));
        }).toList();
    if (filtered.isEmpty) {
      return const Center(child: Text('No se encontraron resultados.'));
    }
    filtered.sort((first, second) {
      final comparison = switch (_sortColumn) {
        'descripcion' => first.descInicialLoco.toLowerCase().compareTo(
          second.descInicialLoco.toLowerCase(),
        ),
        'activo' => first.activo.compareTo(second.activo),
        'registro' => first.fechaRegistro.compareTo(second.fechaRegistro),
        'actualizacion' => first.fechaActualizacion.compareTo(
          second.fechaActualizacion,
        ),
        _ => first.idInicialLoco.compareTo(second.idInicialLoco),
      };
      return _sortAscending ? comparison : -comparison;
    });

    final pageCount = (filtered.length + _rowsPerPage - 1) ~/ _rowsPerPage;
    final start = _page * _rowsPerPage;
    final end = (start + _rowsPerPage).clamp(0, filtered.length);
    return Column(
      children: [
        Expanded(child: _buildTable(filtered.sublist(start, end))),
        _buildPagination(start + 1, end, filtered.length, pageCount),
      ],
    );
  }

  Widget _buildTable(List<InicialesLoco> items) => DataTable2(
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
      _column('Descripción Inicial Locomotora', 'descripcion', size: ColumnSize.L),
      _column('Estatus', 'activo', size: ColumnSize.S),
      _column('Fecha de Registro', 'registro'),
      _column('Fecha de Actualización', 'actualizacion'),
    ],
    rows: [
      for (final item in items)
        DataRow(
          cells: [
            DataCell(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Editar',
                    color: const Color(0xFFF39C12),
                    onPressed:
                        _changingStatus ? null : () => _editInicialLoco(item),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    tooltip: item.activo == '1' ? 'Deshabilitar' : 'Habilitar',
                    color:
                        item.activo == '1'
                            ? const Color(0xFFDD4B39)
                            : const Color(0xFF01A65B),
                    onPressed:
                        _changingStatus ? null : () => _changeStatus(item),
                    icon: Icon(
                      item.activo == '1' ? Icons.block : Icons.check_box,
                    ),
                  ),
                ],
              ),
            ),
            DataCell(Text(item.descInicialLoco)),
            DataCell(
              Text(
                _status(item),
                style: TextStyle(
                  color:
                      item.activo == '1'
                          ? const Color(0xFF188654)
                          : const Color(0xFFB54735),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            DataCell(Text(_formatDate(item.fechaRegistro))),
            DataCell(Text(_formatDate(item.fechaActualizacion))),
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

  Widget _buildPagination(int first, int last, int total, int pageCount) =>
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
                const Text('Registros por página:'),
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
                  onPressed: _page > 0 ? () => setState(() => _page = 0) : null,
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
      );

  String _status(InicialesLoco item) =>
      item.activo == '1' ? 'Activo' : 'Inactivo';

  String _formatDate(DateTime date) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(date.day)}/${twoDigits(date.month)}/${date.year} '
        '${twoDigits(date.hour)}:${twoDigits(date.minute)}';
  }
}
