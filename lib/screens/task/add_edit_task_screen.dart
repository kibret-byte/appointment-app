import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../provider/task_provider.dart';
import '../../provider/auth_provider.dart';
import '../../models/task_model.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_overlay.dart';

class AddEditTaskScreen extends StatefulWidget {
  final String? taskId;

  const AddEditTaskScreen({super.key, this.taskId});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _personController = TextEditingController();
  final _addressController = TextEditingController();
  final _organizationController = TextEditingController();
  final _topicController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _startTime = TimeOfDay.now();
  TimeOfDay _endTime = TimeOfDay.now().replacing(hour: TimeOfDay.now().hour + 1);
  
  bool _isLoading = false;
  TaskModel? _existingTask;

  bool get _isEditing => widget.taskId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _loadExistingTask();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _personController.dispose();
    _addressController.dispose();
    _organizationController.dispose();
    _topicController.dispose();
    super.dispose();
  }

  Future<void> _loadExistingTask() async {
    setState(() => _isLoading = true);
    
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final task = await taskProvider.getTask(widget.taskId!);
    
    if (task != null && mounted) {
      setState(() {
        _existingTask = task;
        _titleController.text = task.title;
        _descriptionController.text = task.description;
        _locationController.text = task.location;
        _personController.text = task.personInvolved;
        _addressController.text = task.address;
        _organizationController.text = task.organization;
        _topicController.text = task.topic;
        _selectedDate = DateTime(
          task.startTime.year,
          task.startTime.month,
          task.startTime.day,
        );
        _startTime = TimeOfDay.fromDateTime(task.startTime);
        _endTime = TimeOfDay.fromDateTime(task.endTime);
      });
    }
    
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        return LoadingOverlay(
          isLoading: _isLoading || taskProvider.isLoading,
          child: Scaffold(
            appBar: CustomAppBar(
              title: _isEditing ? 'Edit Task' : 'Add Task',
              actions: [
                TextButton(
                  onPressed: _saveTask,
                  child: const Text('Save'),
                ),
              ],
            ),
            body: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Basic Information
                    _buildSectionHeader('Basic Information'),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: _titleController,
                      label: 'Title *',
                      hint: 'Enter task title',
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _descriptionController,
                      label: 'Description',
                      hint: 'Enter task description',
                      maxLines: 3,
                    ),
                    const SizedBox(height: 24),

                    // Date and Time
                    _buildSectionHeader('Date & Time'),
                    const SizedBox(height: 12),
                    _buildDateTimeSection(),
                    const SizedBox(height: 24),

                    // Location Details
                    _buildSectionHeader('Location Details'),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: _locationController,
                      label: 'Location',
                      hint: 'Enter location',
                      prefixIcon: const Icon(Icons.location_on),
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _addressController,
                      label: 'Address',
                      hint: 'Enter full address',
                      prefixIcon: const Icon(Icons.home),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 24),

                    // People & Organization
                    _buildSectionHeader('People & Organization'),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: _personController,
                      label: 'Person Involved',
                      hint: 'Enter person name',
                      prefixIcon: const Icon(Icons.person),
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _organizationController,
                      label: 'Organization',
                      hint: 'Enter organization name',
                      prefixIcon: const Icon(Icons.business),
                    ),
                    const SizedBox(height: 24),

                    // Topic/Agenda
                    _buildSectionHeader('Topic & Agenda'),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: _topicController,
                      label: 'Topic/Agenda',
                      hint: 'Enter discussion topic or agenda',
                      prefixIcon: const Icon(Icons.topic),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 32),

                    // Error Message
                    if (taskProvider.errorMessage != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red[300]!),
                        ),
                        child: Text(
                          taskProvider.errorMessage!,
                          style: TextStyle(color: Colors.red[700]),
                        ),
                      ),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saveTask,
                        child: Text(_isEditing ? 'Update Task' : 'Create Task'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).primaryColor,
      ),
    );
  }

  Widget _buildDateTimeSection() {
    final dateFormat = DateFormat('EEEE, MMMM d, y');
    
    return Column(
      children: [
        // Date Picker
        Card(
          child: ListTile(
            leading: const Icon(Icons.calendar_today),
            title: const Text('Date'),
            subtitle: Text(dateFormat.format(_selectedDate)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: _selectDate,
          ),
        ),
        const SizedBox(height: 12),
        
        // Time Pickers
        Row(
          children: [
            Expanded(
              child: Card(
                child: ListTile(
                  leading: const Icon(Icons.access_time),
                  title: const Text('Start Time'),
                  subtitle: Text(_startTime.format(context)),
                  onTap: () => _selectTime(true),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Card(
                child: ListTile(
                  leading: const Icon(Icons.access_time_filled),
                  title: const Text('End Time'),
                  subtitle: Text(_endTime.format(context)),
                  onTap: () => _selectTime(false),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  Future<void> _selectTime(bool isStartTime) async {
    final time = await showTimePicker(
      context: context,
      initialTime: isStartTime ? _startTime : _endTime,
    );
    
    if (time != null) {
      setState(() {
        if (isStartTime) {
          _startTime = time;
          // Automatically adjust end time if it's before start time
          if (_endTime.hour < time.hour || 
              (_endTime.hour == time.hour && _endTime.minute <= time.minute)) {
            _endTime = time.replacing(
              hour: time.hour + 1 > 23 ? 23 : time.hour + 1,
            );
          }
        } else {
          _endTime = time;
        }
      });
    }
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    // Validate time
    final startDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _startTime.hour,
      _startTime.minute,
    );
    
    final endDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _endTime.hour,
      _endTime.minute,
    );

    if (endDateTime.isBefore(startDateTime) || endDateTime.isAtSameMomentAs(startDateTime)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End time must be after start time')),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    
    final now = DateTime.now();
    final task = TaskModel(
      id: _isEditing ? _existingTask!.id : const Uuid().v4(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      startTime: startDateTime,
      endTime: endDateTime,
      location: _locationController.text.trim(),
      personInvolved: _personController.text.trim(),
      address: _addressController.text.trim(),
      organization: _organizationController.text.trim(),
      topic: _topicController.text.trim(),
      status: _isEditing ? _existingTask!.status : 'pending',
      notes: _isEditing ? _existingTask!.notes : '',
      userId: authProvider.user!.uid,
      createdAt: _isEditing ? _existingTask!.createdAt : now,
      updatedAt: now,
    );

    bool success;
    if (_isEditing) {
      success = await taskProvider.updateTask(task);
    } else {
      success = await taskProvider.createTask(task);
    }

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing 
              ? 'Task updated successfully' 
              : 'Task created successfully'),
        ),
      );
      context.pop();
    }
  }
}
