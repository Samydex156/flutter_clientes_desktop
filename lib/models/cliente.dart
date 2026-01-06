class Cliente {
  final int? codCliente;
  final String nombreCliente;
  final String apellidoPaternoCliente;
  final String? apellidoMaternoCliente;
  final String? telefonoCliente;
  final DateTime? fechaRegistroCliente;

  Cliente({
    this.codCliente,
    required this.nombreCliente,
    required this.apellidoPaternoCliente,
    this.apellidoMaternoCliente,
    this.telefonoCliente,
    this.fechaRegistroCliente,
  });

  factory Cliente.fromJson(Map<String, dynamic> json) {
    return Cliente(
      codCliente: json['cod_cliente'],
      nombreCliente: json['nombre_cliente'],
      apellidoPaternoCliente: json['apellido_paterno_cliente'],
      apellidoMaternoCliente: json['apellido_materno_cliente'],
      telefonoCliente: json['telefono_cliente'],
      fechaRegistroCliente: json['fecha_registro_cliente'] != null
          ? DateTime.parse(json['fecha_registro_cliente'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cod_cliente': codCliente,
      'nombre_cliente': nombreCliente,
      'apellido_paterno_cliente': apellidoPaternoCliente,
      'apellido_materno_cliente': apellidoMaternoCliente,
      'telefono_cliente': telefonoCliente,
      // fecha_registro_cliente is usually handled by DB default
    };
  }

  String get nombreCompleto =>
      '$nombreCliente $apellidoPaternoCliente ${apellidoMaternoCliente ?? ""}';
}
