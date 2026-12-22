import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sil/core/services/session_storage.dart';
import 'package:sil/features/catalogs/pages/catalogo_empleados/catalogo_empleados.dart';
import 'package:sil/features/catalogs/services/catalogos_service.dart';
import 'package:sil/features/catalogs/services/empleados_service.dart';
import 'package:sil/features/catalogs/widgets/add_empleado.dart';
import 'package:sil/features/catalogs/widgets/selector_opciones.dart';
import 'package:sil/features/login/services/Users_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('muestra errores, alta parcial y confirmación de alta', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1500, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    FlutterSecureStorage.setMockInitialValues({});
    final session = SessionStorage();
    await session.guardarNoEmpleado('123');
    await session.guardarToken('token');
    var failCatalog = true;
    var failUser = false;
    var employeeQueries = 0;
    final writes = <String>[];
    final client = MockClient((request) async {
      final path = request.url.pathSegments.last;
      if (path == 'profile') {
        return http.Response(
          jsonEncode({'Function': '2', 'Access': '01'}),
          200,
        );
      }
      if (path == 'saveCatalogData') {
        writes.add(path);
        final concepts = jsonDecode(request.body)['CatalogConcepts'] as List;
        expect(
          concepts.firstWhere((item) => item['Key'] == 'activo')['Value'],
          '0',
        );
        return http.Response('', failCatalog ? 500 : 200);
      }
      if (path == 'updateUserInfo') {
        writes.add(path);
        expect(jsonDecode(request.body)['Status'], false);
        return http.Response('', failUser ? 500 : 200);
      }
      expect(path, 'getCatalogData');
      final catalog = request.url.queryParameters['catalog'];
      const dates = {
        'fecha_registro': '2026-01-01',
        'fecha_actualizacion': '2026-01-01',
      };
      final data = switch (catalog) {
        'cil' => [
          {'id_cil': '01', 'desc_cil': 'Norte', 'activo': '1', ...dates},
        ],
        'funciones' => [
          {'id_funcion': 2, 'desc_funcion': 'Operador', ...dates},
        ],
        'empleados' => <Object>[],
        _ => throw StateError('Catalogo inesperado: $catalog'),
      };
      if (catalog == 'empleados') employeeQueries++;
      return http.Response(
        jsonEncode({
          'Catalog': {catalog: data},
        }),
        200,
      );
    });
    addTearDown(client.close);
    final catalogs = CatalogosService(client: client, session: session);
    final employees = EmpleadosService(client: client, session: session);
    addTearDown(catalogs.dispose);
    addTearDown(employees.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: CatalogoEmpleadosPage(
          onLogout: () {},
          onNavigate: (_) {},
          session: session,
          service: catalogs,
          empleadosService: employees,
          profileService: UsersService(client: client, session: session),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Finder field(String label) => find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.labelText == label,
    );
    Future<void> openAndFill() async {
      await tester.tap(find.widgetWithText(FilledButton, 'Agregar'));
      await tester.pumpAndSettle();
      for (final (label, value) in [
        ('Nombre', 'Ana'),
        ('Apellido', 'Ruiz'),
        ('Número de empleado', '42'),
        ('Contraseña', 'clave'),
      ]) {
        await tester.ensureVisible(field(label));
        await tester.enterText(field(label), value);
      }
      await tester.ensureVisible(find.byType(SelectorOpciones<int>));
      await tester.tap(find.byType(SelectorOpciones<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Operador').last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(SelectorOpciones<String>));
      await tester.tap(find.byType(SelectorOpciones<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('01 - Norte').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(SelectorOpciones<String>));
      await tester.pumpAndSettle();
    }

    Future<void> save() async {
      final button = find.descendant(
        of: find.byType(AddEmpleadoDialog),
        matching: find.byWidgetPredicate((widget) => widget is FilledButton),
      );
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    await openAndFill();
    await save();
    expect(find.text('No se pudo guardar el empleado'), findsOneWidget);
    expect(find.text('No fue posible guardar el empleado.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(writes, ['saveCatalogData']);
    await tester.tap(find.text('Aceptar'));
    await tester.pumpAndSettle();
    expect(find.byType(AddEmpleadoDialog), findsOneWidget);
    expect(tester.widget<TextField>(field('Nombre')).controller!.text, 'Ana');

    failCatalog = false;
    failUser = true;
    await save();
    expect(find.text('Alta incompleta'), findsOneWidget);
    expect(find.textContaining('No vuelvas a dar de alta'), findsOneWidget);
    expect(employeeQueries, 2);
    await tester.tap(find.text('Aceptar'));
    await tester.pumpAndSettle();

    failUser = false;
    await openAndFill();
    await save();
    expect(find.text('Empleado guardado exitosamente.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(employeeQueries, 3);
    await tester.tap(find.text('Aceptar'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
