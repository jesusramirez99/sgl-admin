class Mantenedor {
  const Mantenedor({
    required this.idMantenedor,
    required this.descMantenedor,
    required this.activo,
    required this.fechaRegistro,
    required this.fechaActualizacion,
  });

  final int idMantenedor;
  final String descMantenedor;
  final String activo;
  final DateTime fechaRegistro;
  final DateTime fechaActualizacion;

  Mantenedor copyWith({
    int? idMantenedor,
    String? descMantenedor,
    String? activo,
    DateTime? fechaRegistro,
    DateTime? fechaActualizacion,
  }) => Mantenedor(
    idMantenedor: idMantenedor ?? this.idMantenedor,
    descMantenedor: descMantenedor ?? this.descMantenedor,
    activo: activo ?? this.activo,
    fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
  );

  factory Mantenedor.fromJson(Map<String, dynamic> json) {
    final idMantenedor = json['id_mantenedor'];
    final descMantenedor = json['desc_mantenedor'];
    final activo = json['activo'];
    final fechaRegistro = json['fecha_registro'];
    final fechaActualizacion = json['fecha_actualizacion'];

    if (idMantenedor is! int ||
        descMantenedor is! String ||
        activo is! String ||
        fechaRegistro is! String ||
        fechaActualizacion is! String) {
      throw const FormatException('El registro de mantenedor no es valido.');
    }

    return Mantenedor(
      idMantenedor: idMantenedor,
      descMantenedor: descMantenedor,
      activo: activo,
      fechaRegistro: DateTime.parse(fechaRegistro),
      fechaActualizacion: DateTime.parse(fechaActualizacion),
    );
  }
}
