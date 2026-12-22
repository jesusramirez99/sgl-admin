class Empleado {
  const Empleado({required this.funcion, required this.accesoCil});

  final String funcion;
  final String accesoCil;

  factory Empleado.fromJson(Map<String, dynamic> json) {
    final funcion = json['Function'];
    if ((funcion is! String && funcion is! num) ||
        funcion.toString().trim().isEmpty) {
      throw const FormatException('El perfil no contiene una Function valida.');
    }
    final accesoCil = json['Access'];
    if (accesoCil is! String || accesoCil.trim().isEmpty) {
      throw const FormatException('El perfil no contiene un Access valido.');
    }
    return Empleado(funcion: funcion.toString(), accesoCil: accesoCil.trim());
  }
}
