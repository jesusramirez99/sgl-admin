class Cil {
  const Cil({
    required this.idCil,
    required this.descCil,
    required this.activo,
    required this.fechaRegistro,
    required this.fechaActualizacion,
    this.puestoTrabajo,
  });

  final String idCil;
  final String descCil;
  final String activo;
  final DateTime fechaRegistro;
  final DateTime fechaActualizacion;
  final String? puestoTrabajo;

  Cil copyWith({
    String? idCil,
    String? descCil,
    String? activo,
    DateTime? fechaRegistro,
    DateTime? fechaActualizacion,
    String? puestoTrabajo,
  }) => Cil(
    idCil: idCil ?? this.idCil,
    descCil: descCil ?? this.descCil,
    activo: activo ?? this.activo,
    fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
    puestoTrabajo: puestoTrabajo ?? this.puestoTrabajo,
  );

  factory Cil.fromJson(Map<String, dynamic> json) {
    final idCil = json['id_cil'];
    final descCil = json['desc_cil'];
    final activo = json['activo'];
    final fechaRegistro = json['fecha_registro'];
    final fechaActualizacion = json['fecha_actualizacion'];
    final puestoTrabajo = json['PUESTO_TRABAJO'];

    if (idCil is! String ||
        descCil is! String ||
        activo is! String ||
        fechaRegistro is! String ||
        fechaActualizacion is! String ||
        (puestoTrabajo != null && puestoTrabajo is! String)) {
      throw const FormatException('El registro de CIL no es valido.');
    }

    return Cil(
      idCil: idCil,
      descCil: descCil,
      activo: activo,
      fechaRegistro: DateTime.parse(fechaRegistro),
      fechaActualizacion: DateTime.parse(fechaActualizacion),
      puestoTrabajo: puestoTrabajo as String?,
    );
  }
}
