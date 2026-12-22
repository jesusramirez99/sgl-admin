# Organizacion de lib

```text
lib/
|-- main.dart
|-- core/
|   |-- config/environment.dart
|   `-- services/
|       |-- operario_service.dart
|       `-- session_storage.dart
|-- features/
|   |-- cil/pages/chose_cil_page.dart
|   |-- login/
|   |   |-- pages/
|   |   |-- models/
|   |   |-- services/
|   |   `-- widgets/
|   `-- catalogs/
|       |-- pages/
|       |-- models/
|       `-- services/
`-- shared/
    |-- layouts/
    |-- widgets/
    |   |-- navbar/
    |   `-- sidebar/
    |-- modals/
    `-- models/
```

## Funcionalidades

- `features/login/pages/`: pantallas de inicio de sesion.
- `features/login/models/`: modelos de usuario, credenciales y respuesta de login.
- `features/login/services/`: integracion con el servicio de autenticacion.
- `features/catalogs/pages/`: pantallas de consulta y mantenimiento de catalogos.
- `features/catalogs/models/`: modelos para mapear los datos de cada catalogo.
- `features/catalogs/services/`: consultas y operaciones contra la API de catalogos.

## Elementos compartidos

- `shared/layouts/`: estructura comun que combina navbar, sidebar y contenido.
- `shared/widgets/navbar/`: barra superior reutilizable.
- `shared/widgets/sidebar/`: menu lateral reutilizable.
- `shared/modals/`: dialogos compartidos, como confirmacion o captura de datos,
  usando `showDialog` y `Dialog` o `AlertDialog`; tambien hojas con
  `showModalBottomSheet`.
- `shared/models/`: modelos de datos usados por varios modulos, como respuestas
  paginadas. Los modelos exclusivos de login o catalogos permanecen en su modulo.

## Convenciones

Los modelos (`models`) representan datos y pueden implementar `fromJson` y
`toJson` para mapear respuestas de una API. Los modales (`modals`) son ventanas
de interfaz; no cumplen la misma funcion.

Usa nombres de archivo en `snake_case`, por ejemplo `login_page.dart`,
`catalog_model.dart`, `app_navbar.dart` y `confirmation_dialog.dart`.
Una modal exclusiva de un modulo puede ir en su propia carpeta `modals/` dentro
de esa funcionalidad; solo las reutilizables deben ir en `shared/modals/`.

Los archivos `.gitkeep` conservan las carpetas vacias en Git y se pueden eliminar
al agregar el primer archivo real en cada carpeta.

## Login implementado

`main.dart` abre `LoginPage` e inyecta `LoginService.login` en `onLogin`.
El flujo es:

1. Validar campos y configuracion de cifrado.
2. Enviar `POST /login/authenticate` con JSON `Username` y `Password`.
3. Obtener `token` y comprobar que sea un JWT con `exp` vigente.
4. Guardar `NoEmpleado` cifrado y el token en `flutter_secure_storage`.
5. Consultar `GET /profile?id=<NoEmpleado>` con `Authorization: Bearer <token>`.
6. Mapear `Function` y `Access` del perfil; guardar ambos cifrados con las
   claves `funcion` y `CIL`, respectivamente. `Access` determina el CIL del usuario.
7. Navegar a `/catalogo-cil`, protegida por `SessionGuard`.

El numero de empleado se conserva como texto, incluidos ceros iniciales.
La contrasena se envia sin recortar espacios y nunca se persiste.
Si falla el login o el perfil, se eliminan los datos de la sesion incompleta.
El perfil debe incluir un `Access` de texto no vacío; no se usa el CIL de una
sesión anterior si falta este dato. Al cerrar sesión también se elimina `CIL`.

`SessionGuard` comprueba la sesion al entrar y al volver a primer plano;
programa un temporizador para regresar al login al vencer el JWT.
El analisis local del JWT no verifica su firma ni sustituye la autorizacion del
servidor. No se implementa renovacion de tokens porque no se proporciono ese API.

`UsersService.getUsuario` consulta `GET profile?id=<número>` y devuelve
el perfil `Usuario` del empleado solicitado. `UsersService.createUsuario` y `UsersService.editUsuario` envían
`POST updateUserInfo` con token Bearer. Construyen el cuerpo con los datos del
empleado del catálogo y la contraseña y estatus de `Usuario`. Devuelven el
cuerpo de la respuesta como texto.

`CatalogoCilPage` muestra el catalogo CIL y permite administrarlo dentro de la
sesion autenticada.

