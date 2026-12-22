class Funcione {
  const Funcione({
    required this.idFuncion,
    required this.descFuncion,
    required this.fechaRegistro,
    required this.fechaActualizacion,
  });

  final int idFuncion;
  final String descFuncion;
  final DateTime fechaRegistro;
  final DateTime fechaActualizacion;

  Funcione copyWith({
    int? idFuncion,
    String? descFuncion,
    DateTime? fechaRegistro,
    DateTime? fechaActualizacion,
  }) => Funcione(
    idFuncion: idFuncion ?? this.idFuncion,
    descFuncion: descFuncion ?? this.descFuncion,
    fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
  );

  factory Funcione.fromJson(Map<String, dynamic> json) {
    final idFuncion = json['id_funcion'];
    final descFuncion = json['desc_funcion'];
    final fechaRegistro = json['fecha_registro'];
    final fechaActualizacion = json['fecha_actualizacion'];

    if (idFuncion is! int ||
        descFuncion is! String ||
        fechaRegistro is! String ||
        fechaActualizacion is! String) {
      throw const FormatException('El registro de funcion no es valido.');
    }

    return Funcione(
      idFuncion: idFuncion,
      descFuncion: descFuncion,
      fechaRegistro: DateTime.parse(fechaRegistro),
      fechaActualizacion: DateTime.parse(fechaActualizacion),
    );
  }
}
