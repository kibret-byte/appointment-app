import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../provider/task_provider.dart';
import '../../models/task_model.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/loading_overlay.dart';
import '../../widgets/custom_text_field.dart';

class TaskDetailScreen extends StatefulWidget {
  final String taskId;

  const TaskDetailScreen({super.key, required this.taskId});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  TaskModel? _task;
  bool _isLoading = true;
  bool _isEditingNotes = false;
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTask();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadTask() async {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final task = await taskProvider.getTask(widget.taskId);
    
    if (mounted) {
      setState(() {
        _task = task;
        _isLoading = false;
        if (task != null) {
          _notesController.text = task.notes;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_task == null) {
      return Scaffold(
        appBar: const CustomAppBar(title: 'Task Not Found'),
        body: const Center(
          child: Text('Task not found'),
        ),
      );
    }

    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        return LoadingOverlay(
          isLoading: taskProvider.isLoading,
          child: Scaffold(
            appBar: CustomAppBar(
              title: 'Task Details',
              actions: [
                PopupMenuButton<String>(
                  onSelected: (value) => _handleMenuAction(value, taskProvider),
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    if (_task!.isPending) ...[
                      const PopupMenuItem(
                        value: 'complete',
                        child: Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.green),
                            SizedBox(width: 8),
                            Text('Mark Complete'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'reschedule',
                        child: Row(
                          children: [
                            Icon(Icons.schedule, color: Colors.orange),
                            SizedBox(width: 8),
                            Text('Reschedule'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'cancel',
                        child: Row(
                          children: [
                            Icon(Icons.cancel, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Cancel Task'),
                          ],
                        ),
                      ),
                    ],
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Delete'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTaskHeader(),
                  const SizedBox(height: 24),
                  _buildTaskDetails(),
                  const SizedBox(height: 24),
                  _buildNotesSection(taskProvider),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTaskHeader() {
    final dateFormat = DateFormat('EEEE, MMMM d, y');
    final timeFormat = DateFormat('HH:mm');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _getStatusColor(),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _task!.title,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          decoration: _task!.isCompleted 
                              ? TextDecoration.lineThrough 
                              : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateFormat.format(_task!.startTime),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor().withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _getStatusText(),
                    style: TextStyle(
                      color: _getStatusColor(),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.access_time, size: 20, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  '${timeFormat.format(_task!.startTime)} - ${timeFormat.format(_task!.endTime)}',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
            if (_task!.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                _task!.description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[700],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTaskDetails() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Details',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow(Icons.location_on, 'Location', _task!.location),
            _buildDetailRow(Icons.person, 'Person Involved', _task!.personInvolved),
            _buildDetailRow(Icons.home, 'Address', _task!.address),
            _buildDetailRow(Icons.business, 'Organization', _task!.organization),
            _buildDetailRow(Icons.topic, 'Topic', _task!.topic),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection(TaskProvider taskProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Notes',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: Icon(_isEditingNotes ? Icons.save : Icons.edit),
                  onPressed: () => _toggleNotesEditing(taskProvider),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_isEditingNotes)
              CustomTextField(
                controller: _notesController,
                label: 'Notes',
                maxLines: 5,
                hint: 'Add your notes here...',
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Text(
                  _task!.notes.isEmpty ? 'No notes added yet' : _task!.notes,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: _task!.notes.isEmpty ? Colors.grey[500] : null,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleNotesEditing(TaskProvider taskProvider) async {
    if (_isEditingNotes) {
      // Save notes
      final updatedTask = _task!.copyWith(
        notes: _notesController.text,
        updatedAt: DateTime.now(),
      );
      
      final success = await taskProvider.updateTask(updatedTask);
      if (success) {
        setState(() {
          _task = updatedTask;
          _isEditingNotes = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Notes updated successfully')),
          );
        }
      }
    } else {
      setState(() {
        _isEditingNotes = true;
      });
    }
  }

  Future<void> _handleMenuAction(String action, TaskProvider taskProvider) async {
    switch (action) {
      case 'edit':
        context.push('/edit-task/${_task!.id}');
        break;
      case 'complete':
        await _markComplete(taskProvider);
        break;
      case 'reschedule':
        await _showRescheduleDialog(taskProvider);
        break;
      case 'cancel':
        await _cancelTask(taskProvider);
        break;
      case 'delete':
        await _deleteTask(taskProvider);
        break;
    }
  }

  Future<void> _markComplete(TaskProvider taskProvider) async {
    final success = await taskProvider.markTaskCompleted(_task!.id);
    if (success && mounted) {
      setState(() {
        _task = _task!.copyWith(status: 'completed');
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task marked as completed')),
      );
    }
  }

  Future<void> _showRescheduleDialog(TaskProvider taskProvider) async {
    DateTime? newDate;
    TimeOfDay? newStartTime;
    TimeOfDay? newEndTime;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reschedule Task'),
        content: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: Text(newDate != null 
                    ? DateFormat('MMMM d, y').format(newDate!)
                    : 'Select Date'),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _task!.startTime,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date != null) {
                    setState(() => newDate = date);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.access_time),
                title: Text(newStartTime != null 
                    ? newStartTime!.format(context)
                    : 'Select Start Time'),
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(_task!.startTime),
                  );
                  if (time != null) {
                    setState(() => newStartTime = time);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.access_time_filled),
                title: Text(newEndTime != null 
                    ? newEndTime!.format(context)
                    : 'Select End Time'),
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(_task!.endTime),
                  );
                  if (time != null) {
                    setState(() => newEndTime = time);
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: newDate != null && newStartTime != null && newEndTime != null
                ? () async {
                    final newStartDateTime = DateTime(
                      newDate!.year,
                      newDate!.month,
                      newDate!.day,
                      newStartTime!.hour,
                      newStartTime!.minute,
                    );
                    final newEndDateTime = DateTime(
                      newDate!.year,
                      newDate!.month,
                      newDate!.day,
                      newEndTime!.hour,
                      newEndTime!.minute,
                    );

                    Navigator.of(context).pop();
                    
                    final success = await taskProvider.rescheduleTask(
                      _task!.id,
                      newStartDateTime,
                      newEndDateTime,
                    );
                    
                    if (success && mounted) {
                      setState(() {
                        _task = _task!.copyWith(
                          startTime: newStartDateTime,
                          endTime: newEndDateTime,
                        );
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Task rescheduled successfully')),
                      );
                    }
                  }
                : null,
            child: const Text('Reschedule'),
          ),
        ],
      ),
    );
  }

  Future<void> _cancelTask(TaskProvider taskProvider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Task'),
        content: const Text('Are you sure you want to cancel this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await taskProvider.cancelTask(_task!.id);
      if (success && mounted) {
        setState(() {
          _task = _task!.copyWith(status: 'cancelled');
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task cancelled')),
        );
      }
    }
  }

  Future<void> _deleteTask(TaskProvider taskProvider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await taskProvider.deleteTask(_task!.id);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task deleted successfully')),
        );
        context.pop();
      }
    }
  }

  Color _getStatusColor() {
    switch (_task!.status) {
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  String _getStatusText() {
    switch (_task!.status) {
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Pending';
    }
  }
}
