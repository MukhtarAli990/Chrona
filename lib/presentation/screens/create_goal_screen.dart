import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../domain/models/goal.dart';
import '../../domain/models/goal_category.dart';
import '../../domain/models/priority.dart';
import '../providers/goal_providers.dart';
import '../providers/providers.dart';
import 'goals_screen.dart';

/// Screen for creating a new goal
class CreateGoalScreen extends ConsumerStatefulWidget {
  const CreateGoalScreen({super.key});

  @override
  ConsumerState<CreateGoalScreen> createState() => _CreateGoalScreenState();
}

class _CreateGoalScreenState extends ConsumerState<CreateGoalScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _titleFocusNode = FocusNode();
  final _descriptionFocusNode = FocusNode();
  DateTime? _deadline;
  Priority _priority = Priority.medium;
  GoalCategory _category = GoalCategory.personal;
  bool _isCreating = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
    
    // Add listeners to update button state and focus
    _titleController.addListener(() => setState(() {}));
    _descriptionController.addListener(() => setState(() {}));
    _titleFocusNode.addListener(() => setState(() {}));
    _descriptionFocusNode.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _titleFocusNode.dispose();
    _descriptionFocusNode.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _showDeadlineBottomSheet() async {
    HapticFeedback.mediumImpact();
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _DeadlineBottomSheet(
        currentDeadline: _deadline,
        onDeadlineSelected: (deadline) {
          setState(() {
            _deadline = deadline;
          });
        },
      ),
    );
  }


  String _getDeadlineDisplayText() {
    if (_deadline == null) return 'Select a date';
    
    final now = DateTime.now();
    final daysDiff = _deadline!.difference(now).inDays;
    
    // Check if it matches common presets
    final weekDeadline = now.add(const Duration(days: 7));
    final monthDeadline = DateTime(now.year, now.month + 1, now.day);
    final quarterDeadline = DateTime(now.year, now.month + 3, now.day);
    final halfYearlyDeadline = DateTime(now.year, now.month + 6, now.day);
    final yearlyDeadline = DateTime(now.year + 1, now.month, now.day);
    
    if (_deadline!.day == weekDeadline.day && 
        _deadline!.month == weekDeadline.month && 
        _deadline!.year == weekDeadline.year) {
      return 'This Week';
    }
    if (_deadline!.day == monthDeadline.day && 
        _deadline!.month == monthDeadline.month && 
        _deadline!.year == monthDeadline.year) {
      return 'This Month';
    }
    if (_deadline!.day == quarterDeadline.day && 
        _deadline!.month == quarterDeadline.month && 
        _deadline!.year == quarterDeadline.year) {
      return 'This Quarter';
    }
    if (_deadline!.day == halfYearlyDeadline.day && 
        _deadline!.month == halfYearlyDeadline.month && 
        _deadline!.year == halfYearlyDeadline.year) {
      return 'Half Yearly';
    }
    if (_deadline!.day == yearlyDeadline.day && 
        _deadline!.month == yearlyDeadline.month && 
        _deadline!.year == yearlyDeadline.year) {
      return 'Yearly';
    }
    
    // For custom dates, show the date
    return DateFormat('MMM dd, yyyy').format(_deadline!);
  }

  Future<void> _createGoal() async {
    if (!_formKey.currentState!.validate()) return;
    if (_deadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a deadline')),
      );
      return;
    }

    setState(() {
      _isCreating = true;
    });

    final goal = Goal(
      id: const Uuid().v4(),
      title: _titleController.text,
      description: _descriptionController.text,
      deadline: _deadline!,
      priority: _priority,
      category: _category,
      createdAt: DateTime.now(),
    );

    try {
      // Step 1: Check feasibility
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            backgroundColor: const Color(0xFF1E1E1E),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: Color(0xFFE91E63)),
                const SizedBox(height: 16),
                const Text(
                  'Checking goal feasibility...',
                  style: TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  'Analyzing if this goal is achievable',
                  style: TextStyle(fontSize: 12, color: Colors.white54),
                ),
              ],
            ),
          ),
        );
      }

      final geminiService = ref.read(geminiDecompositionServiceProvider);
      final feasibilityResult = await geminiService.checkGoalFeasibility(goal);
      final isFeasible = feasibilityResult['feasible'] as bool;
      final reason = feasibilityResult['reason'] as String? ?? '';

      if (mounted) {
        Navigator.of(context).pop(); // Close feasibility check dialog
      }

      // Step 2: If not feasible, ask user if they want to continue
      if (!isFeasible) {
        final shouldContinue = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            backgroundColor: const Color(0xFF1E1E1E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.orange,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Goal May Not Be Feasible',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Based on AI analysis, this goal may be difficult to achieve within the given timeframe.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                if (reason.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.orange.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: Colors.orange,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            reason,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                const Text(
                  'Would you like to continue creating this goal anyway?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white54,
                ),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE91E63),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Continue Anyway'),
              ),
            ],
          ),
        );

        if (shouldContinue != true) {
          setState(() {
            _isCreating = false;
          });
          return; // User cancelled
        }
      }

      // Step 3: Create goal with AI
      final params = CreateGoalParams(
        id: goal.id,
        title: goal.title,
        description: goal.description,
        deadline: goal.deadline,
        priority: goal.priority,
        category: goal.category,
      );

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            backgroundColor: const Color(0xFF1E1E1E),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: Color(0xFFE91E63)),
                const SizedBox(height: 16),
                const Text(
                  'Generating with Gemini AI...',
                  style: TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  'Creating milestones and tasks',
                  style: TextStyle(fontSize: 12, color: Colors.white54),
                ),
              ],
            ),
          ),
        );
      }

      await ref.read(createGoalProvider(params).future);
      
      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const GoalsScreen(),
          ),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Goal created with AI-generated milestones and tasks!'),
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog if open
        setState(() {
          _isCreating = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating goal: $e'),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Color _getPriorityColor(Priority priority) {
    switch (priority) {
      case Priority.low:
        return const Color(0xFF4CAF50);
      case Priority.medium:
        return const Color(0xFFFF9800);
      case Priority.high:
        return const Color(0xFFE91E63);
    }
  }

  String _getPriorityEmoji(Priority priority) {
    switch (priority) {
      case Priority.low:
        return '🟢';
      case Priority.medium:
        return '🟡';
      case Priority.high:
        return '🔴';
    }
  }

  IconData _getCategoryIcon(GoalCategory category) {
    switch (category) {
      case GoalCategory.health:
        return Icons.favorite;
      case GoalCategory.career:
        return Icons.work;
      case GoalCategory.finance:
        return Icons.account_balance_wallet;
      case GoalCategory.learning:
        return Icons.school;
      case GoalCategory.personal:
        return Icons.person;
    }
  }

  Color _getCategoryColor(GoalCategory category) {
    switch (category) {
      case GoalCategory.health:
        return const Color(0xFFE91E63);
      case GoalCategory.career:
        return const Color(0xFF2196F3);
      case GoalCategory.finance:
        return const Color(0xFF4CAF50);
      case GoalCategory.learning:
        return const Color(0xFFFF9800);
      case GoalCategory.personal:
        return const Color(0xFF9C27B0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenHeight = MediaQuery.of(context).size.height;
    
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.white,
              size: 18,
            ),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'New Goal',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.5,
          ),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                
                // Title Input
                _buildSectionTitle('What do you want to achieve?'),
                const SizedBox(height: 12),
                _buildModernTextField(
                  controller: _titleController,
                  focusNode: _titleFocusNode,
                  hintText: 'Enter your goal title',
                  maxLines: 1,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a goal title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                
                // Description Input
                _buildSectionTitle('Tell us more about it'),
                const SizedBox(height: 12),
                _buildModernTextField(
                  controller: _descriptionController,
                  focusNode: _descriptionFocusNode,
                  hintText: 'Describe your goal in detail...',
                  maxLines: 4,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a description';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                
                // Deadline
                _buildSectionTitle('When do you want to achieve it?'),
                const SizedBox(height: 12),
                _buildDateSelector(),
                const SizedBox(height: 32),
                
                // Priority
                _buildSectionTitle('Priority'),
                const SizedBox(height: 12),
                _buildPrioritySelector(),
                const SizedBox(height: 32),
                
                // Category
                _buildSectionTitle('Category'),
                const SizedBox(height: 12),
                _buildCategorySelector(),
                const SizedBox(height: 40),
                
                // Create Button
                _buildCreateButton(),
                SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
    );
  }

  Widget _buildModernTextField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String hintText,
    required int maxLines,
    String? Function(String?)? validator,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: focusNode.hasFocus
              ? const Color(0xFFE91E63)
              : const Color(0xFF252525),
          width: 1.5,
        ),
      ),
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          height: 1.5,
        ),
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            color: Colors.white.withOpacity(0.3),
            fontSize: 16,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 18,
          ),
          border: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          enabledBorder: InputBorder.none,
          errorStyle: const TextStyle(
            color: Color(0xFFE91E63),
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildDateSelector() {
    final dateText = _getDeadlineDisplayText();
    final fullDateText = _deadline == null
        ? null
        : DateFormat('MMM dd, yyyy').format(_deadline!);
    
    return GestureDetector(
      onTap: _showDeadlineBottomSheet,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: const Color(0xFF141414),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF252525),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFE91E63).withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.calendar_today_rounded,
                color: Color(0xFFE91E63),
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateText,
                    style: TextStyle(
                      color: _deadline == null
                          ? Colors.white.withOpacity(0.3)
                          : Colors.white,
                      fontSize: 16,
                      fontWeight: _deadline == null ? FontWeight.normal : FontWeight.w500,
                    ),
                  ),
                  if (fullDateText != null && _deadline != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      fullDateText,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Colors.white.withOpacity(0.3),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrioritySelector() {
    return Row(
      children: Priority.values.map((priority) {
        final isSelected = _priority == priority;
        return Expanded(
          child: GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() {
                _priority = priority;
              });
            },
            child: Container(
              margin: EdgeInsets.only(
                right: priority != Priority.values.last ? 12 : 0,
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: isSelected
                    ? _getPriorityColor(priority).withOpacity(0.15)
                    : const Color(0xFF141414),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? _getPriorityColor(priority)
                      : const Color(0xFF252525),
                  width: isSelected ? 2 : 1.5,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    _getPriorityEmoji(priority),
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    priority.displayName,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white.withOpacity(0.6),
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCategorySelector() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: GoalCategory.values.map((category) {
        final isSelected = _category == category;
        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() {
              _category = category;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: isSelected
                  ? _getCategoryColor(category).withOpacity(0.15)
                  : const Color(0xFF141414),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? _getCategoryColor(category)
                    : const Color(0xFF252525),
                width: isSelected ? 2 : 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _getCategoryIcon(category),
                  color: isSelected
                      ? _getCategoryColor(category)
                      : Colors.white.withOpacity(0.5),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  category.displayName,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white.withOpacity(0.6),
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCreateButton() {
    final isFormValid = _titleController.text.isNotEmpty &&
        _descriptionController.text.isNotEmpty &&
        _deadline != null;

    return Container(
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: isFormValid
            ? const LinearGradient(
                colors: [Color(0xFFE91E63), Color(0xFFC2185B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isFormValid ? null : const Color(0xFF1A1A1A),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isCreating || !isFormValid ? null : () {
            HapticFeedback.mediumImpact();
            _createGoal();
          },
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: _isCreating
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Creating...',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.rocket_launch_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Create Goal',
                        style: TextStyle(
                          color: isFormValid
                              ? Colors.white
                              : Colors.white.withOpacity(0.3),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _DeadlineBottomSheet extends StatelessWidget {
  final DateTime? currentDeadline;
  final Function(DateTime) onDeadlineSelected;

  const _DeadlineBottomSheet({
    required this.currentDeadline,
    required this.onDeadlineSelected,
  });

  DateTime _calculateDeadline(String option) {
    final now = DateTime.now();
    switch (option) {
      case 'week':
        return now.add(const Duration(days: 7));
      case 'month':
        return DateTime(now.year, now.month + 1, now.day);
      case 'quarter':
        return DateTime(now.year, now.month + 3, now.day);
      case 'half_yearly':
        return DateTime(now.year, now.month + 6, now.day);
      case 'yearly':
        return DateTime(now.year + 1, now.month, now.day);
      default:
        return now.add(const Duration(days: 30));
    }
  }

  String _getOptionDate(String option) {
    final deadline = _calculateDeadline(option);
    return DateFormat('MMM dd, yyyy').format(deadline);
  }

  Future<void> _selectCustomDate(BuildContext context) async {
    Navigator.of(context).pop(); // Close bottom sheet first
    
    final picked = await showDatePicker(
      context: context,
      initialDate: currentDeadline ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFE91E63),
              onPrimary: Colors.white,
              surface: Color(0xFF1E1E1E),
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: const Color(0xFF1E1E1E),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      onDeadlineSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF141414),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            // Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE91E63).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.calendar_today_rounded,
                      color: Color(0xFFE91E63),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Select Deadline',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Options
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Column(
                children: [
                  _buildOptionTile(
                    context: context,
                    title: 'This Week',
                    subtitle: _getOptionDate('week'),
                    option: 'week',
                    color: const Color(0xFF4CAF50),
                  ),
                  const SizedBox(height: 12),
                  _buildOptionTile(
                    context: context,
                    title: 'This Month',
                    subtitle: _getOptionDate('month'),
                    option: 'month',
                    color: const Color(0xFF2196F3),
                  ),
                  const SizedBox(height: 12),
                  _buildOptionTile(
                    context: context,
                    title: 'This Quarter',
                    subtitle: _getOptionDate('quarter'),
                    option: 'quarter',
                    color: const Color(0xFFFF9800),
                  ),
                  const SizedBox(height: 12),
                  _buildOptionTile(
                    context: context,
                    title: 'Half Yearly',
                    subtitle: _getOptionDate('half_yearly'),
                    option: 'half_yearly',
                    color: const Color(0xFF9C27B0),
                  ),
                  const SizedBox(height: 12),
                  _buildOptionTile(
                    context: context,
                    title: 'Yearly',
                    subtitle: _getOptionDate('yearly'),
                    option: 'yearly',
                    color: const Color(0xFFE91E63),
                  ),
                  const SizedBox(height: 12),
                  _buildOptionTile(
                    context: context,
                    title: 'Custom Date',
                    subtitle: 'Choose your own date',
                    option: 'custom',
                    color: const Color(0xFF607D8B),
                    isCustom: true,
                  ),
                ],
              ),
            ),
            
            SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String option,
    required Color color,
    bool isCustom = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          if (isCustom) {
            _selectCustomDate(context);
          } else {
            final deadline = _calculateDeadline(option);
            onDeadlineSelected(deadline);
            Navigator.of(context).pop();
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFF252525),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.white.withOpacity(0.3),
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

