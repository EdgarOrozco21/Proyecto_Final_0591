import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo de ingreso que representa un documento en la colección 'ingresos'.
class IngresoModel {
  final String? idIngreso;
  final String idUsuario;
  final String fuente;
  final double monto;
  final DateTime fecha;

  IngresoModel({
    this.idIngreso,
    required this.idUsuario,
    required this.fuente,
    required this.monto,
    required this.fecha,
  });

  /// Crear instancia desde un mapa de Firestore.
  factory IngresoModel.fromMap(Map<String, dynamic> map, String docId) {
    return IngresoModel(
      idIngreso: docId,
      idUsuario: map['id_usuario'] ?? '',
      fuente: map['fuente'] ?? '',
      monto: (map['monto'] ?? 0).toDouble(),
      fecha: map['fecha'] != null
          ? (map['fecha'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  /// Convertir a mapa para guardar en Firestore.
  Map<String, dynamic> toMap() {
    return {
      'id_usuario': idUsuario,
      'fuente': fuente.trim(),
      'monto': monto,
      'fecha': Timestamp.fromDate(fecha),
    };
  }
}