[`AccionesService`](./features/catalogs/services/acciones_service.dart) ofrece
alta, edicion y cambio de estatus mediante `saveCatalogData`. El alta envia
`Id: '0'`; la edicion y el cambio de estatus usan el ID de la accion existente.
El catálogo de Acciones pide solo la descripción en los formularios de alta y
edición, con el mismo diseño que Entregas. Desde la tabla se puede editar un
registro activo, deshabilitarlo o volver a habilitarlo. Los cambios de estatus
se confirman en un diálogo que indica la operación y la acción afectada.
Tras una escritura exitosa, el catálogo vuelve a consultarse automáticamente
y muestra un cuadro de confirmación con el resultado.
La tabla de Acciones pagina los resultados filtrados en grupos de 5, 10, 25 o
100 registros, sin volver a consultar la API al cambiar de página.
En Acciones y Baños, los encabezados de descripción, estatus y fechas permiten
alternar el orden ascendente y descendente, con el indicador al pasar el cursor
como en CIL, sin resaltar el fondo del encabezado. Se ordenan todos los resultados filtrados antes de paginar, sin
nuevas peticiones; las fechas se comparan como fechas y no como texto.

[`CatalogoBaniosPage`](./features/catalogs/pages/catalogo_banios/catalogo_banios.dart)
consulta `banios` mediante `CatalogosService`. El filtro y la paginación de
5, 10, 25 o 100 registros son locales.
La opción «Baños» del menú lateral abre `/catalogo-banios`, protegida por
`SessionGuard`. El menú se despliega debajo de la barra superior compartida.
[`BaniosService`](./features/catalogs/services/banios_service.dart) ofrece
alta, edición y cambio de estatus mediante `saveCatalogData`. El alta envía
`Id: '0'`; la edición y el cambio de estatus usan el ID del baño existente.
Desde la pantalla se puede agregar un baño y editar la descripción de un
registro activo. Cada operación abre su propio formulario y, tras guardar,
la tabla se vuelve a consultar y se muestra una confirmación. La columna
«Acciones» permite habilitar o deshabilitar registros previa confirmación.
El ID del baño no se muestra en la tabla, pero se conserva para el filtro y
las operaciones de escritura.

[`CatalogoEmpleadosPage`](./features/catalogs/pages/catalogo_empleados/catalogo_empleados.dart)
consulta los empleados del CIL seleccionado mediante
`CatalogosService.getDataCatalogosEmpleado()` y muestra los datos del empleado
en una tabla con filtro local y paginación de 5, 10, 25 o 100
registros. La función se muestra por su identificador y el acceso CIL conserva
el valor recibido de la API. La columna «Acciones» permite cambiar el estatus
tras una confirmación y abre el diálogo
[`EditEmpleadoDialog`](./features/catalogs/widgets/edit_empleado.dart) para
nombre, apellido, rol y acceso CIL; al guardar actualiza el catálogo y lo
recarga. Los CIL fuera de las opciones autorizadas se conservan; el acceso
`TODAS` se conserva sin poder modificarse desde este formulario. Antes de guardar
se consulta el perfil del empleado para conservar contraseña y estado; después de
actualizar el catálogo se llama a `updateUserInfo`. Si falla esta última operación,
se informa que la edición quedó incompleta. El resultado exitoso o el error de
guardado se muestra en un diálogo. La opción
«Empleados» abre `/catalogo-empleados`,
protegida por `SessionGuard`, con la barra superior y el menú lateral compartidos.
La acción «Cambiar contraseña» abre
[`PasswordEmpleadoDialog`](./features/catalogs/widgets/password_empleados.dart);
pide la contraseña y su confirmación, valida que coincidan y llama a
`UsersService.updatePassword`; el resultado se muestra en un diálogo.
El botón «Agregar» abre [`AddEmpleadoDialog`](./features/catalogs/widgets/add_empleado.dart),
con campos de nombre, apellido, rol, acceso CIL, número de empleado y contraseña.
Los roles provienen del catálogo de funciones y el selector de acceso permite
elegir varios CIL entre los autorizados al usuario. Al guardar se registra el
empleado y, solo después de confirmar esa operación, se crea el usuario con la
contraseña capturada y `Status: false`. Si falla la segunda operación, se avisa
que el empleado ya fue guardado y se actualiza el catálogo. La confirmación
del alta y los errores se muestran en diálogos.
[`EmpleadosService`](./features/catalogs/services/empleados_service.dart) ofrece
alta, edición y cambio de estatus mediante `saveCatalogData`. El alta envía `Id: '0'` y
`activo: '0'` (inactivo), igual que el usuario con `Status: false`; la edición y el cambio de estatus usan el ID existente. Siempre
se envían número de empleado (`id_empleado`), nombre, apellido, función y acceso
CIL; las fechas y la contraseña no forman parte de esa solicitud. La contraseña
se envía por separado a `updateUserInfo` después del alta del empleado.
Al cambiar el estatus se consulta primero el perfil para conservar la contraseña;
después de guardar el empleado se actualiza el usuario con `Status: true` para
activo y `false` para inactivo. Si falla la actualización del usuario se informa
el cambio parcial y se recarga el catálogo.
`CatalogosService.getDataCatalogosEmpleado()` permite consultar empleados por
el CIL seleccionado: lee y descifra `CIL` desde `SessionStorage` y envía
`POST getCatalogData?catalog=empleados&cil=<CIL>` con token Bearer y cuerpo `{}`.
Devuelve `Future<List<Empleado>>` y requiere un CIL seleccionado. La pantalla usa
este método tanto al abrirse como al reintentar. Si falta el CIL, muestra el
aviso del servicio y no envía la petición. El filtro y la paginación siguen
siendo locales sobre los empleados obtenidos para ese CIL.
El CIL se asigna automáticamente desde `Access` al iniciar sesión, por lo que
no es necesario seleccionarlo manualmente para consultar los empleados.
Entre el buscador y el botón «Agregar», el selector
[`SelectCil`](./features/catalogs/widgets/select_cil.dart) muestra los CIL a los
que tiene acceso el usuario. Al abrir el catálogo se consulta el perfil
(`GET profile?id=<NoEmpleado>`) y se lee `Access`: si es `TODAS`, se cargan todos
los CIL activos del catálogo; si contiene una o varias claves (separadas por
coma, punto y coma, `|` o espacio), solo esas. Se selecciona la primera opción,
se guarda cifrada en `SessionStorage` y se consultan sus empleados. Al elegir
otro CIL se guarda y se recarga la tabla. Con un solo CIL el selector queda fijo.
El selector usa `DropdownMenu`, por lo que la lista se despliega debajo del
campo con su mismo ancho (parámetros `width` y `height`). La lista tiene un alto
máximo de 240 px (`menuHeight`) y hace scroll cuando hay más CIL.

