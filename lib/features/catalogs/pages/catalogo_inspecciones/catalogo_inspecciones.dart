import 'package:flutter/material.dart';
import 'package:data_table_2/data_table_2.dart';
import '../../../../core/services/session_storage.dart';
import '../../../../shared/widgets/navbar/navbar.dart';
import '../../../../shared/widgets/sidebar/sidebar.dart';
import '../../../login/models/auth_exception.dart';
import '../../services/catalogos_service.dart';
import '../../services/inspecciones_service.dart';
import '../../models/inspecciones.dart';
import '../../widgets/add_inspecciones.dart';
import '../../widgets/edit_inspecciones.dart';

class CatalogoInspeccionesPage extends StatefulWidget {
  const CatalogoInspeccionesPage({
    super.key,
    required this.onLogout,
    this.session,
    this.service,
    this.inspeccionesService,
    this.onNavigate,
    this.navbarLogo,
  });

  final VoidCallback onLogout;
  final SessionStorage? session;
  final CatalogosService? service;
  final InspeccionesServices? inspeccionesService;
  final ValueChanged<String>? onNavigate;
  final Widget? navbarLogo;

  @override
  State<CatalogoInspeccionesPage> createState() =>
      _CatalogoInspeccionesPageState();
}

class _CatalogoInspeccionesPageState extends State<CatalogoInspeccionesPage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _filterController = TextEditingController();
  late final _session = widget.session ?? SessionStorage();
  late final _service = widget.service ?? CatalogosService(session: _session);
  late final _inspeccionesService =
      widget.inspeccionesService ?? InspeccionesServices(session: _session);

  List<Inspecciones> _items = [];
  bool _loading = true;
  String? _loadError;
  String _filter = '';
  String _sortColumn = 'tipoInspeccion';
  bool _sortAscending = true;
  String? _hoveredSortColumn;
  int _rowsPerPage = 5;
  int _page = 0;

  static const _pageSizes = [5, 10, 25, 100];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _filterController.dispose();
    if (widget.service == null) {
      _service.dispose();
    }
    if (widget.inspeccionesService == null) {
      _inspeccionesService.dispose();
    }
    super.dispose();
  }

  Future<void> _loadData({bool showProgress = true}) async {
    if (showProgress && mounted) {
      setState(() {
        _loading = true;
        _loadError = null;
      });
    }
    try {
      final items = await _service.getDataCatalogos<Inspecciones>(
        'inspecciones',
      );
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
        _loadError = null;
        _page = 0;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = _messageFor(error);
      });
    }
  }

  String _messageFor(Object error) =>
      error is AuthException
          ? error.message
          : 'Ocurrio un error. Intenta de nuevo.';

  List<Inspecciones> get _filteredItems {
    final query = _filter.trim().toLowerCase();
    final result =
        query.isEmpty
            ? List<Inspecciones>.of(_items)
            : _items.where((inspeccion) {
              return [
                inspeccion.tipoInspeccion,
                inspeccion.activo,
                inspeccion.descTipoInspeccion,
                inspeccion.tiempoMeta.toString(),
                _formatDate(inspeccion.fechaRegistro),
                _formatDate(inspeccion.fechaActualizacion),
              ].any((value) => value.toLowerCase().contains(query));
            }).toList();

    result.sort((first, second) {
      final comparison = switch (_sortColumn) {
        'tipoInspeccion' => first.tipoInspeccion.toLowerCase().compareTo(
          second.tipoInspeccion.toLowerCase(),
        ),
        'activo' => first.activo.compareTo(second.activo),
        'fechaRegistro' => first.fechaRegistro.compareTo(second.fechaRegistro),
        'fechaActualizacion' => first.fechaActualizacion.compareTo(
          second.fechaActualizacion,
        ),
        'descTipoInspeccion' => first.descTipoInspeccion
            .toLowerCase()
            .compareTo(second.descTipoInspeccion.toLowerCase()),
        'tiempoMeta' => first.tiempoMeta.compareTo(second.tiempoMeta),
        _ => first.tipoInspeccion.toLowerCase().compareTo(
          second.tipoInspeccion.toLowerCase(),
        ),
      };
      return _sortAscending ? comparison : -comparison;
    });
    return result;
  }

  List<Inspecciones> get _pageItems {
    final items = _filteredItems;
    final start = _page * _rowsPerPage;
    if (start >= items.length) return const [];
    final end = (start + _rowsPerPage).clamp(0, items.length);
    return items.sublist(start, end);
  }

  int get _pageCount =>
      (_filteredItems.length / _rowsPerPage).ceil().clamp(1, 1 << 30);

  void _sortBy(String column) {
    setState(() {
      if (_sortColumn == column) {
        _sortAscending = !_sortAscending;
      } else {
        _sortColumn = column;
        _sortAscending = true;
      }
    });
  }

  Future<void> _addInspeccion() async {
    final result = await showAddInspeccionesDialog(context: context);
    if (result == null || !mounted) return;
    try {
      await _inspeccionesService.createInspeccion(result);
      await _loadData(showProgress: false);
      await _showOperationResult(title: 'Registro guardado!');
    } catch (error) {
      await _showOperationResult(
        title: 'No se pudo guardar la inspección',
        error: error,
      );
    }
  }

  Future<void> _editInspeccion(Inspecciones inspeccion) async {
    final result = await showEditInspeccionesDialog(
      context: context,
      inspeccion: inspeccion,
    );
    if (result == null || !mounted) return;
    try {
      await _inspeccionesService.updateInspeccion(result);
      await _loadData(showProgress: false);
      await _showOperationResult(title: 'Registro editado!');
    } catch (error) {
      await _showOperationResult(
        title: 'No se pudo editar la inspección',
        error: error,
      );
    }
  }

  Future<void> _changeStatus(Inspecciones inspeccion, String status) async {
    final enabling = inspeccion.activo == '0';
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
                  ? '¿Quieres habilitar esta inspección?'
                  : '¿Quieres deshabilitar esta inspección?',
            ),
            content: Text(
              '${enabling ? 'Se habilitará' : 'Se deshabilitará'}: '
              '${inspeccion.tipoInspeccion}',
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
    if (confirmed != true || !mounted) return;

    try {
      await _inspeccionesService.setInspeccionStatus(inspeccion, status);
      await _loadData(showProgress: false);
      await _showOperationResult(
        title:
            enabling
                ? 'La inspección está habilitada'
                : 'La inspección está deshabilitada',
      );
    } catch (error) {
      await _showOperationResult(
        title: 'No se pudo cambiar el estatus de la inspección',
        error: error,
      );
    }
  }

  Future<void> _showOperationResult({
    required String title,
    Object? error,
  }) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder:
          (context) => AlertDialog(
            icon: Icon(
              error == null ? Icons.check_circle_outline : Icons.error_outline,
              color:
                  error == null
                      ? const Color(0xFF01A65B)
                      : Theme.of(context).colorScheme.error,
            ),
            title: Text(title),
            content: error == null ? null : Text(_messageFor(error)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Aceptar'),
              ),
            ],
          ),
    );
  }

  String _formatDate(DateTime date) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(date.day)}/${twoDigits(date.month)}/${date.year} '
        '${twoDigits(date.hour)}:${twoDigits(date.minute)}';
  }

  DataColumn _column(String label, String key) => DataColumn(
    label: MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hoveredSortColumn = key),
      onExit: (_) {
        if (_hoveredSortColumn == key) {
          setState(() => _hoveredSortColumn = null);
        }
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          const SizedBox(width: 4),
          AnimatedOpacity(
            opacity: _hoveredSortColumn == key ? 1 : 0,
            duration: const Duration(milliseconds: 150),
            child: Icon(
              _sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
              size: 16,
            ),
          ),
        ],
      ),
    ),
    onSort: (_, __) => _sortBy(key),
    tooltip: 'Ordenar por $label',
  );

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems;
    final pageItems = _pageItems;
    final firstItem = items.isEmpty ? 0 : _page * _rowsPerPage + 1;
    final lastItem =
        (_page + 1) * _rowsPerPage < items.length
            ? (_page + 1) * _rowsPerPage
            : items.length;

    return Scaffold(
      appBar: Navbar(
        logo: widget.navbarLogo,
        onSideNavToggled: (_) {
          final drawer = _scaffoldKey.currentState;
          if (drawer?.isDrawerOpen ?? false) {
            drawer?.closeDrawer();
          } else {
            drawer?.openDrawer();
          }
        },
        //onSelectCil: null,
        onLogout: widget.onLogout,
      ),
      body: Scaffold(
        key: _scaffoldKey,
        drawer: Sidebar(
          session: _session,
          selectedRoute: '/dashboard/dashboard/inspecciones',
          onNavigate: _openSection,
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 700;
            final pagePadding = compact ? 16.0 : 34.0;

            return ColoredBox(
              color: const Color(0xFFFAFAFA),
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(pagePadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'CATALOGO INSPECCIONES',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(color: const Color(0xFF18212A)),
                      ),
                      const SizedBox(height: 18),
                      if (compact)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildFilterField(),
                            const SizedBox(height: 12),
                            _buildAddButton(),
                          ],
                        )
                      else
                        Row(
                          children: [
                            Expanded(flex: 3, child: _buildFilterField()),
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
                          child: Column(
                            children: [
                              Expanded(child: _buildTable(pageItems)),
                              _buildPagination(
                                firstItem,
                                lastItem,
                                items.length,
                              ),
                            ],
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
  }

  Widget _buildAddButton() => SizedBox(
    height: 55,
    child: FilledButton(
      onPressed: _loading ? null : _addInspeccion,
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
    onChanged:
        (value) => setState(() {
          _filter = value;
          _page = 0;
        }),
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
                  setState(() {
                    _filter = '';
                    _page = 0;
                  });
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

  Widget _buildTable(List<Inspecciones> pageItems) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_loadError!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }
    if (_filteredItems.isEmpty) {
      return Center(
        child: Text(
          _items.isEmpty
              ? 'No hay información disponible.'
              : 'No se encontraron resultados.',
        ),
      );
    }

    return DataTable2(
      fixedTopRows: 1,
      minWidth: 1400,
      headingRowHeight: 56,
      dataRowHeight: 51,
      horizontalMargin: 16,
      columnSpacing: 32,
      dividerThickness: 1,
      headingRowColor: const WidgetStatePropertyAll(Colors.white),
      dataRowColor: const WidgetStatePropertyAll(Colors.white),
      headingTextStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: const Color(0xFF20252B),
        fontWeight: FontWeight.w600,
      ),
      dataTextStyle: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF17212B)),
      columns: [
        const DataColumn2(label: Text('Acciones'), fixedWidth: 112),
        _column('Tipo de Inspección', 'tipoInspeccion'),
        _column('Descripción Tipo de Inspección', 'descTipoInspeccion'),
        _column('Tiempo Meta', 'tiempoMeta'),
        _column('Estatus', 'activo'),
        _column('Fecha de Registro', 'fechaRegistro'),
        _column('Fecha de Actualización', 'fechaActualizacion'),
      ],
      rows: pageItems.map(_buildRow).toList(),
    );
  }

  DataRow _buildRow(Inspecciones inspeccion) => DataRow(
    cells: [
      DataCell(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (inspeccion.activo == '1')
              IconButton(
                tooltip: 'Editar',
                color: const Color(0xFFF39C12),
                onPressed: () => _editInspeccion(inspeccion),
                icon: const Icon(Icons.edit_outlined),
              ),
            IconButton(
              tooltip: inspeccion.activo == '1' ? 'Deshabilitar' : 'Habilitar',
              color:
                  inspeccion.activo == '1'
                      ? const Color(0xFFDD4B39)
                      : const Color(0xFF01A65B),
              onPressed:
                  () => _changeStatus(
                    inspeccion,
                    inspeccion.activo == '1' ? '0' : '1',
                  ),
              icon: Icon(
                inspeccion.activo == '1' ? Icons.block : Icons.check_box,
              ),
            ),
          ],
        ),
      ),
      DataCell(Text(inspeccion.tipoInspeccion)),
      DataCell(Text(inspeccion.descTipoInspeccion)),
      DataCell(Text(inspeccion.tiempoMeta.toString())),
      DataCell(_statusLabel(inspeccion.activo)),
      DataCell(Text(_formatDate(inspeccion.fechaRegistro))),
      DataCell(Text(_formatDate(inspeccion.fechaActualizacion))),
    ],
  );

  Widget _statusLabel(String status) {
    final active = status == '1';
    final color = active ? const Color(0xFF188654) : const Color(0xFFB54735);
    return Text(
      active ? 'Activo' : 'Inactivo',
      style: TextStyle(color: color, fontWeight: FontWeight.w600),
    );
  }

  Widget _buildPagination(int first, int last, int total) => Container(
    height: 64,
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: LayoutBuilder(
      builder:
          (context, constraints) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text('Inspecciones por página:'),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF9E9E9E)),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: _rowsPerPage,
                        items:
                            _pageSizes
                                .map(
                                  (size) => DropdownMenuItem(
                                    value: size,
                                    child: Text('$size'),
                                  ),
                                )
                                .toList(),
                        onChanged: (size) {
                          if (size != null) {
                            setState(() {
                              _rowsPerPage = size;
                              _page = 0;
                            });
                          }
                        },
                      ),
                    ),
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
                        _page + 1 < _pageCount
                            ? () => setState(() => _page++)
                            : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                  IconButton(
                    tooltip: 'Última página',
                    onPressed:
                        _page + 1 < _pageCount
                            ? () => setState(() => _page = _pageCount - 1)
                            : null,
                    icon: const Icon(Icons.last_page),
                  ),
                ],
              ),
            ),
          ),
    ),
  );

  void _openSection(String route) {
    _scaffoldKey.currentState?.closeDrawer();
    if (route == '/dashboard/dashboard/inspecciones') return;
    if (widget.onNavigate != null) {
      widget.onNavigate!(route);
      return;
    }

    switch (route) {
      case '/dashboard/dashboard/cil':
        Navigator.pushNamed(context, '/catalogo-cil');
        return;
      default:
        _showMessage('Esta sección todavía no está disponible.');
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
        ),
      );
  }
}
