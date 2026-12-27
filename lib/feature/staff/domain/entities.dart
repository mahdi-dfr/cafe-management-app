enum ReviewStatus { pending, accepted, rejected }

enum TaskStatus {
  pending('pending', 'در انتظار'),
  inProgress('in_progress', 'در حال انجام'),
  completed('completed', 'تکمیل‌شده'),
  overdue('overdue', 'معوق');

  const TaskStatus(this.value, this.faLabel);
  final String value;
  final String faLabel;

  static TaskStatus fromString(String? value) {
    if (value == null) return TaskStatus.pending;
    switch (value.toLowerCase()) {
      case 'in_progress':
      case 'inprogress':
        return TaskStatus.inProgress;
      case 'completed':
        return TaskStatus.completed;
      case 'overdue':
        return TaskStatus.overdue;
      case 'pending':
      default:
        return TaskStatus.pending;
    }
  }
}

class ResponsibilityDefinition {
  const ResponsibilityDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.expectedMinutes,
    required this.active,
    required this.displayOrder,
  });

  final String id;
  final String title;
  final String description;
  final int expectedMinutes;
  final bool active;
  final int displayOrder;

  ResponsibilityDefinition copyWith({
    String? id,
    String? title,
    String? description,
    int? expectedMinutes,
    bool? active,
    int? displayOrder,
  }) {
    return ResponsibilityDefinition(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      expectedMinutes: expectedMinutes ?? this.expectedMinutes,
      active: active ?? this.active,
      displayOrder: displayOrder ?? this.displayOrder,
    );
  }
}

class TaskAssignment {
  const TaskAssignment({
    required this.id,
    required this.responsibilityId,
    required this.baristaId,
    required this.workDate,
    required this.titleSnapshot,
    required this.descriptionSnapshot,
    required this.expectedMinutesSnapshot,
    this.status = TaskStatus.pending,
    required this.assignedAt,
    this.startedAt,
    this.completedAt,
    this.explanation,
  });

  final String id;
  final String responsibilityId;
  final String baristaId;
  final String workDate; // YYYY-MM-DD
  final String titleSnapshot;
  final String descriptionSnapshot;
  final int expectedMinutesSnapshot;
  final TaskStatus status;
  final DateTime assignedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final String? explanation;

  bool get isStarted => startedAt != null;
  bool get isCompleted => status == TaskStatus.completed || completedAt != null;

  int? get actualMinutes {
    if (startedAt == null || completedAt == null) return null;
    final diff = completedAt!.difference(startedAt!).inMinutes;
    return diff < 1 ? 1 : diff;
  }

  TaskAssignment copyWith({
    String? id,
    String? responsibilityId,
    String? baristaId,
    String? workDate,
    String? titleSnapshot,
    String? descriptionSnapshot,
    int? expectedMinutesSnapshot,
    TaskStatus? status,
    DateTime? assignedAt,
    DateTime? startedAt,
    DateTime? completedAt,
    String? explanation,
  }) {
    return TaskAssignment(
      id: id ?? this.id,
      responsibilityId: responsibilityId ?? this.responsibilityId,
      baristaId: baristaId ?? this.baristaId,
      workDate: workDate ?? this.workDate,
      titleSnapshot: titleSnapshot ?? this.titleSnapshot,
      descriptionSnapshot: descriptionSnapshot ?? this.descriptionSnapshot,
      expectedMinutesSnapshot: expectedMinutesSnapshot ?? this.expectedMinutesSnapshot,
      status: status ?? this.status,
      assignedAt: assignedAt ?? this.assignedAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      explanation: explanation ?? this.explanation,
    );
  }
}

class TaskCompletion {
  const TaskCompletion({
    required this.assignmentId,
    required this.completedAt,
    this.startedAt,
    this.explanation,
  });

  final String assignmentId;
  final DateTime completedAt;
  final DateTime? startedAt;
  final String? explanation;
}

class TaskEvaluation {
  const TaskEvaluation({
    required this.assignmentId,
    required this.suggestedScore,
    required this.finalScore,
    this.supervisorComment,
    this.evaluatedBy,
    this.evaluatedAt,
  });

  final String assignmentId;
  final int suggestedScore;
  final int finalScore;
  final String? supervisorComment;
  final String? evaluatedBy;
  final DateTime? evaluatedAt;

  TaskEvaluation copyWith({
    String? assignmentId,
    int? suggestedScore,
    int? finalScore,
    String? supervisorComment,
    String? evaluatedBy,
    DateTime? evaluatedAt,
  }) {
    return TaskEvaluation(
      assignmentId: assignmentId ?? this.assignmentId,
      suggestedScore: suggestedScore ?? this.suggestedScore,
      finalScore: finalScore ?? this.finalScore,
      supervisorComment: supervisorComment ?? this.supervisorComment,
      evaluatedBy: evaluatedBy ?? this.evaluatedBy,
      evaluatedAt: evaluatedAt ?? this.evaluatedAt,
    );
  }
}
