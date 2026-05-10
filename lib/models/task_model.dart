class TaskModel {
  final String? id;
  final String title;
  final String description;
  final String date;
  final bool isCompleted;
  final String userId;

  TaskModel({
    this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.isCompleted,
    required this.userId,
  });

  // TaskModel → Map (to save in Firestore)
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'date': date,
      'isCompleted': isCompleted,
      'userId': userId,
    };
  }

  // Firestore document → TaskModel
  factory TaskModel.fromMap(Map<String, dynamic> map, String id) {
    return TaskModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      date: map['date'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
      userId: map['userId'] ?? '',
    );
  }
}
