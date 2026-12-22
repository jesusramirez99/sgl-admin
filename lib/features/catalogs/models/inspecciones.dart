class Inspecciones {
  const Inspecciones({
    required this.idTipoInspeccion,
    required this.tipoInspeccion,
    required this.descTipoInspeccion,
    required this.tiempoMeta,
    required this.activo,
    required this.fechaRegistro,
    required this.fechaActualizacion,
  });

  final int idTipoInspeccion;
  final String tipoInspeccion;
  final String descTipoInspeccion;
  final int tiempoMeta;
  final String activo;
  final DateTime fechaRegistro;
  final DateTime fechaActualizacion;

  Inspecciones copyWith({
    int? idTipoInspeccion,
    String? tipoInspeccion,
    String? descTipoInspeccion,
    int? tiempoMeta,
    String? activo,
    DateTime? fechaRegistro,
    DateTime? fechaActualizacion,
  }) => Inspecciones(
    idTipoInspeccion: idTipoInspeccion ?? this.idTipoInspeccion,
    tipoInspeccion: tipoInspeccion ?? this.tipoInspeccion,
    descTipoInspeccion: descTipoInspeccion ?? this.descTipoInspeccion,
    tiempoMeta: tiempoMeta ?? this.tiempoMeta,
    activo: activo ?? this.activo,
    fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
  );

  factory Inspecciones.fromJson(Map<String, dynamic> json) {
    final idTipoInspeccion = json['id_tipo_inspeccion'];
    final tipoInspeccion = json['tipo_inspeccion'];
    final descTipoInspeccion = json['desc_tipo_inspeccion'];
    final tiempoMeta = json['tiempo_meta'];
    final activo = json['activo'];
    final fechaRegistro = json['fecha_registro'];
    final fechaActualizacion = json['fecha_actualizacion'];

    if (idTipoInspeccion is! int ||
        tipoInspeccion is! String ||
        descTipoInspeccion is! String ||
        tiempoMeta is! int ||
        activo is! String ||
        fechaRegistro is! String ||
        fechaActualizacion is! String) {
      throw const FormatException('El registro de inspecciones no es valido.');
    }

    return Inspecciones(
      idTipoInspeccion: idTipoInspeccion,
      tipoInspeccion: tipoInspeccion,
      descTipoInspeccion: descTipoInspeccion,
      tiempoMeta: tiempoMeta,
      activo: activo,
      fechaRegistro: DateTime.parse(fechaRegistro),
      fechaActualizacion: DateTime.parse(fechaActualizacion),
    );
  }
}

class InspeccionDraft {
  const InspeccionDraft({
    required this.tipoInspeccion,
    required this.descTipoInspeccion,
    required this.tiempoMeta,
  });

  final String tipoInspeccion;
  final String descTipoInspeccion;
  final int tiempoMeta;
}
