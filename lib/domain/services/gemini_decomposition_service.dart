import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import '../models/goal.dart';
import '../models/milestone.dart';
import '../models/task.dart';
import '../models/energy_level.dart';
import 'goal_decomposition_service.dart';
import 'package:uuid/uuid.dart';

/// Service for using Gemini AI to decompose goals into milestones and tasks
class GeminiDecompositionService {
  static const String _apiKey = 'YOUR_API_KEY_HERE'; // Replace with your actual Gemini API key
  final _uuid = const Uuid();
  String? _cachedModelName;

  /// List available models from the API
  Future<List<String>> listAvailableModels() async {
    try {
      print('🔍 [Gemini] Fetching available models...');
      
      // Try both v1 and v1beta endpoints
      final endpoints = [
        'https://generativelanguage.googleapis.com/v1/models?key=$_apiKey',
        'https://generativelanguage.googleapis.com/v1beta/models?key=$_apiKey',
      ];

      for (final endpoint in endpoints) {
        try {
          final url = Uri.parse(endpoint);
          final response = await http.get(url);
          
          if (response.statusCode == 200) {
            final data = jsonDecode(response.body) as Map<String, dynamic>;
            final models = data['models'] as List<dynamic>?;
            
            if (models != null) {
              final modelNames = models
                  .map((m) => (m as Map<String, dynamic>)['name'] as String)
                  .where((name) => name.contains('gemini'))
                  .where((name) => name.contains('generateContent') || 
                                 !name.contains('embedContent')) // Filter for text generation models
                  .map((name) => name.split('/').last) // Extract just the model name
                  .toList();
              
              print('✅ [Gemini] Found ${modelNames.length} available models:');
              for (final name in modelNames) {
                print('   - $name');
              }
              
              return modelNames;
            }
          }
        } catch (e) {
          print('⚠️ [Gemini] Failed to fetch from $endpoint: $e');
          continue;
        }
      }
      
      print('⚠️ [Gemini] Could not fetch model list, using defaults');
      return [];
    } catch (e) {
      print('❌ [Gemini] Error listing models: $e');
      return [];
    }
  }

  /// Get a working model name, caching the result
  Future<String> getWorkingModelName() async {
    if (_cachedModelName != null) {
      return _cachedModelName!;
    }

    final availableModels = await listAvailableModels();
    
    // Preferred models in order
    final preferredModels = [
      'gemini-1.5-flash',
      'gemini-1.5-pro',
      'gemini-pro',
      'gemini-1.5-flash-latest',
      'gemini-1.5-pro-latest',
    ];

    // Find first preferred model that's available
    for (final preferred in preferredModels) {
      if (availableModels.contains(preferred)) {
        _cachedModelName = preferred;
        print('✅ [Gemini] Selected model: $preferred');
        return preferred;
      }
    }

    // If none of preferred are available, use first available
    if (availableModels.isNotEmpty) {
      _cachedModelName = availableModels.first;
      print('✅ [Gemini] Using first available model: ${availableModels.first}');
      return availableModels.first;
    }

    // Fallback to gemini-pro if nothing works
    print('⚠️ [Gemini] No models found, using fallback: gemini-pro');
    return 'gemini-pro';
  }

