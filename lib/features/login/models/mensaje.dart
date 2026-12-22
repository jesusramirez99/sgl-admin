class Mensaje {
  const Mensaje({required this.message});

  final String message;

  Mensaje copyWith({String? message}) =>
      Mensaje(message: message ?? this.message);

  factory Mensaje.fromJson(Map<String, dynamic> json) {
    final message = json['Message'];
    if (message is! String) {
      throw const FormatException('El mensaje no es valido.');
    }
    return Mensaje(message: message);
  }

  Map<String, dynamic> toJson() => {'Message': message};
}
