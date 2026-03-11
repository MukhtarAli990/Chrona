import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// SQLite database helper
class DatabaseHelper {
  static const _databaseName = 'chrona.db';
  static const _databaseVersion = 1;

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Goals table
    await db.execute('''
      CREATE TABLE goals (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        deadline TEXT NOT NULL,
        priority TEXT NOT NULL,
        category TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT,
        isActive INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Milestones table
    await db.execute('''
      CREATE TABLE milestones (
        id TEXT PRIMARY KEY,
        goalId TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT,
        targetDate TEXT NOT NULL,
        orderIndex INTEGER NOT NULL,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (goalId) REFERENCES goals (id) ON DELETE CASCADE
      )
    ''');

    // Tasks table
    await db.execute('''
      CREATE TABLE tasks (
        id TEXT PRIMARY KEY,
        milestoneId TEXT NOT NULL,
        goalId TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT,
        estimatedDuration INTEGER NOT NULL,
        energyRequired TEXT NOT NULL,
        dependencyTaskId TEXT,
        status TEXT NOT NULL,
        scheduledDate TEXT,
        completedAt TEXT,
        orderIndex INTEGER NOT NULL,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (milestoneId) REFERENCES milestones (id) ON DELETE CASCADE,
        FOREIGN KEY (goalId) REFERENCES goals (id) ON DELETE CASCADE,
        FOREIGN KEY (dependencyTaskId) REFERENCES tasks (id)
      )
    ''');

    // Daily plans table
    await db.execute('''
      CREATE TABLE daily_plans (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL UNIQUE,
        energyLevel TEXT NOT NULL,
        taskIds TEXT NOT NULL,
        totalEstimatedMinutes INTEGER NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT
      )
    ''');

    // Energy logs table
    await db.execute('''
      CREATE TABLE energy_logs (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL UNIQUE,
        level TEXT NOT NULL,
        loggedAt TEXT NOT NULL
      )
    ''');

    // Create indexes for better query performance
    await db.execute('CREATE INDEX idx_goals_active ON goals(isActive)');
    await db.execute('CREATE INDEX idx_milestones_goalId ON milestones(goalId)');
    await db.execute('CREATE INDEX idx_tasks_goalId ON tasks(goalId)');
    await db.execute('CREATE INDEX idx_tasks_milestoneId ON tasks(milestoneId)');
    await db.execute('CREATE INDEX idx_tasks_status ON tasks(status)');
    await db.execute('CREATE INDEX idx_tasks_scheduledDate ON tasks(scheduledDate)');
    await db.execute('CREATE INDEX idx_daily_plans_date ON daily_plans(date)');
    await db.execute('CREATE INDEX idx_energy_logs_date ON energy_logs(date)');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database migrations here
    // For MVP, we'll just recreate if needed
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

