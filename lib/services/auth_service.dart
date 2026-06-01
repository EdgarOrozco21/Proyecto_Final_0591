import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/usuario_model.dart';

/// Servicio de autenticación con Firebase Auth + perfil en Firestore.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== GETTERS ====================

  /// Obtener el usuario actual de Firebase Auth.
  User? get currentUser => _auth.currentUser;

  /// UID del usuario actual (null si no hay sesión).
  String? get currentUid => _auth.currentUser?.uid;

  /// Stream del estado de autenticación.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ==================== REGISTRO ====================
  Future<User?> register({
    required String nombre,
    required String email,
    required String password,
  }) async {
    try {
      // Crear usuario en Firebase Auth
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      User? user = userCredential.user;

      // Guardar perfil del usuario en Firestore con esquema correcto
      if (user != null) {
        final usuario = UsuarioModel(
          idUsuario: user.uid,
          nombre: nombre.trim(),
          correo: email.trim(),
        );
        await _firestore
            .collection('usuarios')
            .doc(user.uid)
            .set(usuario.toMap());
      }

      return user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Ocurrió un error inesperado: $e';
    }
  }

  // ==================== LOGIN ====================
  Future<User?> login({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Ocurrió un error inesperado: $e';
    }
  }

  // ==================== LOGOUT ====================
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw 'Error al cerrar sesión: $e';
    }
  }

  // ==================== PERFIL ====================

  /// Obtener el perfil del usuario actual desde Firestore.
  Future<UsuarioModel?> getUserProfile() async {
    try {
      final uid = currentUid;
      if (uid == null) return null;

      final doc = await _firestore.collection('usuarios').doc(uid).get();
      if (!doc.exists || doc.data() == null) return null;

      return UsuarioModel.fromMap(doc.data()!, doc.id);
    } catch (e) {
      throw 'Error al obtener perfil: $e';
    }
  }

  /// Actualizar el nombre del usuario en Firestore.
  Future<void> updateUserName(String nuevoNombre) async {
    try {
      final uid = currentUid;
      if (uid == null) throw 'No hay sesión activa';

      await _firestore.collection('usuarios').doc(uid).update({
        'nombre': nuevoNombre.trim(),
      });
    } catch (e) {
      throw 'Error al actualizar perfil: $e';
    }
  }

  /// Cambiar la contraseña del usuario actual.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw 'No hay usuario autenticado';

      final email = user.email;
      if (email == null) throw 'Correo electrónico no disponible';

      AuthCredential credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Error al cambiar contraseña: $e';
    }
  }

  // ==================== MANEJO DE ERRORES ====================
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'La contraseña es muy débil. Usa al menos 6 caracteres.';
      case 'email-already-in-use':
        return 'Este correo electrónico ya está registrado.';
      case 'invalid-email':
        return 'El correo electrónico no es válido.';
      case 'user-not-found':
        return 'No existe una cuenta con este correo electrónico.';
      case 'wrong-password':
        return 'La contraseña es incorrecta.';
      case 'invalid-credential':
        return 'Credenciales inválidas. Verifica tu correo y contraseña.';
      case 'user-disabled':
        return 'Esta cuenta ha sido deshabilitada.';
      case 'too-many-requests':
        return 'Demasiados intentos. Intenta de nuevo más tarde.';
      case 'operation-not-allowed':
        return 'Operación no permitida. Contacta al administrador.';
      default:
        return 'Error de autenticación: ${e.message}';
    }
  }
}
