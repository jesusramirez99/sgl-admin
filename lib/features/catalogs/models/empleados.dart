class Empleado {
  const Empleado({
    required this.idEmpleado,
    required this.nombreEmpl,
    required this.apellidoEmpl,
    required this.fkFuncionEmpl,
    required this.accesoCil,
    required this.activo,
    required this.fechaRegistro,
    required this.fechaActualizacion,
  });

  final int idEmpleado;
  final String nombreEmpl;
  final String apellidoEmpl;
  final int fkFuncionEmpl;
  final String accesoCil;
  final String activo;
  final DateTime fechaRegistro;
  final DateTime fechaActualizacion;

  Empleado copyWith({
    int? idEmpleado,
    String? nombreEmpl,
    String? apellidoEmpl,
    int? fkFuncionEmpl,
    String? accesoCil,
    String? activo,
    DateTime? fechaRegistro,
    DateTime? fechaActualizacion,
  }) => Empleado(
    idEmpleado: idEmpleado ?? this.idEmpleado,
    nombreEmpl: nombreEmpl ?? this.nombreEmpl,
    apellidoEmpl: apellidoEmpl ?? this.apellidoEmpl,
    fkFuncionEmpl: fkFuncionEmpl ?? this.fkFuncionEmpl,
    accesoCil: accesoCil ?? this.accesoCil,
    activo: activo ?? this.activo,
    fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
  );

  factory Empleado.fromJson(Map<String, dynamic> json) {
    final idEmpleado = json['id_empleado'];
    final nombreEmpl = json['nombre_empl'];
    final apellidoEmpl = json['apellido_empl'];
    final fkFuncionEmpl = json['fk_funcion_empl'];
    final accesoCil = json['acceso_cil'];
    final activo = json['activo'];
    final fechaRegistro = json['fecha_registro'];
    final fechaActualizacion = json['fecha_actualizacion'];

    if (idEmpleado is! int ||
        nombreEmpl is! String ||
        apellidoEmpl is! String ||
        fkFuncionEmpl is! int ||
        accesoCil is! String ||
        activo is! String ||
        fechaRegistro is! String ||
        fechaActualizacion is! String) {
      throw const FormatException('El registro de empleados no es valido.');
    }

    return Empleado(
      idEmpleado: idEmpleado,
      nombreEmpl: nombreEmpl,
      apellidoEmpl: apellidoEmpl,
      fkFuncionEmpl: fkFuncionEmpl,
      accesoCil: accesoCil,
      activo: activo,
      fechaRegistro: DateTime.parse(fechaRegistro),
      fechaActualizacion: DateTime.parse(fechaActualizacion),
    );
  }
}
