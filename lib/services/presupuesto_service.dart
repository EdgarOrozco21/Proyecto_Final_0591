import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/presupuesto_model.dart';

/// Servicio CRUD para la colección 'presupuestos' en Firestore.
/// Todos los datos se filtran por id_usuario para aislamiento de datos.
class PresupuestoService {
  final CollectionReference _collection =
      FirebaseFirestore.instance.collection('presupuestos');

  // ==================== CREAR ====================
  Future<void> agregarPresupuesto(PresupuestoModel presupuesto) async {
    try {
      await _collection.add(presupuesto.toMap());
    } catch (e) {
      throw 'Error al agregar presupuesto: $e';
    }
  }

  // ==================== LEER (Stream en tiempo real) ====================
  /// Obtiene todos los presupuestos del usuario actual, ordenados por fecha descendente.
  Stream<List<PresupuestoModel>> obtenerPresupuestos(String uid) {
    return _collection
        .where('id_usuario', isEqualTo: uid)
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PresupuestoModel.fromMap(
                doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // ==================== ACTUALIZAR ====================
  Future<void> actualizarPresupuesto(PresupuestoModel presupuesto) async {
    try {
      if (presupuesto.idPresupuesto == null) {
        throw 'ID de presupuesto no encontrado';
      }
      await _collection
          .doc(presupuesto.idPresupuesto)
          .update(presupuesto.toMap());
    } catch (e) {
      throw 'Error al actualizar presupuesto: $e';
    }
  }

  // ==================== ELIMINAR ====================
  Future<void> eliminarPresupuesto(String docId) async {
    try {
      await _collection.doc(docId).delete();
    } catch (e) {
      throw 'Error al eliminar presupuesto: $e';
    }
  }

  // ==================== OBTENER LÍMITE ACTUAL ====================
  /// Obtiene el presupuesto más reciente del usuario.
  Stream<PresupuestoModel?> obtenerPresupuestoActual(String uid) {
    return _collection
        .where('id_usuario', isEqualTo: uid)
        .orderBy('fecha', descending: true)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;
      final doc = snapshot.docs.first;
      return PresupuestoModel.fromMap(
          doc.data() as Map<String, dynamic>, doc.id);
    });
  }
}
