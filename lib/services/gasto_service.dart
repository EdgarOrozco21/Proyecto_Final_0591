import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/gasto_model.dart';

/// Servicio CRUD para la colección 'gastos' en Firestore.
/// Todos los datos se filtran por id_usuario para aislamiento de datos.
class GastoService {
  final CollectionReference _collection =
      FirebaseFirestore.instance.collection('gastos');

  // ==================== CREAR ====================
  Future<void> agregarGasto(GastoModel gasto) async {
    try {
      await _collection.add(gasto.toMap());
    } catch (e) {
      throw 'Error al agregar gasto: $e';
    }
  }

  // ==================== LEER (Stream en tiempo real) ====================
  /// Obtiene todos los gastos del usuario actual, ordenados por fecha descendente.
  Stream<List<GastoModel>> obtenerGastos(String uid) {
    return _collection
        .where('id_usuario', isEqualTo: uid)
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                GastoModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // ==================== ACTUALIZAR ====================
  Future<void> actualizarGasto(GastoModel gasto) async {
    try {
      if (gasto.idGasto == null) throw 'ID de gasto no encontrado';
      await _collection.doc(gasto.idGasto).update(gasto.toMap());
    } catch (e) {
      throw 'Error al actualizar gasto: $e';
    }
  }

  // ==================== ELIMINAR ====================
  Future<void> eliminarGasto(String docId) async {
    try {
      await _collection.doc(docId).delete();
    } catch (e) {
      throw 'Error al eliminar gasto: $e';
    }
  }

  // ==================== TOTALES ====================
  /// Calcula el total de gastos del usuario en tiempo real.
  Stream<double> obtenerTotalGastos(String uid) {
    return _collection
        .where('id_usuario', isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
      double total = 0;
      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        total += (data['monto'] ?? 0).toDouble();
      }
      return total;
    });
  }
}
