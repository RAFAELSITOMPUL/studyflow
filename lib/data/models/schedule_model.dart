class ScheduleModel {
  final String id;
  final String subject;
  final String lecturer;
  final String day;
  final String startTime;
  final String endTime;
  final String room;
  final int color;
  final String? notes;
  final bool reminderEnabled;
  final int syncStatus; // 0: local, 1: synced, 2: modified

  ScheduleModel({
    required this.id,
    required this.subject,
    required this.lecturer,
    required this.day,
    required this.startTime,
    required this.endTime,
    required this.room,
    required this.color,
    this.notes,
    this.reminderEnabled = false,
    this.syncStatus = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subject': subject,
      'lecturer': lecturer,
      'day': day,
      'startTime': startTime,
      'endTime': endTime,
      'room': room,
      'color': color,
      'notes': notes,
      'reminderEnabled': reminderEnabled ? 1 : 0,
      'syncStatus': syncStatus,
    };
  }

  factory ScheduleModel.fromMap(Map<String, dynamic> map) {
    return ScheduleModel(
      id: map['id'],
      subject: map['subject'],
      lecturer: map['lecturer'],
      day: map['day'],
      startTime: map['startTime'],
      endTime: map['endTime'],
      room: map['room'],
      color: map['color'],
      notes: map['notes'],
      reminderEnabled: map['reminderEnabled'] == 1,
      syncStatus: map['syncStatus'] ?? 0,
    );
  }
}
