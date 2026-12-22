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
import 'package:sil/features/catalogs/widgets/password_empleados.dart';
import 'package:sil/features/login/services/Users_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('valida y cambia la contraseña del empleado seleccionado', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1500, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    FlutterSecureStorage.setMockInitialValues({});
    final session = SessionStorage();
    await session.guardarNoEmpleado('123');
    await session.guardarToken('token');
    final writes = <Object?>[];
    var failPassword = true;
    final client = MockClient((request) async {
      final path = request.url.pathSegments.last;
      if (path == 'updatePassword') {
        writes.add(jsonDecode(request.body));
        return failPassword
            ? http.Response('', 500)
            : http.Response(
              jsonEncode({'Message': 'Contraseña cambiada'}),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
      }
      if (request.method != 'GET' && path != 'getCatalogData') {
        writes.add(path);
        return http.Response('', 500);
      }
      if (path == 'profile') {
        if (request.url.queryParameters['id'] == '43') {
          return http.Response(
            jsonEncode({
              'EmployeeNumber': 43,
              'Password': 'actual',
              'GivenName': 'Luis',
              'LastName': 'Perez',
              'Function': 2,
              'Access': '01',
              'Status': true,
              'RecordDate': '',
              'UpdateDate': '',
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({'Function': '2', 'Access': '01'}),
          200,
        );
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
            'nombre_empl': 'Ana',
            'apellido_empl': 'Ruiz',
            'fk_funcion_empl': 2,
            'acceso_cil': '01',
            'activo': '1',
            ...dates,
          },
          {
            'id_empleado': 43,
            'nombre_empl': 'Luis',
            'apellido_empl': 'Pérez',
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
        headers: {'content-type': 'application/json; charset=utf-8'},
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
    expect(find.byTooltip('Cambiar contraseña'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Cambiar contraseña').at(1));
    await tester.pumpAndSettle();
    final dialog = find.byType(PasswordEmpleadoDialog);
    expect(
      tester.widget<PasswordEmpleadoDialog>(dialog).empleado.idEmpleado,
      43,
    );
    final fields = find.descendant(
      of: dialog,
      matching: find.byType(TextField),
    );
    expect(fields, findsNWidgets(2));
    for (final field in tester.widgetList<TextField>(fields)) {
      expect(field.obscureText, isTrue);
    }
    final save = find.text('Guardar cambios');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Necesitas llenar este campo.'), findsNWidgets(2));
    await tester.enterText(fields.first, 'nueva');
    await tester.enterText(fields.last, 'distinta');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Las contraseñas no coinciden.'), findsOneWidget);
    expect(writes, isEmpty);

    await tester.enterText(fields.last, 'nueva');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('No se pudo cambiar la contraseña'), findsOneWidget);
    await tester.tap(find.text('Aceptar'));
    await tester.pumpAndSettle();
    expect(dialog, findsOneWidget);

    failPassword = false;
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
    expect(find.text('Contraseña actualizada.'), findsOneWidget);
    expect(find.text('Contraseña cambiada'), findsOneWidget);
    const body = {
      'Username': 43,
      'Password': 'actual',
      'ConfirmPassword': 'nueva',
    };
    expect(writes, [body, body]);
    await tester.tap(find.text('Aceptar'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
