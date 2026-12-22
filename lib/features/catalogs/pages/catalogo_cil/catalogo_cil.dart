import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';

import '../../../../core/services/session_storage.dart';
import '../../../../shared/widgets/navbar/navbar.dart';
import '../../../../shared/widgets/sidebar/sidebar.dart';
import '../../../login/models/auth_exception.dart';
import '../../models/cil.dart';
import '../../services/catalogos_service.dart';
import '../../services/cil_services.dart';
import '../../widgets/add_cil.dart';
import '../../widgets/edit_cil.dart';

class CatalogoCilPage extends StatefulWidget {
  const CatalogoCilPage({
    super.key,
    required this.onLogout,
    this.session,
    this.service,
    this.cilservices,
    this.onNavigate,
    this.navbarLogo,
  });

  final VoidCallback onLogout;
  final SessionStorage? session;
  final CatalogosService? service;
  final ValueChanged<String>? onNavigate;
  final CilServices? cilservices;
  final Widget? navbarLogo;

  @override
  State<CatalogoCilPage> createState() => _CatalogoCilPageState();
}

class _CatalogoCilPageState extends State<CatalogoCilPage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _filterController = TextEditingController();
  late final _session = widget.session ?? SessionStorage();
  late final _service = widget.service ?? CatalogosService(session: _session);
  late final _cilservice = widget.cilservices ?? CilServices(session: _session);

  List<Cil> _items = [];
  bool _loading = true;
  String? _loadError;
  String _filter = '';
  String _sortColumn = 'idCil';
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
    if (widget.cilservices == null) {
      _cilservice.dispose();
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
      final items = await _service.getDataCatalogos<Cil>('cil');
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

  List<Cil> get _filteredItems {
    final query = _filter.trim().toLowerCase();
    final result =
        query.isEmpty
            ? List<Cil>.of(_items)
            : _items.where((cil) {
              return [
                cil.idCil,
                cil.descCil,
                cil.activo,
                cil.puestoTrabajo ?? '',
                _formatDate(cil.fechaRegistro),
                _formatDate(cil.fechaActualizacion),
              ].any((value) => value.toLowerCase().contains(query));
            }).toList();

    result.sort((first, second) {
      final comparison = switch (_sortColumn) {
        'descCil' => first.descCil.toLowerCase().compareTo(
          second.descCil.toLowerCase(),
        ),
        'activo' => first.activo.compareTo(second.activo),
        'fechaRegistro' => first.fechaRegistro.compareTo(second.fechaRegistro),
        'fechaActualizacion' => first.fechaActualizacion.compareTo(
          second.fechaActualizacion,
        ),
        'puestoTrabajo' => (first.puestoTrabajo ?? '').toLowerCase().compareTo(
          (second.puestoTrabajo ?? '').toLowerCase(),
        ),
        _ => first.idCil.toLowerCase().compareTo(second.idCil.toLowerCase()),
      };
      return _sortAscending ? comparison : -comparison;
    });
    return result;
  }

  List<Cil> get _pageItems {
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

  Future<void> _addCil() async {
    final result = await showAddCilDialog(context: context);
    if (result == null || !mounted) return;
    try {
      await _cilservice.createCil(result);
      await _loadData(showProgress: false);
      if (mounted) {
        await showDialog<void>(
          context: context,
          builder:
              (context) => AlertDialog(
                icon: const Icon(
                  Icons.check_circle_outline,
                  color: Color(0xFF01A65B),
                ),
                title: const Text('Registro guardado!'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Aceptar'),
                  ),
                ],
              ),
        );
      }
    } catch (error) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder:
            (context) => AlertDialog(
              icon: Icon(
                Icons.error_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: const Text('No se pudo guardar el CIL'),
              content: Text(_messageFor(error)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Aceptar'),
                ),
              ],
            ),
      );
    }
  }

  Future<void> _editCil(Cil cil) async {
    final result = await showEditCilDialog(context: context, cil: cil);
    if (result == null || !mounted) return;
    try {
      await _cilservice.updateCil(result);
      await _loadData(showProgress: false);
      if (mounted) {
        await showDialog<void>(
          context: context,
          builder:
              (context) => AlertDialog(
                icon: const Icon(
                  Icons.check_circle_outline,
                  color: Color(0xFF01A65B),
                ),
                title: const Text('Registro editado!'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Aceptar'),
                  ),
                ],
              ),
        );
      }
    } catch (error) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder:
            (context) => AlertDialog(
              icon: Icon(
                Icons.error_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: const Text('No se pudo editar el CIL'),
              content: Text(_messageFor(error)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Aceptar'),
                ),
              ],
            ),
      );
    }
  }

  Future<void> _changeStatus(Cil cil, String status) async {
    final enabling = cil.activo == '0';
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
                  ? '¿Quieres habilitar este CIL?'
                  : '¿Quieres deshabilitar este CIL?',
            ),
            content: Text(
              '${enabling ? 'Se habilitará' : 'Se deshabilitará'}: ${cil.idCil}',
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
    if (confirmed != true) return;

    try {
      await _cilservice.setCilStatus(cil, status);
      await _loadData(showProgress: false);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder:
            (context) => AlertDialog(
              icon: const Icon(
                Icons.check_circle_outline,
                color: Color(0xFF01A65B),
              ),
              title: Text(
                enabling
                    ? 'Tu CIL está habilitado'
                    : 'Tu CIL está deshabilitado',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Aceptar'),
                ),
              ],
            ),
      );
    } catch (error) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder:
            (context) => AlertDialog(
              icon: Icon(
                Icons.error_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: const Text('Oops...'),
              content: const Text('Hubo un error con tu servidor.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Aceptar'),
                ),
              ],
            ),
      );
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

  void _openSection(String route) {
    _scaffoldKey.currentState?.closeDrawer();
    if (route == '/dashboard/dashboard/cil') return;
    if (widget.onNavigate != null) {
      widget.onNavigate!(route);
    } else if (route == '/dashboard/dashboard/inspecciones') {
      Navigator.pushNamed(context, '/catalogo-inspecciones');
    } else {
      _showMessage('Esta seccion todavia no esta disponible.');
    }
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
          selectedRoute: '/dashboard/dashboard/cil',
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
                        'CATALOGO CIL',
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

  Widget _buildAddButton() => SizedBox(
    height: 55,
    child: FilledButton(
      onPressed: _loading ? null : _addCil,
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF47885B),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      child: const Text('Agregar', style: TextStyle(fontSize: 16)),
    ),
  );

  Widget _buildTable(List<Cil> pageItems) {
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
      minWidth: 1120,
      headingRowHeight: 56,
      dataRowHeight: 51,
      horizontalMargin: 16,
      columnSpacing: 42,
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
        _column('ID CIL', 'idCil'),
        _column('Descripción CIL', 'descCil'),
        _column('Estatus', 'activo'),
        _column('Fecha de Registro', 'fechaRegistro'),
        _column('Fecha de Actualización', 'fechaActualizacion'),
        _column('Puesto de Trabajo', 'puestoTrabajo'),
      ],
      rows: pageItems.map(_buildRow).toList(),
    );
  }

  DataRow _buildRow(Cil cil) => DataRow(
    cells: [
      DataCell(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (cil.activo == '1')
              IconButton(
                tooltip: 'Editar',
                color: const Color(0xFFF39C12),
                onPressed: () => _editCil(cil),
                icon: const Icon(Icons.edit_outlined),
              ),
            IconButton(
              tooltip: cil.activo == '1' ? 'Deshabilitar' : 'Habilitar',
              color:
                  cil.activo == '1'
                      ? const Color(0xFFDD4B39)
                      : const Color(0xFF01A65B),
              onPressed:
                  () => _changeStatus(cil, cil.activo == '1' ? '0' : '1'),
              icon: Icon(cil.activo == '1' ? Icons.block : Icons.check_box),
            ),
          ],
        ),
      ),
      DataCell(Text(cil.idCil)),
      DataCell(Text(cil.descCil)),
      DataCell(_statusLabel(cil.activo)),
      DataCell(Text(_formatDate(cil.fechaRegistro))),
      DataCell(Text(_formatDate(cil.fechaActualizacion))),
      DataCell(Text(cil.puestoTrabajo ?? '-')),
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
                  const Text('CIL por página:'),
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
}