## Configuracion de ambiente

`core/config/environment.dart` reemplaza `environment.ts`. Por defecto usa
`http://10.10.76.150/cilDev/api`. `PRODUCTION=true` selecciona
`http://10.10.76.150/cil/api`; `API_BASE_URL` permite sobreescribir ambas URLs.

Para desarrollo, establece localmente una variable de entorno
`SIL_CRYPTO_PASSPHRASE` con la misma passphrase que utiliza Angular y ejecuta en
PowerShell:

```powershell
flutter run --dart-define="MI_CLAVE_SECRETA=$env:SIL_CRYPTO_PASSPHRASE"
```

Para produccion, agrega `--dart-define=PRODUCTION=true`. Para otra API, agrega
`--dart-define=API_BASE_URL=https://tu-servidor/api`.
No agregues la clave real al repositorio ni la compartas por el chat.
Una clave incluida con `--dart-define` se puede extraer de una app distribuida;
esta configuracion mantiene compatibilidad, no convierte al cliente en un lugar
seguro para secretos de servidor. Si la clave esta vacia, el login no envia datos.

## Compatibilidad y seguridad

`OperarioService` reproduce `CryptoJS.AES.encrypt(JSON.stringify(texto), clave)`:
AES-256-CBC, PKCS7, sal aleatoria de 8 bytes, envoltura OpenSSL `Salted__` en
Base64 y derivacion EVP_BytesToKey con MD5. Es un formato heredado sin
autenticacion del ciphertext, no una recomendacion para nuevos protocolos.
No se cifra el payload HTTP: la compatibilidad solicitada es para valores locales.

El token se guarda en almacenamiento seguro del sistema, no en `localStorage`.
No se importan automaticamente las sesiones de Angular. En web, el plugin usa
WebCrypto y almacenamiento del navegador, requiere HTTPS o localhost y no
protege frente a XSS. No se usa un fallback en texto plano.

Android tiene permiso de Internet y una excepcion de trafico HTTP limitada a
`10.10.76.150`; las copias de seguridad estan deshabilitadas para no restaurar
datos cifrados sin sus claves del sistema. Con otro servidor HTTP, revisa esa
excepcion. Para produccion usa HTTPS: las URLs HTTP proporcionadas transmiten
credenciales y tokens sin proteccion de transporte.

Las imagenes tambien requieren acceso a la red interna. En web, el servidor debe
permitir CORS para el origen de Flutter; HTTPS no puede consumir recursos HTTP
como si fueran seguros. Para iOS/macOS, valida Keychain, permisos de red y ATS
segun el destino; no se ha habilitado trafico inseguro globalmente.

Se incluyen pruebas con HTTP y almacenamiento simulados en
`test/login_service_test.dart` y `test/widget_test.dart`.