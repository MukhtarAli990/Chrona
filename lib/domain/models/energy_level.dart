/// Daily energy levels for energy-aware scheduling
enum EnergyLevel {
  low,
  medium,
  high;

  String get displayName {
    switch (this) {
      case EnergyLevel.low:
        return '😴 Low';
      case EnergyLevel.medium:
        return '⚡ Medium';
      case EnergyLevel.high:
        return '🔥 High';
    }
  }

  /// Returns the maximum energy requirement this level can handle
  EnergyRequirement get maxEnergyRequirement {
    switch (this) {
      case EnergyLevel.low:
        return EnergyRequirement.low;
      case EnergyLevel.medium:
        return EnergyRequirement.medium;
      case EnergyLevel.high:
        return EnergyRequirement.high;
    }
  }
}

/// Energy requirement for tasks
enum EnergyRequirement {
  low,
  medium,
  high;

  int get weight {
    switch (this) {
      case EnergyRequirement.low:
        return 1;
      case EnergyRequirement.medium:
        return 2;
      case EnergyRequirement.high:
        return 3;
    }
  }

  String get displayName {
    switch (this) {
      case EnergyRequirement.low:
        return '😴 Low';
      case EnergyRequirement.medium:
        return '⚡ Medium';
      case EnergyRequirement.high:
        return '🔥 High';
    }
  }
}

