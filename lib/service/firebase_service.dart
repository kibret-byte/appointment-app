import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/task_model.dart';
import '../config/constants.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user
  static User? get currentUser => _auth.currentUser;

  // Authentication
  static Future<UserCredential?> signInWithEmailAndPassword(
      String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  static Future<UserCredential?> createUserWithEmailAndPassword(
      String email, String password) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  static Future<void> signOut() async {
    await _auth.signOut();
  }

  // Task Operations
  static Future<String> createTask(TaskModel task) async {
    try {
      // Check for conflicts before creating
      final hasConflict = await checkTimeConflict(
        task.startTime,
        task.endTime,
        excludeTaskId: null,
      );

      if (hasConflict) {
        throw Exception('Time conflict detected. Please choose a different time.');
      }

      final docRef = await _firestore
          .collection(AppConstants.tasksCollection)
          .add(task.toFirestore());
      
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create task: $e');
    }
  }

  static Future<void> updateTask(TaskModel task) async {
    try {
      // Check for conflicts before updating
      final hasConflict = await checkTimeConflict(
        task.startTime,
        task.endTime,
        excludeTaskId: task.id,
      );

      if (hasConflict) {
        throw Exception('Time conflict detected. Please choose a different time.');
      }

      await _firestore
          .collection(AppConstants.tasksCollection)
          .doc(task.id)
          .update(task.toFirestore());
    } catch (e) {
      throw Exception('Failed to update task: $e');
    }
  }

  static Future<void> deleteTask(String taskId) async {
    try {
      await _firestore
          .collection(AppConstants.tasksCollection)
          .doc(taskId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete task: $e');
    }
  }

  static Future<TaskModel?> getTask(String taskId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.tasksCollection)
          .doc(taskId)
          .get();
      
      if (doc.exists) {
        return TaskModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get task: $e');
    }
  }

  static Stream<List<TaskModel>> getUserTasks() {
    final userId = currentUser?.uid;
    if (userId == null) return Stream.value([]);

    return _firestore
        .collection(AppConstants.tasksCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('startTime')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TaskModel.fromFirestore(doc))
            .toList());
  }

  static Stream<List<TaskModel>> getTasksForDate(DateTime date) {
    final userId = currentUser?.uid;
    if (userId == null) return Stream.value([]);

    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    return _firestore
        .collection(AppConstants.tasksCollection)
        .where('userId', isEqualTo: userId)
        .where('startTime', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('startTime', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
        .orderBy('startTime')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TaskModel.fromFirestore(doc))
            .toList());
  }

  static Future<List<TaskModel>> getTasksForWeek(DateTime startOfWeek) async {
    final userId = currentUser?.uid;
    if (userId == null) return [];

    final endOfWeek = startOfWeek.add(const Duration(days: 7));

    try {
      final snapshot = await _firestore
          .collection(AppConstants.tasksCollection)
          .where('userId', isEqualTo: userId)
          .where('startTime', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfWeek))
          .where('startTime', isLessThan: Timestamp.fromDate(endOfWeek))
          .orderBy('startTime')
          .get();

      return snapshot.docs
          .map((doc) => TaskModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get weekly tasks: $e');
    }
  }

  static Future<bool> checkTimeConflict(
    DateTime startTime,
    DateTime endTime, {
    String? excludeTaskId,
  }) async {
    final userId = currentUser?.uid;
    if (userId == null) return false;

    try {
      Query query = _firestore
          .collection(AppConstants.tasksCollection)
          .where('userId', isEqualTo: userId)
          .where('status', isNotEqualTo: AppConstants.statusCancelled);

      final snapshot = await query.get();

      for (final doc in snapshot.docs) {
        if (excludeTaskId != null && doc.id == excludeTaskId) continue;

        final task = TaskModel.fromFirestore(doc);
        
        // Check for time overlap
        if (startTime.isBefore(task.endTime) && endTime.isAfter(task.startTime)) {
          return true; // Conflict found
        }
      }

      return false; // No conflict
    } catch (e) {
      throw Exception('Failed to check time conflict: $e');
    }
  }
}
