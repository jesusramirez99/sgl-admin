import 'package:flutter/material.dart';

import '../models/auth_exception.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.onLogin, this.successRoute});

  final Future<void> Function(String noEmpleado, String password) onLogin;
  final String? successRoute;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const _backgroundUrl = 'http://10.10.76.150:8080/imagenes/login.png';
  static const _logoUrl = 'http://10.10.76.150:8080/imagenes/card-login.png';

  final _formKey = GlobalKey<FormState>();
  final _employeeController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _employeeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Necesitas llenar este campo.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_isLoading || !_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await widget.onLogin(
        _employeeController.text.trim(),
        _passwordController.text,
      );
      if (mounted && widget.successRoute != null) {
        _passwordController.clear();
        Navigator.of(context).pushReplacementNamed(widget.successRoute!);
      }
    } on AuthException catch (error) {
      if (mounted) {
        setState(() => _isLoading = false);
        await showDialog<void>(
          context: context,
          builder:
              (context) => AlertDialog(
                icon: const Icon(Icons.error_outline, color: Color(0xFFDC3545)),
                title: const Text('Oops...'),
                content: Text(error.message),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Aceptar'),
                  ),
                ],
              ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage =
              'No fue posible iniciar sesi\u00f3n. Intenta de nuevo.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: LayoutBuilder(
              builder:
                  (context, constraints) => Image.network(
                    _backgroundUrl,
                    width: constraints.maxWidth,
                    height: constraints.maxHeight,
                    webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    excludeFromSemantics: true,
                    errorBuilder:
                        (context, error, stackTrace) =>
                            const ColoredBox(color: Color(0xFFE9ECEF)),
                  ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: _buildForm(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    const headingStyle = TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w500,
      color: Color(0xFF212529),
    );

    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 360,
              height: 170,
              child: Image.network(
                _logoUrl,
                width: 360,
                height: 170,
                webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                fit: BoxFit.contain,
                semanticLabel: 'Logotipo',
                errorBuilder:
                    (context, error, stackTrace) => const Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        size: 48,
                        semanticLabel: 'Logotipo no disponible',
                      ),
                    ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Usuario', style: headingStyle),
            const SizedBox(height: 8),
            TextFormField(
              controller: _employeeController,
              enabled: !_isLoading,
              autofillHints: const [AutofillHints.username],
              textInputAction: TextInputAction.next,
              autocorrect: false,
              enableSuggestions: false,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: _validateRequired,
              decoration: const InputDecoration(
                labelText: 'No. empleado',
                hintText: 'Numero de empleado',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Contrase\u00f1a', style: headingStyle),
            const SizedBox(height: 8),
            TextFormField(
              controller: _passwordController,
              enabled: !_isLoading,
              obscureText: _obscurePassword,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              autocorrect: false,
              enableSuggestions: false,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: _validateRequired,
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Contrase\u00f1a',
                hintText: 'Password',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip:
                      _obscurePassword
                          ? 'Mostrar contrase\u00f1a'
                          : 'Ocultar contrase\u00f1a',
                  onPressed:
                      _isLoading
                          ? null
                          : () => setState(() {
                            _obscurePassword = !_obscurePassword;
                          }),
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Semantics(
                liveRegion: true,
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: _isLoading ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFDC3545),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                child:
                    _isLoading
                        ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            semanticsLabel: 'Ingresando',
                          ),
                        )
                        : const Text('Ingresar'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
