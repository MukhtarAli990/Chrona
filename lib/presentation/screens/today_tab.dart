import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/models/energy_level.dart';
import '../../domain/models/energy_log.dart';
import '../../domain/models/daily_plan.dart';
import '../../domain/models/task.dart';
import '../../domain/models/task_status.dart';
import '../../domain/models/energy_level.dart' as energy;
import '../providers/providers.dart';
import '../providers/daily_plan_providers.dart';
import 'goals_screen.dart';
import 'goal_detail_screen.dart';
import 'insights_screen.dart';

/// Today tab showing calendar and timeline view
class TodayTab extends ConsumerStatefulWidget {
  const TodayTab({super.key});

  @override
  ConsumerState<TodayTab> createState() => _TodayTabState();
}

enum CalendarView {
  week,
  twoWeeks,
  month;

  String get displayName {
    switch (this) {
      case CalendarView.week:
        return 'Week';
      case CalendarView.twoWeeks:
        return '2 Weeks';
      case CalendarView.month:
        return 'Month';
    }
  }
}

class _TodayTabState extends ConsumerState<TodayTab> {
  EnergyLevel? _selectedEnergy;
  DateTime _selectedDate = DateTime.now();
  CalendarView _calendarView = CalendarView.week;
  DateTime _displayMonth = DateTime.now();

  @override
  void initState() {
    super.initState();
  }

