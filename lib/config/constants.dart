class AppConstants {
  // Firebase Collections
  static const String tasksCollection = 'tasks';
  static const String usersCollection = 'users';
  
  // Notification Settings
  static const int dailyNotificationId = 1;
  static const String notificationChannelId = 'daily_tasks';
  static const String notificationChannelName = 'Daily Tasks';
  
  // Ethiopian Time Zone
  static const String ethiopianTimeZone = 'Africa/Addis_Ababa';
  
  // Date Formats
  static const String dateFormat = 'yyyy-MM-dd';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'yyyy-MM-dd HH:mm';
  
  // Task Status
  static const String statusPending = 'pending';
  static const String statusCompleted = 'completed';
  static const String statusCancelled = 'cancelled';
}
