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
import 'package:sil/features/catalogs/widgets/edit_empleado.dart';
import 'package:sil/features/login/services/Users_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('muestra errores, fallo parcial y confirmación de edición', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1500, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    FlutterSecureStorage.setMockInitialValues({});
    final session = SessionStorage();
    await session.guardarNoEmpleado('123');
    await session.guardarToken('token');
    var nombre = 'Ana';
    var failCatalog = true;
    var failUser = false;
    final writes = <String>[];
    final client = MockClient((request) async {
      final path = request.url.pathSegments.last;
      if (path == 'profile') {
        if (request.url.queryParameters['id'] == '123') {
          return http.Response(
            jsonEncode({'Function': '2', 'Access': '01'}),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'EmployeeNumber': 42,
            'Password': 'clave-de-prueba',
            'GivenName': nombre,
            'LastName': 'Ruiz',
            'Function': 2,
            'Access': '01',
            'Status': true,
            'RecordDate': '',
            'UpdateDate': '',
          }),
          200,
        );
      }
      if (path == 'saveCatalogData') {
        writes.add(path);
        if (failCatalog) return http.Response('', 500);
        final concepts = jsonDecode(request.body)['CatalogConcepts'] as List;
        nombre =
            concepts.firstWhere((item) => item['Key'] == 'nombre_empl')['Value']
                as String;
        return http.Response('', 200);
      }
      if (path == 'updateUserInfo') {
        writes.add(path);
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
        'empleados' => [
          {
            'id_empleado': 42,
            'nombre_empl': nombre,
            'apellido_empl': 'Ruiz',
            'fk_funcion_empl': 2,
            'acceso_cil': '01',
            'activo': '1',
            ...dates,
          },
        ],
        _ => throw StateError('Catalogo inesperado: $catalog'),
      };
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
    await tester.tap(find.byTooltip('Editar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Ana Nueva');
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();
    expect(find.text('No se pudo editar el empleado'), findsOneWidget);
    expect(find.text('No fue posible guardar el empleado.'), findsOneWidget);
    expect(writes, ['saveCatalogData']);
    await tester.tap(find.text('Aceptar'));
    await tester.pumpAndSettle();
    expect(find.byType(EditEmpleadoDialog), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).first)
          .controller!
          .text,
      'Ana Nueva',
    );

    failCatalog = false;
    failUser = true;
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();
    expect(find.text('Edición incompleta'), findsOneWidget);
    expect(find.textContaining('El empleado se actualizó'), findsOneWidget);
    expect(find.text('Ana Nueva'), findsOneWidget);
    await tester.tap(find.text('Aceptar'));
    await tester.pumpAndSettle();

    failUser = false;
    await tester.tap(find.byTooltip('Editar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Ana Final');
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();
    expect(find.text('Empleado y usuario actualizados.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Ana Final'), findsOneWidget);
    await tester.tap(find.text('Aceptar'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
