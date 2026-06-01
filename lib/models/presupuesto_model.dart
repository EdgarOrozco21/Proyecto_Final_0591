import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo de presupuesto que representa un documento en la colección 'presupuestos'.
class PresupuestoModel {
  final String? idPresupuesto;
  final String idUsuario;
  final double limite;
  final DateTime fecha;

  PresupuestoModel({
    this.idPresupuesto,
    required this.idUsuario,
    required this.limite,
    required this.fecha,
  });

  /// Crear instancia desde un mapa de Firestore.
  factory PresupuestoModel.fromMap(Map<String, dynamic> map, String docId) {
    return PresupuestoModel(
      idPresupuesto: docId,
      idUsuario: map['id_usuario'] ?? '',
      limite: (map['limite'] ?? 0).toDouble(),
      fecha: map['fecha'] != null
          ? (map['fecha'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  /// Convertir a mapa para guardar en Firestore.
  Map<String, dynamic> toMap() {
    return {
      'id_usuario': idUsuario,
      'limite': limite,
      'fecha': Timestamp.fromDate(fecha),
    };
  }
}
