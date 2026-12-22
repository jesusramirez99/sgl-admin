class Entregas {
  const Entregas({
    required this.idTipoEntrega,
    required this.descTipoEntrega,
    required this.activo,
    required this.fechaRegistro,
    required this.fechaActualizacion,
  });

  final int idTipoEntrega;
  final String descTipoEntrega;
  final String activo;
  final DateTime fechaRegistro;
  final DateTime fechaActualizacion;

  Entregas copyWith({
    int? idTipoEntrega,
    String? descTipoEntrega,
    String? activo,
    DateTime? fechaRegistro,
    DateTime? fechaActualizacion,
  }) => Entregas(
    idTipoEntrega: idTipoEntrega ?? this.idTipoEntrega,
    descTipoEntrega: descTipoEntrega ?? this.descTipoEntrega,
    activo: activo ?? this.activo,
    fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
  );

  factory Entregas.fromJson(Map<String, dynamic> json) {
    final idTipoEntrega = json['id_tipo_entrega'];
    final descTipoEntrega = json['desc_tipo_entrega'];
    final activo = json['activo'];
    final fechaRegistro = json['fecha_registro'];
    final fechaActualizacion = json['fecha_actualizacion'];

    if (idTipoEntrega is! int ||
        descTipoEntrega is! String ||
        activo is! String ||
        fechaRegistro is! String ||
        fechaActualizacion is! String) {
      throw const FormatException('El registro de entregas no es valido.');
    }

    return Entregas(
      idTipoEntrega: idTipoEntrega,
      descTipoEntrega: descTipoEntrega,
      activo: activo,
      fechaRegistro: DateTime.parse(fechaRegistro),
      fechaActualizacion: DateTime.parse(fechaActualizacion),
    );
  }
}
