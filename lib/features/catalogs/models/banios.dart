class Banio {
  const Banio({
    required this.idBanio,
    required this.descBanio,
    required this.activo,
    required this.fechaRegistro,
    required this.fechaActualizacion,
  });

  final int idBanio;
  final String descBanio;
  final String activo;
  final DateTime fechaRegistro;
  final DateTime fechaActualizacion;

  Banio copyWith({
    int? idBanio,
    String? descBanio,
    String? activo,
    DateTime? fechaRegistro,
    DateTime? fechaActualizacion,
  }) => Banio(
    idBanio: idBanio ?? this.idBanio,
    descBanio: descBanio ?? this.descBanio,
    activo: activo ?? this.activo,
    fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
  );

  factory Banio.fromJson(Map<String, dynamic> json) {
    final idBanio = json['id_banio'];
    final descBanio = json['desc_banio'];
    final activo = json['activo'];
    final fechaRegistro = json['fecha_registro'];
    final fechaActualizacion = json['fecha_actualizacion'];

    if (idBanio is! int ||
        descBanio is! String ||
        activo is! String ||
        fechaRegistro is! String ||
        fechaActualizacion is! String) {
      throw const FormatException('El registro de banios no es valido.');
    }

    return Banio(
      idBanio: idBanio,
      descBanio: descBanio,
      activo: activo,
      fechaRegistro: DateTime.parse(fechaRegistro),
      fechaActualizacion: DateTime.parse(fechaActualizacion),
    );
  }
}
