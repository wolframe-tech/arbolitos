import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  static final _db = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  /// Guarda un árbol nuevo o actualiza uno existente
  static Future<void> saveTree({
    required String name,
    required String model,
    required double lat,
    required double lng,
    String? treeId,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('Usuario no autenticado');

    final data = {
      'uid': uid,
      'name': name,
      'model': model,
      'lat': lat,
      'lng': lng,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (treeId != null) {
      // Edición de árbol existente
      await _db.collection('trees').doc(treeId).update(data);
    } else {
      // Creación de árbol nuevo
      await _db.collection('trees').add(data);
    }
  }

  /// Obtiene todos los árboles del usuario autenticado
  static Stream<QuerySnapshot<Map<String, dynamic>>> getUserTrees() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw Exception('Usuario no autenticado');
    }

    return _db
        .collection('trees')
        .where('uid', isEqualTo: uid)
        .orderBy('updatedAt', descending: true)
        .snapshots();
  }

  /// Elimina un árbol por ID
  static Future<void> deleteTree(String id) async {
    await _db.collection('trees').doc(id).delete();
  }

  /// Obtiene todos los árboles del mapa (para "Explorar")
  static Stream<QuerySnapshot<Map<String, dynamic>>> getAllTrees() {
    return _db.collection('trees').snapshots();
  }
}