  /// Check if a goal is feasible/achievable
  /// Returns a map with 'feasible' (bool) and 'reason' (String)
  Future<Map<String, dynamic>> checkGoalFeasibility(Goal goal) async {
    try {
      final modelName = await getWorkingModelName();
      print('🔑 [Gemini] Checking feasibility with model: $modelName');

      final model = GenerativeModel(
        model: modelName,
        apiKey: _apiKey,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
        ),
      );

      final prompt = _buildFeasibilityPrompt(goal);
      print('📝 [Gemini] Feasibility check prompt:\n$prompt');

      final content = [Content.text(prompt)];

      print('📤 [Gemini] Sending feasibility check request...');
      final response = await model.generateContent(content);

      final responseText = response.text;
      if (responseText == null) {
        print('⚠️ [Gemini] Empty response, defaulting to feasible');
        return {
          'feasible': true,
          'reason': 'Unable to analyze feasibility. Proceeding with goal creation.',
        };
      }

      print('📥 [Gemini] Feasibility response: $responseText');

      // Parse JSON response
      final json = jsonDecode(responseText) as Map<String, dynamic>;
      final isFeasible = json['feasible'] as bool? ?? true;
      final reason = json['reason'] as String? ?? '';

      print('✅ [Gemini] Goal feasibility: $isFeasible');
      if (reason.isNotEmpty) {
        print('📋 [Gemini] Reason: $reason');
      }

      return {
        'feasible': isFeasible,
        'reason': reason,
      };
    } catch (e) {
      print('❌ [Gemini] Feasibility check error: $e');
      // If check fails, default to feasible to not block user
      return {
        'feasible': true,
        'reason': 'Unable to analyze feasibility. Proceeding with goal creation.',
      };
    }
  }

  String _buildFeasibilityPrompt(Goal goal) {
    final daysUntilDeadline = goal.deadline.difference(DateTime.now()).inDays;
    
    return '''You are a goal-planning expert. Analyze if the following goal is feasible and achievable.

Goal: "${goal.title}"
Description: "${goal.description}"
Deadline: ${goal.deadline.toString().split(' ')[0]} (${daysUntilDeadline} days from now)
Category: ${goal.category.displayName}
Priority: ${goal.priority.displayName}

Consider:
1. Is the goal realistic given the time frame?
2. Is it achievable with reasonable effort?
3. Are there any obvious constraints or challenges?
4. Is the goal well-defined and actionable?

Return a JSON response with this exact format:
{
  "feasible": true or false,
  "reason": "Brief explanation of why it is or isn't feasible (2-3 sentences max)"
}

Only return the JSON, no other text.''';
  }

  /// Generate milestones and tasks using Gemini AI
  /// Automatically detects and uses available models
  Future<DecompositionResult> generateWithGemini(Goal goal) async {
    try {
      // Get a working model name by querying the API
      final modelName = await getWorkingModelName();
      
      print('🔑 [Gemini] Using model: $modelName');
      
      final model = GenerativeModel(
        model: modelName,
        apiKey: _apiKey,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json', // Forces JSON output
        ),
      );

      final prompt = _buildPrompt(goal);
      print('📝 [Gemini] Prompt length: ${prompt.length} characters');
      print('📝 [Gemini] Full prompt:');
      print('─' * 80);
      print(prompt);
      print('─' * 80);
      
      final content = [Content.text(prompt)];

      print('📤 [Gemini] Sending request via SDK...');
      final response = await model.generateContent(content);

      final responseText = response.text;
      if (responseText == null) {
        throw Exception('Empty response from Gemini');
      }

      print('📥 [Gemini] Received response (${responseText.length} chars)');
      print('📥 [Gemini] Response preview: ${responseText.substring(0, responseText.length > 200 ? 200 : responseText.length)}...');

      final result = _parseGeminiResponse(responseText, goal);
      print('✅ [Gemini] Successfully parsed: ${result.milestones.length} milestones, ${result.tasks.length} tasks');
      return result;

    } catch (e, stackTrace) {
      print('❌ [Gemini] SDK Error: $e');
      print('❌ [Gemini] Stack trace: $stackTrace');
      rethrow;
    }
  }

  String _buildPrompt(Goal goal) {
    final deadlineStr = '${goal.deadline.day}/${goal.deadline.month}/${goal.deadline.year}';
    
    return '''You are a productivity and goal-planning expert.

Break the following goal into:
1. 4–6 milestones with clear outcomes
2. Each milestone into 5–7 small actionable tasks
3. Tasks must be completable in one session

Goal: "${goal.title}"
Description: "${goal.description}"
Deadline: "$deadlineStr"
Category: "${goal.category.displayName}"

Return JSON only in this exact format:
{
  "milestones": [
    {
      "title": "Milestone title",
      "description": "Milestone description",
      "targetDate": "YYYY-MM-DD",
      "order": 1,
      "tasks": [
        {
          "title": "Task title",
          "description": "Task description",
          "estimatedDuration": 30,
          "energyRequired": "low|medium|high"
        }
      ]
    }
  ]
}''';
  }

  DecompositionResult _parseGeminiResponse(String responseText, Goal goal) {
    try {
      print('🔍 [Gemini] Parsing response...');
      
      // Clean the response - remove markdown code blocks if present
      String cleanedText = responseText.trim();
      
      // Remove markdown code blocks
      if (cleanedText.startsWith('```json')) {
        cleanedText = cleanedText.substring(7);
      } else if (cleanedText.startsWith('```')) {
        cleanedText = cleanedText.substring(3);
      }
      if (cleanedText.endsWith('```')) {
        cleanedText = cleanedText.substring(0, cleanedText.length - 3);
      }
      cleanedText = cleanedText.trim();
      
      print('🔍 [Gemini] Cleaned text length: ${cleanedText.length}');
      print('🔍 [Gemini] First 500 chars: ${cleanedText.substring(0, cleanedText.length > 500 ? 500 : cleanedText.length)}');

      // Try to find JSON object in the response
      final jsonStart = cleanedText.indexOf('{');
      final jsonEnd = cleanedText.lastIndexOf('}');
      
      if (jsonStart != -1 && jsonEnd != -1 && jsonEnd > jsonStart) {
        cleanedText = cleanedText.substring(jsonStart, jsonEnd + 1);
        print('🔍 [Gemini] Extracted JSON: ${cleanedText.substring(0, cleanedText.length > 200 ? 200 : cleanedText.length)}...');
      }

      final jsonData = jsonDecode(cleanedText) as Map<String, dynamic>;
      
      if (!jsonData.containsKey('milestones')) {
        throw Exception('Response missing "milestones" key');
      }
      
      final milestonesData = jsonData['milestones'] as List<dynamic>;
      print('🔍 [Gemini] Found ${milestonesData.length} milestones in response');

      final milestones = <Milestone>[];
      final allTasks = <Task>[];

      final now = DateTime.now();
      final deadline = goal.deadline;
      final totalDays = deadline.difference(now).inDays;
      final milestoneCount = milestonesData.length;
      final daysPerMilestone = totalDays / milestoneCount;

      for (int i = 0; i < milestonesData.length; i++) {
        final milestoneData = milestonesData[i];
        final milestoneMap = milestoneData as Map<String, dynamic>;
        
        // Calculate target date - distribute evenly between now and deadline
        final targetDate = now.add(Duration(days: ((i + 1) * daysPerMilestone).round()));
        
        final milestone = Milestone(
          id: _uuid.v4(),
          goalId: goal.id,
          title: milestoneMap['title'] as String,
          description: milestoneMap['description'] as String?,
          targetDate: targetDate,
          order: milestoneMap['order'] as int? ?? (i + 1),
          createdAt: DateTime.now(),
        );
        milestones.add(milestone);

        final tasksData = milestoneMap['tasks'] as List<dynamic>;
        for (int i = 0; i < tasksData.length; i++) {
          final taskData = tasksData[i] as Map<String, dynamic>;
          final energyStr = (taskData['energyRequired'] as String).toLowerCase();
          final energy = _parseEnergyRequirement(energyStr);

          final task = Task(
            id: _uuid.v4(),
            milestoneId: milestone.id,
            goalId: goal.id,
            title: taskData['title'] as String,
            description: taskData['description'] as String?,
            estimatedDuration: taskData['estimatedDuration'] as int,
            energyRequired: energy,
            dependencyTaskId: i > 0 ? allTasks.last.id : null,
            order: i + 1,
            createdAt: DateTime.now(),
          );
          allTasks.add(task);
        }
      }

      print('✅ [Gemini] Successfully parsed: ${milestones.length} milestones, ${allTasks.length} tasks');
      
      return DecompositionResult(
        milestones: milestones,
        tasks: allTasks,
      );
    } catch (e, stackTrace) {
      print('❌ [Gemini] Parse error: $e');
      print('❌ [Gemini] Response text was: ${responseText.substring(0, responseText.length > 500 ? 500 : responseText.length)}...');
      print('❌ [Gemini] Stack trace: $stackTrace');
      throw Exception('Failed to parse Gemini response: $e');
    }
  }

  EnergyRequirement _parseEnergyRequirement(String energyStr) {
    switch (energyStr.toLowerCase()) {
      case 'low':
        return EnergyRequirement.low;
      case 'medium':
        return EnergyRequirement.medium;
      case 'high':
        return EnergyRequirement.high;
      default:
        return EnergyRequirement.medium;
    }
  }
}

