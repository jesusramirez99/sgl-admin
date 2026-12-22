import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../../core/services/session_storage.dart';
import '../../../../shared/widgets/navbar/navbar.dart';
import '../../../../shared/widgets/sidebar/sidebar.dart';
import '../../../login/models/auth_exception.dart';
import '../../../login/services/Users_service.dart';
import '../../models/cil.dart';
import '../../models/empleados.dart';
import '../../models/funcione.dart';
import '../../services/catalogos_service.dart';
import '../../services/empleados_service.dart';

import '../../widgets/add_empleado.dart';
import '../../widgets/edit_empleado.dart';
import '../../widgets/password_empleados.dart';
import '../../widgets/select_cil.dart';

typedef _CatalogoEmpleadosData =
    ({List<Empleado> empleados, Map<int, String> funciones});

class CatalogoEmpleadosPage extends StatefulWidget {
  const CatalogoEmpleadosPage({
    super.key,
    required this.onLogout,
    required this.onNavigate,
    this.service,
    this.profileService,
    this.empleadosService,
    this.session,
  });

  static const sidebarRoute = '/dashboard/dashboard/empleados';

  final VoidCallback onLogout;
  final ValueChanged<String> onNavigate;
  final CatalogosService? service;

  final UsersService? profileService;
  final EmpleadosService? empleadosService;
  final SessionStorage? session;

  @override
  State<CatalogoEmpleadosPage> createState() => _CatalogoEmpleadosPageState();
}

class _CatalogoEmpleadosPageState extends State<CatalogoEmpleadosPage> {
  static const _pageSizes = [5, 10, 25, 100];
  static const _allCilsAccess = 'TODAS';

  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _filterController = TextEditingController();
  late final _session = widget.session ?? SessionStorage();
  late final _service = widget.service ?? CatalogosService(session: _session);
  late final _empleadosService =
      widget.empleadosService ?? EmpleadosService(session: _session);

