import '../models/user.dart';

class UsersRepository {
  final List<User> _users = [
    const User(
      id: 1,
      name: 'Ada Lovelace',
      email: 'ada@example.com',
    ),
    const User(
      id: 2,
      name: 'Alan Turing',
      email: 'alan@example.com',
    ),
  ];

  int _nextId = 3;

  // Obtener todos los usuarios.
  List<User> findAll() {
    return List.unmodifiable(_users);
  }

  // Buscar un usuario por identificador.
  User? findById(int id) {
    for (final user in _users) {
      if (user.id == id) {
        return user;
      }
    }

    return null;
  }

  // Crear un usuario.
  User create({
    required String name,
    required String email,
  }) {
    final user = User(
      id: _nextId++,
      name: name,
      email: email,
    );

    _users.add(user);

    return user;
  }
}