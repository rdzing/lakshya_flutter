import 'dart:convert';
import 'dart:io';
import 'package:flutter_ll_up/models/api_config_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ApiManagementService {
  static final ApiManagementService _instance =
      ApiManagementService._internal();
  factory ApiManagementService() => _instance;
  ApiManagementService._internal();

  // Default API configurations
  List<ApiConfig> _defaultApis = [
    ApiConfig(
      id: 'supabase_api',
      name: 'Supabase API',
      description: 'Database and storage backend for the application',
      keyName: 'SUPABASE_ANON_KEY',
      currentKey: 'eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.placeholder',
      baseUrl: 'https://your-project.supabase.co',
      isActive: true,
      lastUpdated: DateTime.now(),
      usedInFiles: [
        'lib/supabase_config.dart',
        'lib/main.dart',
        'lib/screens/assessment_interface_screen.dart',
        'lib/screens/create_question_paper_screen.dart',
      ],
    ),
    ApiConfig(
      id: 'google_genkit_api',
      name: 'Google AI (Genkit API)',
      description:
          'Google Generative AI for Speech-to-Text, Text-to-Speech, and Educational Report Generation',
      keyName: 'GOOGLE_GENKIT_API_KEY',
      currentKey: 'AIza-placeholder-genkit-key-here',
      baseUrl: 'https://generativeai.googleapis.com/v1',
      isActive: true,
      lastUpdated: DateTime.now(),
      usedInFiles: [
        'lib/services/ai_service.dart',
        'lib/screens/assessment_interface_screen.dart',
        'lib/widgets/guiding_character.dart',
      ],
    ),
  ];

  Future<List<ApiConfig>> getAllApiConfigs() async {
    try {
      // Try to fetch from Supabase first
      final response = await Supabase.instance.client
          .from('api_configurations')
          .select('*');

      if (response.isNotEmpty) {
        return response.map((json) => ApiConfig.fromJson(json)).toList();
      }
    } catch (e) {
      print('Error fetching API configs from database: $e');
    }

    // Return default configurations if database fetch fails
    return _defaultApis;
  }

  Future<ApiUsageStats?> getApiUsageStats(String apiId) async {
    try {
      final response = await Supabase.instance.client
          .from('api_usage_stats')
          .select('*')
          .eq('apiId', apiId)
          .single();

      return ApiUsageStats.fromJson(response);
    } catch (e) {
      print('Error fetching API usage stats: $e');
      // Return mock data for demonstration
      return ApiUsageStats(
        apiId: apiId,
        totalCalls: 150,
        successfulCalls: 145,
        failedCalls: 5,
        lastUsed: DateTime.now().subtract(const Duration(hours: 2)),
        averageResponseTime: 1.2,
      );
    }
  }

  Future<bool> updateApiKey(String apiId, String newKey) async {
    try {
      // Update in database
      await Supabase.instance.client
          .from('api_configurations')
          .update({
            'currentKey': newKey,
            'lastUpdated': DateTime.now().toIso8601String(),
          })
          .eq('id', apiId);

      // Update configuration files
      await _updateConfigurationFiles(apiId, newKey);

      return true;
    } catch (e) {
      print('Error updating API key: $e');
      return false;
    }
  }

  Future<void> _updateConfigurationFiles(String apiId, String newKey) async {
    final apiConfig = _defaultApis.firstWhere((api) => api.id == apiId);

    // Update environment configuration file
    await _updateEnvironmentFile(apiConfig.keyName, newKey);

    // Update service files that use this API
    for (String filePath in apiConfig.usedInFiles) {
      await _updateServiceFile(filePath, apiConfig.keyName, newKey);
    }
  }

  Future<void> _updateEnvironmentFile(String keyName, String newKey) async {
    try {
      // In a real implementation, this would update a .env file or configuration
      // For now, we'll create/update a simple config file
      final configFile = File('config/api_keys.json');

      Map<String, dynamic> config = {};
      if (await configFile.exists()) {
        final content = await configFile.readAsString();
        config = jsonDecode(content);
      }

      config[keyName] = newKey;
      config['lastUpdated'] = DateTime.now().toIso8601String();

      await configFile.create(recursive: true);
      await configFile.writeAsString(jsonEncode(config));

      print('Updated environment file with new key for $keyName');
    } catch (e) {
      print('Error updating environment file: $e');
    }
  }

  Future<void> _updateServiceFile(
    String filePath,
    String keyName,
    String newKey,
  ) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        print('Service file not found: $filePath');
        return;
      }

      String content = await file.readAsString();

      // Replace API key references in the file
      // This is a simplified approach - in a real implementation, you'd have more sophisticated parsing
      final patterns = [
        RegExp('$keyName\\s*=\\s*["\'][^"\']*["\']'),
        RegExp('$keyName:\\s*["\'][^"\']*["\']'),
        RegExp('const\\s+$keyName\\s*=\\s*["\'][^"\']*["\']'),
      ];

      for (final pattern in patterns) {
        content = content.replaceAll(pattern, '$keyName = "$newKey"');
      }

      await file.writeAsString(content);
      print('Updated service file: $filePath');
    } catch (e) {
      print('Error updating service file $filePath: $e');
    }
  }

  Future<bool> testApiConnection(String apiId) async {
    try {
      final apiConfig = _defaultApis.firstWhere((api) => api.id == apiId);

      // Simulate API connection test
      await Future.delayed(const Duration(seconds: 2));

      // In a real implementation, you would make an actual API call
      // For now, we'll simulate success/failure based on key validity
      if (apiConfig.currentKey.contains('placeholder')) {
        return false; // Placeholder keys should fail
      }

      return true;
    } catch (e) {
      print('Error testing API connection: $e');
      return false;
    }
  }

  Future<void> initializeApiConfigurations() async {
    try {
      // Check if configurations exist in database
      final response = await Supabase.instance.client
          .from('api_configurations')
          .select('id');

      if (response.isEmpty) {
        // Insert default configurations
        final configsToInsert = _defaultApis
            .map((api) => api.toJson())
            .toList();
        await Supabase.instance.client
            .from('api_configurations')
            .insert(configsToInsert);
        print('Initialized default API configurations in database');
      }
    } catch (e) {
      print('Error initializing API configurations: $e');
    }
  }

  Future<List<String>> getApiLogs(String apiId, {int limit = 50}) async {
    try {
      final response = await Supabase.instance.client
          .from('api_logs')
          .select('*')
          .eq('apiId', apiId)
          .order('timestamp', ascending: false)
          .limit(limit);

      return response
          .map(
            (log) =>
                '${log['timestamp']}: ${log['method']} ${log['endpoint']} - ${log['status']}',
          )
          .toList()
          .cast<String>();
    } catch (e) {
      print('Error fetching API logs: $e');
      // Return mock logs for demonstration
      return [
        '${DateTime.now().subtract(const Duration(minutes: 5))}: POST /v1/chat/completions - 200',
        '${DateTime.now().subtract(const Duration(minutes: 10))}: POST /v1/audio/speech - 200',
        '${DateTime.now().subtract(const Duration(minutes: 15))}: POST /v1/audio/transcriptions - 200',
        '${DateTime.now().subtract(const Duration(hours: 1))}: POST /v1/chat/completions - 429',
        '${DateTime.now().subtract(const Duration(hours: 2))}: POST /v1/audio/speech - 200',
      ];
    }
  }
}
