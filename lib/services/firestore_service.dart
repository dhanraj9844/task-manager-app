import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  CollectionReference get _ref => _db.collection('tasks');

  // ADD task
  Future<void> addTask(TaskModel task) async {
    final map = task.toMap();
    map['createdAt'] = FieldValue.serverTimestamp();
    await _ref.add(map);
  }

  // UPDATE task
  Future<void> updateTask(TaskModel task) async {
    await _ref.doc(task.id).update(task.toMap());
  }

  // DELETE task
  Future<void> deleteTask(String taskId) async {
    await _ref.doc(taskId).delete();
  }

  // TOGGLE complete/incomplete
  Future<void> toggleComplete(String taskId, bool current) async {
    await _ref.doc(taskId).update({'isCompleted': !current});
  }

  // GET all tasks for current user (real-time stream)
  Stream<List<TaskModel>> getTasks(String userId) {
    return _ref
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map(
                (doc) => TaskModel.fromMap(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ),
              )
              .toList(),
        );
  }
}
