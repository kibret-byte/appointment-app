import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../service/firebase_service.dart';
import '../service/notification_service.dart';

class TaskProvider extends ChangeNotifier {
  List<TaskModel> _tasks = [];
  List<TaskModel> _filteredTasks = [];
  bool _isLoading = false;
  String? _errorMessage;
  DateTime _selectedDate = DateTime.now();

  List<TaskModel> get tasks => _tasks;
  List<TaskModel> get filteredTasks => _filteredTasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime get selectedDate => _selectedDate;

  List<TaskModel> get completedTasks =>
      _tasks.where((task) => task.isCompleted).toList();
  
  List<TaskModel> get pendingTasks =>
      _tasks.where((task) => task.isPending).toList();

  TaskProvider() {
    _initializeTasks();
  }

  void _initializeTasks() {
    FirebaseService.getUserTasks().listen((tasks) {
      _tasks = tasks;
      _filterTasksByDate(_selectedDate);
      _scheduleDailyNotifications();
      notifyListeners();
    });
  }

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    _filterTasksByDate(date);
    notifyListeners();
  }

  void _filterTasksByDate(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    _filteredTasks = _tasks.where((task) {
      return task.startTime.isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
             task.startTime.isBefore(endOfDay.add(const Duration(seconds: 1)));
    }).toList();
  }

  Future<bool> createTask(TaskModel task) async {
    try {
      _setLoading(true);
      _clearError();
      
      await FirebaseService.createTask(task);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateTask(TaskModel task) async {
    try {
      _setLoading(true);
      _clearError();
      
      await FirebaseService.updateTask(task);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteTask(String taskId) async {
    try {
      _setLoading(true);
      _clearError();
      
      await FirebaseService.deleteTask(taskId);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<TaskModel?> getTask(String taskId) async {
    try {
      return await FirebaseService.getTask(taskId);
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  Future<bool> markTaskCompleted(String taskId) async {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    final updatedTask = task.copyWith(
      status: 'completed',
      updatedAt: DateTime.now(),
    );
    return await updateTask(updatedTask);
  }

  Future<bool> rescheduleTask(String taskId, DateTime newStartTime, DateTime newEndTime) async {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    final updatedTask = task.copyWith(
      startTime: newStartTime,
      endTime: newEndTime,
      updatedAt: DateTime.now(),
    );
    return await updateTask(updatedTask);
  }

  Future<bool> cancelTask(String taskId) async {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    final updatedTask = task.copyWith(
      status: 'cancelled',
      updatedAt: DateTime.now(),
    );
    return await updateTask(updatedTask);
  }

  List<TaskModel> getTasksForWeek(DateTime startOfWeek) {
    final endOfWeek = startOfWeek.add(const Duration(days: 7));
    return _tasks.where((task) {
      return task.startTime.isAfter(startOfWeek.subtract(const Duration(seconds: 1))) &&
             task.startTime.isBefore(endOfWeek);
    }).toList();
  }

  void _scheduleDailyNotifications() {
    final today = DateTime.now();
    final todayTasks = _tasks.where((task) {
      final taskDate = DateTime(task.startTime.year, task.startTime.month, task.startTime.day);
      final todayDate = DateTime(today.year, today.month, today.day);
      return taskDate.isAtSameMomentAs(todayDate);
    }).toList();

    NotificationService.scheduleDailyTaskNotification(todayTasks);
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
