import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ingreso_model.dart';

/// Servicio CRUD para la colección 'ingresos' en Firestore.
/// Todos los datos se filtran por id_usuario para aislamiento de datos.
class IngresoService {
  final CollectionReference _collection =
      FirebaseFirestore.instance.collection('ingresos');

  // ==================== CREAR ====================
  Future<void> agregarIngreso(IngresoModel ingreso) async {
    try {
      await _collection.add(ingreso.toMap());
    } catch (e) {
      throw 'Error al agregar ingreso: $e';
    }
  }

  // ==================== LEER (Stream en tiempo real) ====================
  /// Obtiene todos los ingresos del usuario actual, ordenados por fecha descendente.
  Stream<List<IngresoModel>> obtenerIngresos(String uid) {
    return _collection
        .where('id_usuario', isEqualTo: uid)
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                IngresoModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // ==================== ACTUALIZAR ====================
  Future<void> actualizarIngreso(IngresoModel ingreso) async {
    try {
      if (ingreso.idIngreso == null) throw 'ID de ingreso no encontrado';
      await _collection.doc(ingreso.idIngreso).update(ingreso.toMap());
    } catch (e) {
      throw 'Error al actualizar ingreso: $e';
    }
  }

  // ==================== ELIMINAR ====================
  Future<void> eliminarIngreso(String docId) async {
    try {
      await _collection.doc(docId).delete();
    } catch (e) {
      throw 'Error al eliminar ingreso: $e';
    }
  }

  // ==================== TOTALES ====================
  /// Calcula el total de ingresos del usuario en tiempo real.
  Stream<double> obtenerTotalIngresos(String uid) {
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
