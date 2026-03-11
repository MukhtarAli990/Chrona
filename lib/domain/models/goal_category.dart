/// Categories for organizing goals across life areas
enum GoalCategory {
  health,
  career,
  finance,
  learning,
  personal;

  String get displayName {
    switch (this) {
      case GoalCategory.health:
        return 'Health';
      case GoalCategory.career:
        return 'Career';
      case GoalCategory.finance:
        return 'Finance';
      case GoalCategory.learning:
        return 'Learning';
      case GoalCategory.personal:
        return 'Personal';
    }
  }
}

