import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import '../../login/models/auth_exception.dart';
import '../models/empleados.dart';
import '../services/empleados_service.dart';
import 'selector_opciones.dart';

Future<({bool success, String? message})?> showEditEmpleadoDialog({
  required BuildContext context,
  required Empleado empleado,
  required Map<int, String> funciones,
  required Map<String, String> ciles,
  required EmpleadosService service,
}) {
  return showDialog<({bool success, String? message})>(
    context: context,
    barrierDismissible: false,
    builder:
        (context) => EditEmpleadoDialog(
          empleado: empleado,
          funciones: funciones,
          ciles: ciles,
          service: service,
        ),
  );
}

class EditEmpleadoDialog extends StatefulWidget {
  const EditEmpleadoDialog({
    super.key,
    required this.empleado,
    required this.funciones,
    required this.ciles,
    required this.service,
  });

  final Empleado empleado;
  final Map<int, String> funciones;
  final Map<String, String> ciles;
  final EmpleadosService service;

  @override
  State<EditEmpleadoDialog> createState() => _EditEmpleadoDialogState();
}

class _EditEmpleadoDialogState extends State<EditEmpleadoDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.empleado.nombreEmpl);
  late final _apellido = TextEditingController(
    text: widget.empleado.apellidoEmpl,
  );
  late int? _funcion =
      widget.funciones.containsKey(widget.empleado.fkFuncionEmpl)
          ? widget.empleado.fkFuncionEmpl
          : null;
  late final bool _todosLosCiles =
      widget.empleado.accesoCil.trim().toUpperCase() == 'TODAS';
  late final Set<String> _cilesNoDisponibles =
      _todosLosCiles
          ? {}
          : _cilesOriginales.difference(widget.ciles.keys.toSet());
  late final Set<String> _cilesOriginales =
      widget.empleado.accesoCil
          .split(RegExp(r'[,;|\s]+'))
          .where((cil) => cil.isNotEmpty)
          .toSet();
  late Set<String> _ciles =
      _todosLosCiles
          ? widget.ciles.keys.toSet()
          : _cilesOriginales.intersection(widget.ciles.keys.toSet());
  bool _saving = false;
  bool _funcionError = false;
  bool _cilesError = false;

  Future<void> _save() async {
    if (_saving) return;
    final validFields = _formKey.currentState!.validate();
    setState(() {
      _funcionError = _funcion == null;
      _cilesError = !_todosLosCiles && _ciles.isEmpty && _cilesNoDisponibles.isEmpty;
    });
    if (!validFields || _funcionError || _cilesError) return;

    final unchangedCiles = setEquals(
      _ciles,
      _cilesOriginales.intersection(widget.ciles.keys.toSet()),
    );
    final acceso = _todosLosCiles || unchangedCiles
        ? widget.empleado.accesoCil
        : {..._ciles, ..._cilesNoDisponibles}.join(',');
    final actualizado = widget.empleado.copyWith(
      nombreEmpl: _nombre.text.trim(),
      apellidoEmpl: _apellido.text.trim(),
      fkFuncionEmpl: _funcion!,
      accesoCil: acceso,
    );
    setState(() => _saving = true);
    try {
      await widget.service.updateEmpleado(actualizado);
      if (mounted) Navigator.of(context).pop((success: true, message: null));
    } on EmpleadoUsuarioException catch (error, stackTrace) {
      final cause = error.cause;
      if (cause is! AuthException) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: cause,
            stack: stackTrace,
            context: ErrorDescription('al editar el usuario del empleado'),
          ),
        );
      }
      if (mounted) {
        Navigator.of(context).pop((
          success: false,
          message: cause is AuthException
              ? cause.message
              : 'Ocurrió un error inesperado al editar el usuario.',
        ));
      }
    } on AuthException catch (error) {
      if (mounted) await _showError(error.message);
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          context: ErrorDescription('al editar el empleado'),
        ),
      );
      if (mounted) {
        await _showError('Ocurrió un error al editar el empleado.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _showError(String message) => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder:
        (context) => AlertDialog(
          icon: Icon(
            Icons.error_outline,
            color: Theme.of(context).colorScheme.error,
          ),
          title: const Text('No se pudo editar el empleado'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Aceptar'),
            ),
          ],
        ),
  );

  @override
  void dispose() {
    _nombre.dispose();
    _apellido.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Dialog(
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 680, maxHeight: 600),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            color: const Color(0xFF455560),
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'EDITAR EMPLEADO',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Cerrar',
                  onPressed: _saving ? null : () => Navigator.of(context).pop(),
                  color: Colors.white,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          Flexible(
            child: ColoredBox(
              color: const Color(0xFFF4F4F5),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nombre,
                      enabled: !_saving,
                      validator: (value) => value == null || value.trim().isEmpty
                          ? 'Necesitas llenar este campo.' : null,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nombre',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _apellido,
                      enabled: !_saving,
                      validator: (value) => value == null || value.trim().isEmpty
                          ? 'Necesitas llenar este campo.' : null,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Apellido',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (!widget.funciones.containsKey(
                      widget.empleado.fkFuncionEmpl,
                    )) ...[
                      Text(
                        'Rol actual no disponible: ${widget.empleado.fkFuncionEmpl}.',
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (widget.funciones.isEmpty)
                      const Text('No hay roles disponibles.')
                    else
                      AbsorbPointer(
                        absorbing: _saving,
                        child: SelectorOpciones<int>(
                        label: 'Rol',
                        opciones: widget.funciones,
                        seleccion: _funcion == null ? {} : {_funcion!},
                        error: _funcionError ? 'Selecciona un rol.' : null,
                        onChanged:
                            (seleccion) =>
                                setState(() {
                                  _funcion = seleccion.single;
                                  _funcionError = false;
                                }),
                        ),
                      ),
                    const SizedBox(height: 18),
                    if (_todosLosCiles) ...[
                      const Text(
                        'Acceso actual: TODAS. No se puede modificar desde este formulario.',
                      ),
                      const SizedBox(height: 8),
                    ] else if (_cilesNoDisponibles.isNotEmpty) ...[
                      Text(
                        'CIL actuales no disponibles: ${_cilesNoDisponibles.join(', ')}. Se conservarán.',
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (widget.ciles.isEmpty)
                      const Text('No hay CIL disponibles.')
                    else
                      AbsorbPointer(
                        absorbing: _saving || _todosLosCiles,
                        child: SelectorOpciones<String>(
                        label: 'Acceso CIL',
                        multiple: true,
                        opciones: {
                          for (final entry in widget.ciles.entries)
                            entry.key:
                                entry.value.isEmpty
                                    ? entry.key
                                    : '${entry.key} - ${entry.value}',
                        },
                        seleccion: _ciles,
                        error: _cilesError ? 'Selecciona al menos un CIL.' : null,
                        onChanged:
                            (seleccion) => setState(() {
                              _ciles = seleccion;
                              _cilesError = false;
                            }),
                        ),
                      ),
                    if (_cilesError && widget.ciles.isEmpty)
                      const Text('Selecciona al menos un CIL.'),
                    if (_funcionError && widget.funciones.isEmpty)
                      const Text('Selecciona un rol.'),
                    const SizedBox(height: 18),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: _saving ? null : _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFF29D12),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(150, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        icon: const Icon(Icons.save_outlined),
                        label: Text(_saving ? 'Guardando...' : 'Guardar cambios'),
                      ),
                    ),
                  ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    ),
  );
}
