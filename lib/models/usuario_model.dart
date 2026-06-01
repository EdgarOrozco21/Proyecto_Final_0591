import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo de usuario que representa un documento en la colección 'usuarios'.
class UsuarioModel {
  final String idUsuario;
  final String nombre;
  final String correo;
  final DateTime? fechaRegistro;

  UsuarioModel({
    required this.idUsuario,
    required this.nombre,
    required this.correo,
    this.fechaRegistro,
  });

  /// Crear instancia desde un mapa de Firestore.
  factory UsuarioModel.fromMap(Map<String, dynamic> map, String docId) {
    return UsuarioModel(
      idUsuario: docId,
      nombre: map['nombre'] ?? '',
      correo: map['correo'] ?? '',
      fechaRegistro: map['fecha_registro'] != null
          ? (map['fecha_registro'] as Timestamp).toDate()
          : null,
    );
  }

  /// Convertir a mapa para guardar en Firestore.
  Map<String, dynamic> toMap() {
    return {
      'id_usuario': idUsuario,
      'nombre': nombre,
      'correo': correo,
      'fecha_registro': FieldValue.serverTimestamp(),
    };
  }
}
