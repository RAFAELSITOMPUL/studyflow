class TaskModel {
  final String id;
  final String title;
  final String description;
  final String? subjectId;
  final String deadline;
  final String priority; // Low, Medium, High
  final String status; // To Do, In Progress, Done
  final double progress;
  final String category;
  final int syncStatus;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    this.subjectId,
    required this.deadline,
    required this.priority,
    required this.status,
    this.progress = 0.0,
    required this.category,
    this.syncStatus = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'subjectId': subjectId,
      'deadline': deadline,
      'priority': priority,
      'status': status,
      'progress': progress,
      'category': category,
      'syncStatus': syncStatus,
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      subjectId: map['subjectId'],
      deadline: map['deadline'],
      priority: map['priority'],
      status: map['status'],
      progress: (map['progress'] as num).toDouble(),
      category: map['category'],
      syncStatus: map['syncStatus'] ?? 0,
    );
  }
}
