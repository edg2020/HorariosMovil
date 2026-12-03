class LocalUser {
  final int id;
  final String username;
  final String password;
  final String role;
  final String dni;
  final String nombre;
  final String apellidos;
  final String email;
  final String centro;
  final bool status;
  final bool activo;

  const LocalUser({
    required this.id,
    required this.username,
    required this.password,
    required this.role,
    required this.dni,
    required this.nombre,
    required this.apellidos,
    required this.email,
    required this.centro,
    this.status = true,
    this.activo = true,
  });
}

class LocalSolicitud {
  final int id;
  final String username;
  final DateTime fechaSolicitud;
  final List<DateTime> fechas;
  final String estado;
  final String motivo;

  const LocalSolicitud({
    required this.id,
    required this.username,
    required this.fechaSolicitud,
    required this.fechas,
    required this.estado,
    required this.motivo,
  });
}

class LocalBackend {
  LocalBackend._() {
    _seed();
  }

  static final LocalBackend instance = LocalBackend._();

  final List<LocalUser> _users = [];
  final List<LocalSolicitud> _solicitudes = [];
  LocalUser? currentUser;

  int _nextUserId = 1;
  int _nextSolicitudId = 1;

  void _seed() {
    _users.add(
      LocalUser(
        id: _nextUserId++,
        username: 'profesor',
        password: 'profesor123',
        role: 'profesor',
        dni: '123456789B',
        nombre: 'Profesor Nombre',
        apellidos: 'Profesor Apellidos',
        email: 'profesor@profesor.com',
        centro: 'IES MARCOS ZARAGOZA',
      ),
    );
  }

  Map<String, dynamic> login(String username, String password) {
    final cleanUser = username.trim();
    if (cleanUser.isEmpty || password.trim().isEmpty) {
      return {'ok': false, 'message': 'Falta el usuario o la contraseña'};
    }

    LocalUser? found;
    for (final u in _users) {
      if (u.username == cleanUser) {
        found = u;
        break;
      }
    }

    if (found == null) {
      return {'ok': false, 'message': 'El usuario no existe'};
    }

    if (found.password != password || !found.status) {
      return {'ok': false, 'message': 'Credenciales incorrectas'};
    }

    currentUser = found;
    return {'ok': true, 'message': 'Inicio de sesión correcto', 'user': found};
  }

  Map<String, dynamic> register(String username, String password) {
    final cleanUser = username.trim();
    if (cleanUser.isEmpty || password.trim().isEmpty) {
      return {'ok': false, 'message': 'Falta el usuario o la contraseña'};
    }

    if (_users.any((u) => u.username == cleanUser)) {
      return {'ok': false, 'message': 'El usuario ya existe'};
    }

    _users.add(
      LocalUser(
        id: _nextUserId++,
        username: cleanUser,
        password: password,
        role: 'profesor',
        dni: '',
        nombre: cleanUser,
        apellidos: '',
        email: '',
        centro: 'IES MARCOS ZARAGOZA',
      ),
    );

    return {'ok': true, 'message': 'Usuario registrado correctamente'};
  }

  void logout() {
    currentUser = null;
  }

  LocalUser? getPerfil() => currentUser;

  Map<String, dynamic> crearSolicitud({
    required List<DateTime> fechas,
    required String motivo,
  }) {
    final user = currentUser;
    if (user == null) {
      return {'ok': false, 'message': 'No autenticado'};
    }

    final sorted = List<DateTime>.from(fechas)..sort((a, b) => a.compareTo(b));
    final solicitud = LocalSolicitud(
      id: _nextSolicitudId++,
      username: user.username,
      fechaSolicitud: DateTime.now(),
      fechas: sorted,
      estado: 'pendiente',
      motivo: motivo,
    );

    _solicitudes.add(solicitud);
    return {'ok': true, 'message': 'Solicitud creada correctamente', 'solicitud': solicitud};
  }

  List<LocalSolicitud> misSolicitudes() {
    final user = currentUser;
    if (user == null) return [];
    return _solicitudes.where((s) => s.username == user.username).toList();
  }
}