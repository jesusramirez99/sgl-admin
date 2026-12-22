class Locomotora {
  const Locomotora({
    required this.idLoco,
    required this.descLoco,
    required this.fkMantenedor,
    required this.activo,
    required this.fechaRegistro,
    required this.fechaActualizacion,
  });

  final int idLoco;
  final String descLoco;
  final int fkMantenedor;
  final String activo;
  final DateTime fechaRegistro;
  final DateTime fechaActualizacion;

  Locomotora copyWith({
    int? idLoco,
    String? descLoco,
    int? fkMantenedor,
    String? activo,
    DateTime? fechaRegistro,
    DateTime? fechaActualizacion,
  }) => Locomotora(
    idLoco: idLoco ?? this.idLoco,
    descLoco: descLoco ?? this.descLoco,
    fkMantenedor: fkMantenedor ?? this.fkMantenedor,
    activo: activo ?? this.activo,
    fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
  );

  factory Locomotora.fromJson(Map<String, dynamic> json) {
    final idLoco = json['id_loco'];
    final descLoco = json['desc_loco'];
    final fkMantenedor = json['fk_mantenedor'];
    final activo = json['activo'];
    final fechaRegistro = json['fecha_registro'];
    final fechaActualizacion = json['fecha_actualizacion'];

    if (idLoco is! int ||
        descLoco is! String ||
        fkMantenedor is! int ||
        activo is! String ||
        fechaRegistro is! String ||
        fechaActualizacion is! String) {
      throw const FormatException('El registro de locomotora no es valido.');
    }

    return Locomotora(
      idLoco: idLoco,
      descLoco: descLoco,
      fkMantenedor: fkMantenedor,
      activo: activo,
      fechaRegistro: DateTime.parse(fechaRegistro),
      fechaActualizacion: DateTime.parse(fechaActualizacion),
    );
  }
}
