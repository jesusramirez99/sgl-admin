import 'package:flutter/material.dart';

import '../../login/models/auth_exception.dart';
import '../../login/models/mensaje.dart';
import '../../login/services/Users_service.dart';
import '../models/empleados.dart';

Future<Mensaje?> showPasswordEmpleadoDialog({
  required BuildContext context,
  required Empleado empleado,
  required UsersService service,
}) {
  return showDialog<Mensaje>(
    context: context,
    barrierDismissible: false,
    builder:
        (context) =>
            PasswordEmpleadoDialog(empleado: empleado, service: service),
  );
}

class PasswordEmpleadoDialog extends StatefulWidget {
  const PasswordEmpleadoDialog({
    super.key,
    required this.empleado,
    required this.service,
  });

  final Empleado empleado;
  final UsersService service;

  @override
  State<PasswordEmpleadoDialog> createState() => _PasswordEmpleadoDialogState();
}

class _PasswordEmpleadoDialogState extends State<PasswordEmpleadoDialog> {
  static const _slate = Color(0xFF455560);
  static const _amber = Color(0xFFF29D12);

  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Necesitas llenar este campo.';
    }
    return null;
  }

  String? _matches(String? value) =>
      _required(value) ??
      (value != _passwordController.text
          ? 'Las contraseñas no coinciden.'
          : null);

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final mensaje = await widget.service.updatePassword(
        widget.empleado.idEmpleado,
        _passwordController.text,
      );
      if (mounted) Navigator.of(context).pop(mensaje);
    } on AuthException catch (error) {
      if (mounted) await _showError(error.message);
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          context: ErrorDescription('al cambiar la contraseña del empleado'),
        ),
      );
      if (mounted) {
        await _showError('Ocurrió un error al cambiar la contraseña.');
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
          title: const Text('No se pudo cambiar la contraseña'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Aceptar'),
            ),
          ],
        ),
  );

  Widget _passwordField(
    TextEditingController controller,
    String label,
    String hint,
    FormFieldValidator<String> validator,
  ) => TextFormField(
    controller: controller,
    enabled: !_saving,
    obscureText: true,
    enableSuggestions: false,
    autocorrect: false,
    autovalidateMode: AutovalidateMode.onUserInteraction,
    validator: validator,
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      border: const OutlineInputBorder(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final password = _passwordField(
      _passwordController,
      'Contraseña',
      'Nueva contraseña',
      _required,
    );
    final confirm = _passwordField(
      _confirmController,
      'Confirme contraseña',
      'Confirme contraseña',
      _matches,
    );
    return PopScope(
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
                color: _slate,
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'CAMBIAR CONTRASEÑA',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Cerrar',
                      onPressed:
                          _saving ? null : () => Navigator.of(context).pop(),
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
                          password,
                          const SizedBox(height: 18),
                          confirm,
                          const SizedBox(height: 18),
                          Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton.icon(
                              onPressed: _saving ? null : _save,
                              style: FilledButton.styleFrom(
                                backgroundColor: _amber,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(150, 48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              icon: const Icon(Icons.save_outlined),
                              label: Text(
                                _saving ? 'Guardando...' : 'Guardar cambios',
                              ),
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
}
