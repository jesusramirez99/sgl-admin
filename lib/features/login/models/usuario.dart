class Usuario {
  const Usuario({
    required this.employeeNumber,
    required this.password,
    required this.givenName,
    required this.lastName,
    required this.function,
    required this.access,
    required this.status,
    required this.recordDate,
    required this.updateDate,
  });

  final int employeeNumber;
  final String password;
  final String givenName;
  final String lastName;
  final int function;
  final String access;
  final bool status;
  final String recordDate;
  final String updateDate;

  Usuario copyWith({
    int? employeeNumber,
    String? password,
    String? givenName,
    String? lastName,
    int? function,
    String? access,
    bool? status,
    String? recordDate,
    String? updateDate,
  }) => Usuario(
    employeeNumber: employeeNumber ?? this.employeeNumber,
    password: password ?? this.password,
    givenName: givenName ?? this.givenName,
    lastName: lastName ?? this.lastName,
    function: function ?? this.function,
    access: access ?? this.access,
    status: status ?? this.status,
    recordDate: recordDate ?? this.recordDate,
    updateDate: updateDate ?? this.updateDate,
  );

  factory Usuario.fromJson(Map<String, dynamic> json) {
    final employeeNumber = json['EmployeeNumber'];
    final password = json['Password'];
    final givenName = json['GivenName'];
    final lastName = json['LastName'];
    final function = json['Function'];
    final access = json['Access'];
    final status = json['Status'];
    final recordDate = json['RecordDate'];
    final updateDate = json['UpdateDate'];

    if (employeeNumber is! int ||
        password is! String ||
        givenName is! String ||
        lastName is! String ||
        function is! int ||
        access is! String ||
        status is! bool ||
        recordDate is! String ||
        updateDate is! String) {
      throw const FormatException('El registro de usuario no es valido.');
    }

    return Usuario(
      employeeNumber: employeeNumber,
      password: password,
      givenName: givenName,
      lastName: lastName,
      function: function,
      access: access,
      status: status,
      recordDate: recordDate,
      updateDate: updateDate,
    );
  }

  Map<String, dynamic> toJson() => {
    'EmployeeNumber': employeeNumber,
    'Password': password,
    'GivenName': givenName,
    'LastName': lastName,
    'Function': function,
    'Access': access,
    'Status': status,
    'RecordDate': recordDate,
    'UpdateDate': updateDate,
  };
}
