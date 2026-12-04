import '../models/user.dart';
import '../repositories/users_repository.dart';

class UsersService {
  final UsersRepository _repository;

  UsersService(this._repository);

  // Obtener todos los usuarios.
  List<User> getAllUsers() {
    return _repository.findAll();
  }

  // Obtener un usuario.
  User? getUserById(int id) {
    return _repository.findById(id);
  }

  // Crear un usuario.
  User createUser({
    required String name,
    required String email,
  }) {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (cleanName.isEmpty) {
      throw ArgumentError('El nombre es obligatorio.');
    }

    if (cleanEmail.isEmpty) {
      throw ArgumentError('El correo es obligatorio.');
    }

    final emailPattern =
        RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailPattern.hasMatch(cleanEmail)) {
      throw ArgumentError('El correo electrónico no es válido.');
    }

    return _repository.create(
      name: cleanName,
      email: cleanEmail,
    );
  }
}