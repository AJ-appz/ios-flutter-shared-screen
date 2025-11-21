import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/drawing_stroke.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add a new stroke to the canvas
  Future<void> addStroke(String canvasId, DrawingStroke stroke) async {
    try {
      await _firestore
          .collection('canvases')
          .doc(canvasId)
          .collection('strokes')
          .doc(stroke.id)
          .set(stroke.toJson());

      // Update last modified timestamp
      await _firestore.collection('canvases').doc(canvasId).set({
        'lastUpdated': FieldValue.serverTimestamp(),
        'canvasId': canvasId,
      }, SetOptions(merge: true));
    } catch (e) {
      print('Error adding stroke: $e');
      rethrow;
    }
  }

  // Listen to canvas changes in real-time
  Stream<List<DrawingStroke>> watchCanvas(String canvasId) {
    return _firestore
        .collection('canvases')
        .doc(canvasId)
        .collection('strokes')
        .orderBy('timestamp')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return DrawingStroke.fromJson(doc.data());
      }).toList();
    });
  }

  // Clear all strokes from canvas
  Future<void> clearCanvas(String canvasId) async {
    try {
      final strokes = await _firestore
          .collection('canvases')
          .doc(canvasId)
          .collection('strokes')
          .get();

      final batch = _firestore.batch();
      for (var doc in strokes.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      // Update last modified
      await _firestore.collection('canvases').doc(canvasId).update({
        'lastUpdated': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error clearing canvas: $e');
      rethrow;
    }
  }

  // Create or join a canvas
  Future<void> createCanvas(String canvasId) async {
    try {
      await _firestore.collection('canvases').doc(canvasId).set({
        'canvasId': canvasId,
        'createdAt': FieldValue.serverTimestamp(),
        'lastUpdated': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error creating canvas: $e');
      rethrow;
    }
  }

  // Check if canvas exists
  Future<bool> canvasExists(String canvasId) async {
    try {
      final doc = await _firestore.collection('canvases').doc(canvasId).get();
      return doc.exists;
    } catch (e) {
      print('Error checking canvas: $e');
      return false;
    }
  }
}