  http.Client? _profileClient;
  late final UsersService _profileService;
  late Future<_CatalogoEmpleadosData> _items;
  Map<String, String> _cilOptions = {};
  String? _selectedCil;
  String _filter = '';
  bool _saving = false;
  int _rowsPerPage = _pageSizes.first;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _profileService =
        widget.profileService ??
        UsersService(client: _profileClient = http.Client(), session: _session);
    _items = _initialize();
  }

  /// Obtiene los CIL permitidos desde `Access` del perfil, selecciona el
  /// primero y después consulta sus empleados.
  Future<_CatalogoEmpleadosData> _initialize() async {
    final options = await _loadCilOptions();
    if (options.isEmpty) {
      throw const AuthException('No tienes CIL asignados para consultar.');
    }
    final first = options.keys.first;
    await _session.guardarCil(first);
    if (mounted) {
      setState(() {
        _cilOptions = options;
        _selectedCil = first;
      });
    }
    return _loadData();
  }

  Future<Map<String, String>> _loadCilOptions() async {
    final access = (await _profileService.getEmpleados()).accesoCil.trim();
    final allCils = access.toUpperCase() == _allCilsAccess;

    var catalog = <Cil>[];
    try {
      catalog = await _service.getDataCatalogos<Cil>('cil');
    } on AuthException {
      if (allCils) rethrow;
      // Sin catálogo, los CIL asignados se muestran solo con su clave.
    }
    final descriptions = {for (final cil in catalog) cil.idCil: cil.descCil};

    final ids =
        allCils
            ? [
              for (final cil in catalog)
                if (cil.activo == '1') cil.idCil,
            ]
            : access
                .split(RegExp(r'[,;|\s]+'))
                .where((id) => id.isNotEmpty)
                .toList();
    return {for (final id in ids) id: descriptions[id] ?? ''};
  }

  Future<void> _selectCil(String cil) async {
    await _session.guardarCil(cil);
    if (!mounted) return;
    setState(() => _selectedCil = cil);
    _reloadData();
  }

  @override
  void dispose() {
    _filterController.dispose();
    if (widget.service == null) _service.dispose();
    if (widget.empleadosService == null) _empleadosService.dispose();
    _profileClient?.close();
    super.dispose();
  }

  Future<_CatalogoEmpleadosData> _loadData() async {
    final empleados = await _service.getDataCatalogosEmpleado();
    final funciones = await _service.getDataCatalogos<Funcione>('funciones');
    return (
      empleados: empleados,
      funciones: {
        for (final funcion in funciones) funcion.idFuncion: funcion.descFuncion,
      },
    );
  }

  void _reloadData() {
    final items = _cilOptions.isEmpty ? _initialize() : _loadData();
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

  Future<void> _addEmpleado(Map<int, String> funciones) async {
    if (funciones.isEmpty) {
      await showDialog<void>(
        context: context,
        builder:
            (context) => AlertDialog(
              icon: Icon(
                Icons.error_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: const Text('No se pudo agregar el empleado'),
              content: const Text('No hay funciones disponibles.'),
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
    final saved = await showAddEmpleadoDialog(
      context: context,
      funciones: funciones,
      ciles: _cilOptions,
      service: _empleadosService,
    );
    if (!mounted || saved == null) return;
    _reloadData();
    if (saved.success) {
      await showDialog<void>(
        context: context,
        builder:
            (context) => AlertDialog(
              icon: const Icon(
                Icons.check_circle_outline,
                color: Color(0xFF01A65B),
              ),
              title: const Text('Empleado guardado exitosamente.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Aceptar'),
                ),
              ],
            ),
      );
    } else {
      await showDialog<void>(
        context: context,
        builder:
            (context) => AlertDialog(
              icon: Icon(
                Icons.error_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: const Text('Alta incompleta'),
              content: Text(
                'El empleado se guardó, pero no se pudo crear el usuario. '
                'No vuelvas a dar de alta al empleado. ${saved.message}',
              ),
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

  Future<void> _editEmpleado(
    Empleado empleado,
    Map<int, String> funciones,
  ) async {
    final saved = await showEditEmpleadoDialog(
      context: context,
      empleado: empleado,
      funciones: funciones,
      ciles: _cilOptions,
      service: _empleadosService,
    );
    if (!mounted || saved == null) return;
    _reloadData();
    if (saved.success) {
      await showDialog<void>(
        context: context,
        builder:
            (context) => AlertDialog(
              icon: const Icon(
                Icons.check_circle_outline,
                color: Color(0xFF01A65B),
              ),
              title: const Text('Empleado correctamente actualizado.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Aceptar'),
                ),
              ],
            ),
      );
    } else {
      await showDialog<void>(
        context: context,
        builder:
            (context) => AlertDialog(
              icon: Icon(
                Icons.error_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: const Text('Edición incompleta'),
              content: Text(
                'El empleado se actualizó, pero no se pudo actualizar el usuario. '
                '${saved.message}',
              ),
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

  Future<void> _changePassword(Empleado empleado) async {
    final mensaje = await showPasswordEmpleadoDialog(
      context: context,
      empleado: empleado,
      service: _profileService,
    );
    if (!mounted || mensaje == null) return;
    await showDialog<void>(
      context: context,
      builder:
          (context) => AlertDialog(
            icon: const Icon(
              Icons.check_circle_outline,
              color: Color(0xFF01A65B),
            ),
            title: const Text('Contraseña actualizada.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Aceptar'),
              ),
            ],
          ),
    );
  }

  Future<void> _changeStatus(Empleado empleado) async {
    if (_saving) return;
    final enabling = empleado.activo != '1';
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
                  ? '¿Quieres habilitar este empleado?'
                  : '¿Quieres deshabilitar este empleado?',
            ),
            content: Text(
              '${enabling ? 'Se habilitará' : 'Se deshabilitará'}: '
              '${empleado.idEmpleado} - ${empleado.nombreEmpl} ${empleado.apellidoEmpl}',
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
    if (!mounted || confirmed != true || _saving) return;
    setState(() => _saving = true);
    String? errorMessage;
    var partial = false;
    try {
      await _empleadosService.setEmpleadoStatus(empleado, enabling ? '1' : '0');
    } on EmpleadoUsuarioException catch (error, stackTrace) {
      partial = true;
      final cause = error.cause;
      if (cause is AuthException) {
        errorMessage = cause.message;
      } else {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: cause,
            stack: stackTrace,
            context: ErrorDescription('al cambiar el estatus del usuario'),
          ),
        );
        errorMessage = 'Ocurrió un error inesperado al actualizar el usuario.';
      }
    } on AuthException catch (error) {
      errorMessage = error.message;
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          context: ErrorDescription('al cambiar el estatus del empleado'),
        ),
      );
      errorMessage = 'Ocurrió un error al cambiar el estatus.';
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (errorMessage == null || partial) _reloadData();
    await showDialog<void>(
      context: context,
      builder:
          (context) => AlertDialog(
            icon: Icon(
              errorMessage == null
                  ? Icons.check_circle_outline
                  : Icons.error_outline,
              color:
                  errorMessage == null
                      ? const Color(0xFF01A65B)
                      : Theme.of(context).colorScheme.error,
            ),
            title: Text(
              errorMessage == null
                  ? (enabling
                      ? 'Empleado habilitado'
                      : 'Empleado deshabilitado')
                  : (partial
                      ? 'Cambio incompleto'
                      : 'No se pudo cambiar el estatus'),
            ),
            content:
                errorMessage == null
                    ? null
                    : Text(
                      partial
                          ? 'El estatus del empleado se actualizó, pero el del usuario '
                              'no se confirmó. $errorMessage'
                          : errorMessage!,
                    ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Aceptar'),
              ),
            ],
          ),
    );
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
        selectedRoute: CatalogoEmpleadosPage.sidebarRoute,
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
                    'CATÁLOGO DE EMPLEADOS',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: const Color(0xFF18212A),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (constraints.maxWidth < 700) ...[
                    _buildFilter(),
                    const SizedBox(height: 12),
                    _buildSelectCil(),
                    const SizedBox(height: 12),
                    _buildAddButton(),
                  ] else
                    Row(
                      children: [
                        Expanded(flex: 3, child: _buildFilter()),
                        SizedBox(width: constraints.maxWidth * 0.03),
                        _buildSelectCil(width: 280),
                        SizedBox(width: constraints.maxWidth * 0.03),
                        Expanded(child: _buildAddButton()),
                      ],
                    ),
                  const SizedBox(height: 38),
                  Expanded(
                    child: Material(
                      color: Colors.white,
                      elevation: 7,
                      shadowColor: const Color(0x44000000),
                      child: FutureBuilder<_CatalogoEmpleadosData>(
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

  Widget _buildSelectCil({double? width}) => SelectCil(
    options: _cilOptions,
    value: _selectedCil,
    enabled: !_saving,
    onChanged: _selectCil,
    width: width,
  );

  Widget _buildAddButton() => FutureBuilder<_CatalogoEmpleadosData>(
    future: _items,
    builder:
        (context, snapshot) => SizedBox(
          height: 55,
          child: FilledButton(
            onPressed:
                _saving ||
                        snapshot.connectionState != ConnectionState.done ||
                        !snapshot.hasData
                    ? null
                    : () => _addEmpleado(snapshot.requireData.funciones),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF47885B),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: const Text('Agregar', style: TextStyle(fontSize: 16)),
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

  Widget _buildResults(
    BuildContext context,
    AsyncSnapshot<_CatalogoEmpleadosData> snapshot,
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

    final data = snapshot.requireData;
    final items = data.empleados;
    if (items.isEmpty) {
      return const Center(child: Text('No hay información disponible.'));
    }

    final query = _filter.trim().toLowerCase();
    final filtered =
        query.isEmpty
            ? items
            : items
                .where(
                  (empleado) => _cellValues(
                    empleado,
                    data.funciones,
                  ).any((value) => value.toLowerCase().contains(query)),
                )
                .toList();
    if (filtered.isEmpty) {
      return const Center(child: Text('No se encontraron resultados.'));
    }

    final start = _page * _rowsPerPage;
    final end = (start + _rowsPerPage).clamp(0, filtered.length);
    final lastPage = (filtered.length - 1) ~/ _rowsPerPage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _buildTable(filtered.sublist(start, end), data.funciones),
        ),
        _buildPagination(start + 1, end, filtered.length, lastPage),
      ],
    );
  }

  Widget _buildTable(
    List<Empleado> items,
    Map<int, String> funciones,
  ) => DataTable2(
    fixedTopRows: 1,
    minWidth: 1360,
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
    columns: const [
      DataColumn2(label: Text('Acciones'), fixedWidth: 160),
      DataColumn2(
        label: Text('Numero del empleado'),
        numeric: true,
        size: ColumnSize.S,
        headingRowAlignment: MainAxisAlignment.center,
      ),
      DataColumn2(
        label: Text('Nombre'),
        size: ColumnSize.L,
        headingRowAlignment: MainAxisAlignment.center,
      ),
      DataColumn2(
        label: Text('Apellidos'),
        size: ColumnSize.L,
        headingRowAlignment: MainAxisAlignment.center,
      ),
      DataColumn2(
        label: Text('Role del empleado'),
        size: ColumnSize.S,
        headingRowAlignment: MainAxisAlignment.center,
      ),
      DataColumn2(
        label: Text('Acceso CIL'),
        headingRowAlignment: MainAxisAlignment.center,
      ),
      DataColumn2(
        label: Text('Estatus'),
        size: ColumnSize.S,
        headingRowAlignment: MainAxisAlignment.center,
      ),
    ],
    rows: [
      for (final empleado in items)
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
                        _saving
                            ? null
                            : () => _editEmpleado(empleado, funciones),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    tooltip: 'Cambiar contraseña',
                    color: const Color(0xFF3085D6),
                    onPressed: _saving ? null : () => _changePassword(empleado),
                    icon: const Icon(Icons.manage_accounts_outlined),
                  ),
                  IconButton(
                    tooltip:
                        empleado.activo == '1' ? 'Deshabilitar' : 'Habilitar',
                    color:
                        empleado.activo == '1'
                            ? const Color(0xFFDD4B39)
                            : const Color(0xFF01A65B),
                    onPressed: _saving ? null : () => _changeStatus(empleado),
                    icon: Icon(
                      empleado.activo == '1' ? Icons.block : Icons.check_box,
                    ),
                  ),
                ],
              ),
            ),
            for (final value in _cellValues(empleado, funciones))
              DataCell(Center(child: Text(value, textAlign: TextAlign.center))),
          ],
        ),
    ],
  );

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
                const Text('Empleados por página:'),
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

  List<String> _cellValues(Empleado empleado, Map<int, String> funciones) => [
    empleado.idEmpleado.toString(),
    empleado.nombreEmpl,
    empleado.apellidoEmpl,
    funciones[empleado.fkFuncionEmpl] ??
        'Función desconocida: (${empleado.fkFuncionEmpl})',
    empleado.accesoCil,
    empleado.activo == '1' ? 'Activo' : 'Inactivo',
  ];
}
