import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo de gasto que representa un documento en la colección 'gastos'.
class GastoModel {
  final String? idGasto;
  final String idUsuario;
  final String concepto;
  final double monto;
  final DateTime fecha;

  GastoModel({
    this.idGasto,
    required this.idUsuario,
    required this.concepto,
    required this.monto,
    required this.fecha,
  });

  /// Crear instancia desde un mapa de Firestore.
  factory GastoModel.fromMap(Map<String, dynamic> map, String docId) {
    return GastoModel(
      idGasto: docId,
      idUsuario: map['id_usuario'] ?? '',
      concepto: map['concepto'] ?? '',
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
      'concepto': concepto.trim(),
      'monto': monto,
      'fecha': Timestamp.fromDate(fecha),
    };
  }
}
