enum ReviewStatus { pending, accepted, rejected }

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
    String? title,
    String? description,
    int? expectedMinutes,
    bool? active,
    int? displayOrder,
  }) {
    return ResponsibilityDefinition(
      id: id,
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
    required this.assignedAt,
  });

  final String id;
  final String responsibilityId;
  final String baristaId;
  final DateTime assignedAt;
}

class TaskCompletion {
  const TaskCompletion({
    required this.assignmentId,
    required this.completedAt,
    this.explanation,
  });

  final String assignmentId;
  final DateTime completedAt;
  final String? explanation;
}

class TaskEvaluation {
  const TaskEvaluation({
    required this.assignmentId,
    required this.originalScore,
    required this.reviewStatus,
  });

  final String assignmentId;
  final int originalScore;
  final ReviewStatus reviewStatus;

  int get effectiveScore => reviewStatus == ReviewStatus.accepted ? 10 : originalScore;
}
