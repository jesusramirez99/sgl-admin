class Acciones {
  const Acciones({
    required this.idAccion,
    required this.descAccion,
    required this.activo,
    required this.fechaRegistro,
    required this.fechaActualizacion,
  });

  final int idAccion;
  final String descAccion;
  final String activo;
  final DateTime fechaRegistro;
  final DateTime fechaActualizacion;

  Acciones copyWith({
    int? idAccion,
    String? descAccion,
    String? activo,
    DateTime? fechaRegistro,
    DateTime? fechaActualizacion,
  }) => Acciones(
    idAccion: idAccion ?? this.idAccion,
    descAccion: descAccion ?? this.descAccion,
    activo: activo ?? this.activo,
    fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
  );

  factory Acciones.fromJson(Map<String, dynamic> json) {
    final idAccion = json['id_accion'];
    final descAccion = json['desc_accion'];
    final activo = json['activo'];
    final fechaRegistro = json['fecha_registro'];
    final fechaActualizacion = json['fecha_actualizacion'];

    if (idAccion is! int ||
        descAccion is! String ||
        activo is! String ||
        fechaRegistro is! String ||
        fechaActualizacion is! String) {
      throw const FormatException('El registro de acciones no es valido.');
    }

    return Acciones(
      idAccion: idAccion,
      descAccion: descAccion,
      activo: activo,
      fechaRegistro: DateTime.parse(fechaRegistro),
      fechaActualizacion: DateTime.parse(fechaActualizacion),
    );
  }
}
