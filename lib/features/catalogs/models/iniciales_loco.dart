class InicialesLoco {
  const InicialesLoco({
    required this.idInicialLoco,
    required this.descInicialLoco,
    required this.activo,
    required this.fechaRegistro,
    required this.fechaActualizacion,
  });

  final int idInicialLoco;
  final String descInicialLoco;
  final String activo;
  final DateTime fechaRegistro;
  final DateTime fechaActualizacion;

  InicialesLoco copyWith({
    int? idInicialLoco,
    String? descInicialLoco,
    String? activo,
    DateTime? fechaRegistro,
    DateTime? fechaActualizacion,
  }) => InicialesLoco(
    idInicialLoco: idInicialLoco ?? this.idInicialLoco,
    descInicialLoco: descInicialLoco ?? this.descInicialLoco,
    activo: activo ?? this.activo,
    fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
  );

  factory InicialesLoco.fromJson(Map<String, dynamic> json) {
    final idInicialLoco = json['id_inicial_loco'];
    final descInicialLoco = json['desc_inicial_loco'];
    final activo = json['activo'];
    final fechaRegistro = json['fecha_registro'];
    final fechaActualizacion = json['fecha_actualizacion'];

    if (idInicialLoco is! int ||
        descInicialLoco is! String ||
        activo is! String ||
        fechaRegistro is! String ||
        fechaActualizacion is! String) {
      throw const FormatException(
        'El registro de iniciales de locomotora no es valido.',
      );
    }

    return InicialesLoco(
      idInicialLoco: idInicialLoco,
      descInicialLoco: descInicialLoco,
      activo: activo,
      fechaRegistro: DateTime.parse(fechaRegistro),
      fechaActualizacion: DateTime.parse(fechaActualizacion),
    );
  }
}
