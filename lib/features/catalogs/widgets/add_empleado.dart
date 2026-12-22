import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../login/models/auth_exception.dart';
import '../../login/models/usuario.dart';
import '../models/empleados.dart';
import '../services/empleados_service.dart';
import 'selector_opciones.dart';

Future<({bool success, String? message})?> showAddEmpleadoDialog({
  required BuildContext context,
  required Map<int, String> funciones,
  required Map<String, String> ciles,
  required EmpleadosService service,
}) {
  return showDialog<({bool success, String? message})>(
    context: context,
    barrierDismissible: false,
    builder:
        (context) => AddEmpleadoDialog(
          funciones: funciones,
          ciles: ciles,
          service: service,
        ),
  );
}

class AddEmpleadoDialog extends StatefulWidget {
  const AddEmpleadoDialog({
    super.key,
    required this.funciones,
    required this.ciles,
    required this.service,
  });

  final Map<int, String> funciones;
  final Map<String, String> ciles;
  final EmpleadosService service;

  @override
  State<AddEmpleadoDialog> createState() => _AddEmpleadoDialogState();
}

class _AddEmpleadoDialogState extends State<AddEmpleadoDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _apellido = TextEditingController();
  final _numero = TextEditingController();
  final _password = TextEditingController();
  int? _funcion;
  Set<String> _ciles = {};
  bool _saving = false;
  bool _rolesError = false;
  bool _cilesError = false;

  @override
  void dispose() {
    _nombre.dispose();
    _apellido.dispose();
    _numero.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final validFields = _formKey.currentState!.validate();
    setState(() {
      _rolesError = _funcion == null;
      _cilesError = _ciles.isEmpty;
    });
    if (!validFields || _funcion == null || _ciles.isEmpty) return;

    final now = DateTime.now();
    final empleado = Empleado(
      idEmpleado: int.parse(_numero.text),
      nombreEmpl: _nombre.text.trim().toUpperCase(),
      apellidoEmpl: _apellido.text.trim().toUpperCase(),
      fkFuncionEmpl: _funcion!,
      accesoCil: _ciles.join(','),
      activo: '1',
      fechaRegistro: now,
      fechaActualizacion: now,
    );
    final usuario = Usuario(
      employeeNumber: empleado.idEmpleado,
      password: _password.text,
      givenName: empleado.nombreEmpl,
      lastName: empleado.apellidoEmpl,
      function: empleado.fkFuncionEmpl,
      access: empleado.accesoCil,
      status: false,
      recordDate: '',
      updateDate: '',
    );
    setState(() => _saving = true);
    try {
      await widget.service.createEmpleado(empleado, usuario);
      if (!mounted) return;
      Navigator.of(context).pop((success: true, message: null));
    } on EmpleadoUsuarioException catch (error, stackTrace) {
      final cause = error.cause;
      if (cause is! AuthException) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: cause,
            stack: stackTrace,
            context: ErrorDescription('al crear el usuario del empleado'),
          ),
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop((
        success: false,
        message:
            cause is AuthException
                ? cause.message
                : 'Ocurrió un error inesperado al crear el usuario.',
      ));
    } on AuthException catch (error) {
      if (mounted) await _showError(error.message);
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          context: ErrorDescription('al guardar el empleado'),
        ),
      );
      if (mounted) {
        await _showError('Ocurrió un error al guardar el empleado.');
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
          title: const Text('No se pudo guardar el empleado'),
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
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Dialog(
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 680, maxHeight: 700),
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
                    'AGREGAR EMPLEADO',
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
                      textCapitalization: TextCapitalization.words,
                      validator: (value) => value == null || value.trim().isEmpty
                          ? 'Necesitas llenar este campo.' : null,
                      decoration: const InputDecoration(
                        labelText: 'Nombre',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _apellido,
                      enabled: !_saving,
                      textCapitalization: TextCapitalization.words,
                      validator: (value) => value == null || value.trim().isEmpty
                          ? 'Necesitas llenar este campo.' : null,
                      decoration: const InputDecoration(
                        labelText: 'Apellido',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 18),
                    AbsorbPointer(
                      absorbing: _saving,
                      child: SelectorOpciones<int>(
                      label: 'Rol',
                      opciones: widget.funciones,
                      seleccion: _funcion == null ? {} : {_funcion!},
                      error: _rolesError ? 'Selecciona un rol.' : null,
                      onChanged:
                          (seleccion) =>
                              setState(() {
                                _funcion = seleccion.single;
                                _rolesError = false;
                              }),
                      ),
                    ),
                    const SizedBox(height: 18),
                    AbsorbPointer(
                      absorbing: _saving,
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
                          (seleccion) =>
                              setState(() {
                                _ciles = seleccion;
                                _cilesError = false;
                              }),
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _numero,
                      enabled: !_saving,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) {
                        final numero = int.tryParse(value ?? '');
                        return numero == null || numero <= 0
                            ? 'Ingresa un número de empleado válido.'
                            : null;
                      },
                      decoration: const InputDecoration(
                        labelText: 'Número de empleado',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _password,
                      enabled: !_saving,
                      obscureText: true,
                      enableSuggestions: false,
                      autocorrect: false,
                      validator: (value) => value == null || value.trim().isEmpty
                          ? 'Necesitas llenar este campo.' : null,
                      decoration: const InputDecoration(
                        labelText: 'Contraseña',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: _saving ? null : _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF188654),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(150, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        icon: const Icon(Icons.save_outlined),
                        label: Text(_saving ? 'Guardando...' : 'Agregar'),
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