  Future<void> _loadTodayPlan(WidgetRef ref) async {
    final today = DateTime.now();
    final energyLogRepo = ref.read(energyLogRepositoryProvider);
    final log = await energyLogRepo.getEnergyLogByDate(today);
    
    if (log != null && mounted) {
      setState(() {
        _selectedEnergy = log.level;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final dailyPlanAsync = ref.watch(dailyPlanProvider(_selectedDate));
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTodayPlan(ref);
    });

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Text(
          DateFormat('EEEE, MMMM d').format(_selectedDate),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.insights, color: Colors.white),
            onPressed: () {
              // Navigation handled by MainScreen
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Calendar
          _buildCalendar(),
          
          // Energy Level Check-in
          _buildEnergyCheckIn(),
          
          // Timeline for selected date
          Expanded(
            child: dailyPlanAsync.when(
              data: (planWithTasks) {
                if (planWithTasks == null) {
                  return _buildEmptyState();
                }
                return _buildTimeline(planWithTasks);
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: Color(0xFFE91E63)),
              ),
              error: (error, stack) => Center(
                child: Text(
                  'Error: $error',
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildCalendar() {
    final now = DateTime.now();
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      color: Colors.black,
      child: Column(
        children: [
          // Header with navigation and view selector
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: Color(0xFF9C27B0)),
                onPressed: () {
                  setState(() {
                    _navigatePrevious();
                  });
                },
              ),
              Expanded(
                child: Text(
                  _getHeaderText(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Row(
                children: [
                  // View selector button
                  Container(
                    margin: const EdgeInsets.only(right: 8),
                    child: ElevatedButton(
                      onPressed: () {
                        // Cycle through views
                        setState(() {
                          final views = CalendarView.values;
                          final currentIndex = views.indexOf(_calendarView);
                          _calendarView = views[(currentIndex + 1) % views.length];
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2196F3),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        _calendarView.displayName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, color: Color(0xFF9C27B0)),
                    onPressed: () {
                      setState(() {
                        _navigateNext();
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Days of week
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                .map((day) => Expanded(
                      child: Text(
                        day,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 12),
          // Calendar dates
          _buildCalendarDates(now),
        ],
      ),
    );
  }

  String _getHeaderText() {
    switch (_calendarView) {
      case CalendarView.week:
      case CalendarView.twoWeeks:
        final startDate = _getStartDate();
        final endDate = _getEndDate();
        if (startDate.month == endDate.month) {
          return DateFormat('MMMM yyyy').format(startDate);
        } else {
          return '${DateFormat('MMM').format(startDate)} - ${DateFormat('MMM yyyy').format(endDate)}';
        }
      case CalendarView.month:
        return DateFormat('MMMM yyyy').format(_displayMonth);
    }
  }

  DateTime _getStartDate() {
    final now = DateTime.now();
    switch (_calendarView) {
      case CalendarView.week:
        final startOfWeek = _displayMonth.subtract(Duration(days: _displayMonth.weekday - 1));
        return startOfWeek;
      case CalendarView.twoWeeks:
        final startOfWeek = _displayMonth.subtract(Duration(days: _displayMonth.weekday - 1));
        return startOfWeek;
      case CalendarView.month:
        return DateTime(_displayMonth.year, _displayMonth.month, 1);
    }
  }

  DateTime _getEndDate() {
    switch (_calendarView) {
      case CalendarView.week:
        final start = _getStartDate();
        return start.add(const Duration(days: 6));
      case CalendarView.twoWeeks:
        final start = _getStartDate();
        return start.add(const Duration(days: 13));
      case CalendarView.month:
        return DateTime(_displayMonth.year, _displayMonth.month + 1, 0);
    }
  }

  void _navigatePrevious() {
    switch (_calendarView) {
      case CalendarView.week:
        _displayMonth = _displayMonth.subtract(const Duration(days: 7));
        break;
      case CalendarView.twoWeeks:
        _displayMonth = _displayMonth.subtract(const Duration(days: 14));
        break;
      case CalendarView.month:
        _displayMonth = DateTime(_displayMonth.year, _displayMonth.month - 1, 1);
        break;
    }
  }

  void _navigateNext() {
    switch (_calendarView) {
      case CalendarView.week:
        _displayMonth = _displayMonth.add(const Duration(days: 7));
        break;
      case CalendarView.twoWeeks:
        _displayMonth = _displayMonth.add(const Duration(days: 14));
        break;
      case CalendarView.month:
        _displayMonth = DateTime(_displayMonth.year, _displayMonth.month + 1, 1);
        break;
    }
  }

  Widget _buildCalendarDates(DateTime now) {
    switch (_calendarView) {
      case CalendarView.week:
        return _buildWeekView(now);
      case CalendarView.twoWeeks:
        return _buildTwoWeeksView(now);
      case CalendarView.month:
        return _buildMonthView(now);
    }
  }

  Widget _buildWeekView(DateTime now) {
    final startDate = _getStartDate();
    final dates = List.generate(7, (index) => startDate.add(Duration(days: index)));

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: dates.map((date) {
        final isSelected = date.day == _selectedDate.day &&
            date.month == _selectedDate.month &&
            date.year == _selectedDate.year;
        final isCurrentMonth = date.month == _displayMonth.month &&
            date.year == _displayMonth.year;

        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _selectedDate = date;
              });
              ref.invalidate(dailyPlanProvider(_selectedDate));
            },
            child: Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Center(
                child: isSelected
                    ? Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF2196F3),
                        ),
                        child: Center(
                          child: Text(
                            '${date.day}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                    : Text(
                        '${date.day}',
                        style: TextStyle(
                          color: isCurrentMonth
                              ? Colors.white
                              : Colors.white70,
                          fontSize: 16,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTwoWeeksView(DateTime now) {
    final startDate = _getStartDate();
    final dates = List.generate(14, (index) => startDate.add(Duration(days: index)));

    return Column(
      children: [
        // First week
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: dates.sublist(0, 7).map((date) => _buildDateCell(date, now)).toList(),
        ),
        const SizedBox(height: 4),
        // Second week
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: dates.sublist(7, 14).map((date) => _buildDateCell(date, now)).toList(),
        ),
      ],
    );
  }

  Widget _buildMonthView(DateTime now) {
    final firstDay = DateTime(_displayMonth.year, _displayMonth.month, 1);
    final lastDay = DateTime(_displayMonth.year, _displayMonth.month + 1, 0);
    final daysInMonth = lastDay.day;
    final firstWeekday = firstDay.weekday;

    return Column(
      children: List.generate(6, (weekIndex) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(7, (dayIndex) {
            final day = weekIndex * 7 + dayIndex - firstWeekday + 2;
            if (day < 1 || day > daysInMonth) {
              return Expanded(child: Container(height: 40));
            }
            final date = DateTime(_displayMonth.year, _displayMonth.month, day);
            return _buildDateCell(date, now);
          }),
        );
      }),
    );
  }

  Widget _buildDateCell(DateTime date, DateTime now) {
    final isSelected = date.day == _selectedDate.day &&
        date.month == _selectedDate.month &&
        date.year == _selectedDate.year;
    final isCurrentMonth = date.month == _displayMonth.month &&
        date.year == _displayMonth.year;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedDate = date;
          });
          ref.invalidate(dailyPlanProvider(_selectedDate));
        },
        child: Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Center(
            child: isSelected
                ? Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF2196F3),
                    ),
                    child: Center(
                      child: Text(
                        '${date.day}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                : Text(
                    '${date.day}',
                    style: TextStyle(
                      color: isCurrentMonth
                          ? Colors.white
                          : Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnergyCheckIn() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: const Color(0xFF1E1E1E),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'How is your energy today?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: EnergyLevel.values.map((level) {
              final isSelected = _selectedEnergy == level;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ElevatedButton(
                    onPressed: () async {
                      setState(() {
                        _selectedEnergy = level;
                      });
                      
                      final energyLogRepo = ref.read(energyLogRepositoryProvider);
                      final today = DateTime.now();
                      final existing = await energyLogRepo.getEnergyLogByDate(today);
                      
                      if (existing != null) {
                        await energyLogRepo.updateEnergyLog(
                          existing.copyWith(level: level),
                        );
                      } else {
                        await energyLogRepo.createEnergyLog(
                          EnergyLog(
                            id: DateTime.now().millisecondsSinceEpoch.toString(),
                            date: today,
                            level: level,
                            loggedAt: DateTime.now(),
                          ),
                        );
                      }
                      
                      // Regenerate plan for today if today is selected
                      if (_selectedDate.day == today.day &&
                          _selectedDate.month == today.month &&
                          _selectedDate.year == today.year) {
                        ref.invalidate(dailyPlanProvider(today));
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isSelected
                          ? const Color(0xFFE91E63)
                          : const Color(0xFF2A2A2A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(level.displayName),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final isToday = _selectedDate.day == DateTime.now().day &&
        _selectedDate.month == DateTime.now().month &&
        _selectedDate.year == DateTime.now().year;
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.assignment_outlined,
            size: 64,
            color: Colors.white38,
          ),
          const SizedBox(height: 16),
          Text(
            isToday ? 'No plan for today' : 'No plan for selected date',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isToday 
                ? 'Set your energy level and we\'ll create a plan'
                : 'Select a date with scheduled tasks',
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(DailyPlanWithTasks planWithTasks) {
    final tasks = planWithTasks.tasks;
    var currentTime = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, 8, 0);

    return Container(
      color: Colors.black,
      child: tasks.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                final startTime = currentTime;
                final endTime = startTime.add(Duration(minutes: task.estimatedDuration));
                currentTime = endTime;
                
                return _buildTimelineItem(task, startTime, endTime, index == tasks.length - 1);
              },
            ),
    );
  }

  Widget _buildTimelineItem(Task task, DateTime startTime, DateTime endTime, bool isLast) {
    final isCompleted = task.status == TaskStatus.completed;
    final color = _getTaskColor(task.energyRequired);
    final icon = _getTaskIcon(task.energyRequired);
    final duration = task.estimatedDuration;
    final hours = duration ~/ 60;
    final minutes = duration % 60;
    final durationText = hours > 0 
        ? '${hours} hr, ${minutes} min'
        : '$minutes min';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Time column
        SizedBox(
          width: 60,
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              DateFormat('HH:mm').format(startTime),
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 12,
              ),
            ),
          ),
        ),
        
        // Timeline line
        Column(
          children: [
            Container(
              width: 2,
              height: 8,
              color: color,
            ),
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                border: Border.all(color: Colors.black, width: 2),
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 60,
                color: Colors.white12,
              ),
          ],
        ),
        
        const SizedBox(width: 12),
        
        // Task pill
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isCompleted ? color : color.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          decoration: isCompleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        durationText,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () async {
                    if (!isCompleted) {
                      await ref.read(taskRepositoryProvider).markTaskCompleted(
                        task.id,
                        DateTime.now(),
                      );
                      ref.invalidate(dailyPlanProvider(_selectedDate));
                    }
                  },
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isCompleted ? color : Colors.white38,
                        width: 2,
                      ),
                      color: isCompleted ? color : Colors.transparent,
                    ),
                    child: isCompleted
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Color _getTaskColor(energy.EnergyRequirement energyReq) {
    switch (energyReq) {
      case energy.EnergyRequirement.low:
        return const Color(0xFF4CAF50); // Green
      case energy.EnergyRequirement.medium:
        return const Color(0xFF2196F3); // Blue
      case energy.EnergyRequirement.high:
        return const Color(0xFFE91E63); // Pink
    }
  }

  IconData _getTaskIcon(energy.EnergyRequirement energyReq) {
    switch (energyReq) {
      case energy.EnergyRequirement.low:
        return Icons.wb_sunny;
      case energy.EnergyRequirement.medium:
        return Icons.fitness_center;
      case energy.EnergyRequirement.high:
        return Icons.work;
    }
  }
}

