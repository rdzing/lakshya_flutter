import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_ll_up/models/api_config_model.dart';
import 'package:flutter_ll_up/services/api_management_service.dart';

class ApiManagementDashboardScreen extends StatefulWidget {
  const ApiManagementDashboardScreen({super.key});

  @override
  State<ApiManagementDashboardScreen> createState() =>
      _ApiManagementDashboardScreenState();
}

class _ApiManagementDashboardScreenState
    extends State<ApiManagementDashboardScreen> {
  final ApiManagementService _apiService = ApiManagementService();
  List<ApiConfig> _apiConfigs = [];
  Map<String, ApiUsageStats> _usageStats = {};
  bool _isLoading = true;
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadApiConfigurations();
  }

  Future<void> _loadApiConfigurations() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final configs = await _apiService.getAllApiConfigs();
      final Map<String, ApiUsageStats> stats = {};

      for (final config in configs) {
        final usage = await _apiService.getApiUsageStats(config.id);
        if (usage != null) {
          stats[config.id] = usage;
        }
      }

      setState(() {
        _apiConfigs = configs;
        _usageStats = stats;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading API configurations: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Management Dashboard'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadApiConfigurations,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.of(context).pushReplacementNamed('/');
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  Container(
                    color: Colors.orange.shade50,
                    child: const TabBar(
                      labelColor: Colors.orange,
                      unselectedLabelColor: Colors.grey,
                      indicatorColor: Colors.orange,
                      tabs: [
                        Tab(icon: Icon(Icons.storage), text: 'Supabase'),
                        Tab(
                          icon: Icon(Icons.memory),
                          text: 'Google AI (Genkit)',
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [_buildSupabaseTab(), _buildGoogleAITab()],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSupabaseTab() {
    final config = _apiConfigs.firstWhere(
      (c) => c.id == 'supabase_api',
      orElse: () => ApiConfig(
        id: 'supabase_api',
        name: 'Supabase API',
        description: 'Database and storage backend for the application',
        keyName: 'SUPABASE_ANON_KEY',
        currentKey: '',
        baseUrl: '',
        isActive: true,
        lastUpdated: DateTime.now(),
        usedInFiles: [],
      ),
    );
    final urlController = TextEditingController(text: config.baseUrl ?? '');
    final keyController = TextEditingController(text: config.currentKey);
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Supabase API',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: urlController,
                decoration: const InputDecoration(labelText: 'Supabase URL'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: keyController,
                decoration: const InputDecoration(
                  labelText: 'Supabase Anon Key',
                ),
                obscureText: true,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  await _updateApiKey(
                    config.copyWith(
                      baseUrl: urlController.text,
                      currentKey: keyController.text,
                    ),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Supabase API updated!')),
                  );
                },
                child: const Text('Update Supabase API'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGoogleAITab() {
    final config = _apiConfigs.firstWhere(
      (c) => c.id == 'google_genkit_api',
      orElse: () => ApiConfig(
        id: 'google_genkit_api',
        name: 'Google AI (Genkit API)',
        description:
            'Google Generative AI for Speech-to-Text, Text-to-Speech, and Educational Report Generation',
        keyName: 'GOOGLE_GENKIT_API_KEY',
        currentKey: '',
        baseUrl: '',
        isActive: true,
        lastUpdated: DateTime.now(),
        usedInFiles: [],
      ),
    );
    final keyController = TextEditingController(text: config.currentKey);
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Google AI (Genkit API)',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: keyController,
                decoration: const InputDecoration(labelText: 'Genkit API Key'),
                obscureText: true,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  await _updateApiKey(
                    config.copyWith(currentKey: keyController.text),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Google Genkit API updated!')),
                  );
                },
                child: const Text('Update Genkit API'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUsageStatsTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: _apiConfigs.length,
      itemBuilder: (context, index) {
        final config = _apiConfigs[index];
        final stats = _usageStats[config.id];

        return Card(
          margin: const EdgeInsets.only(bottom: 16.0),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  config.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                if (stats != null) ...[
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Total Calls',
                          stats.totalCalls.toString(),
                          Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildStatCard(
                          'Success Rate',
                          '${((stats.successfulCalls / stats.totalCalls) * 100).toStringAsFixed(1)}%',
                          Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Failed Calls',
                          stats.failedCalls.toString(),
                          Colors.red,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildStatCard(
                          'Avg Response',
                          '${stats.averageResponseTime.toStringAsFixed(2)}s',
                          Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Last Used: ${_formatDateTime(stats.lastUsed)}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ] else ...[
                  const Text('No usage statistics available'),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLogsTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: _apiConfigs.length,
      itemBuilder: (context, index) {
        final config = _apiConfigs[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 16.0),
          child: ExpansionTile(
            title: Text(config.name),
            subtitle: Text('View recent API calls'),
            children: [
              FutureBuilder<List<String>>(
                future: _apiService.getApiLogs(config.id),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text('Error loading logs: ${snapshot.error}'),
                    );
                  }

                  final logs = snapshot.data ?? [];
                  return Container(
                    height: 200,
                    padding: const EdgeInsets.all(16.0),
                    child: ListView.builder(
                      itemCount: logs.length,
                      itemBuilder: (context, logIndex) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4.0),
                          child: Text(
                            logs[logIndex],
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(child: Text(value)),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(title, style: TextStyle(fontSize: 12, color: color)),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _updateApiKey(ApiConfig config) async {
    final controller = TextEditingController(text: config.currentKey);

    final newKey = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Update ${config.name} Key'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Enter the new API key for ${config.name}:'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'New API Key',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Update'),
          ),
        ],
      ),
    );

    if (newKey != null && newKey.isNotEmpty && newKey != config.currentKey) {
      final success = await _apiService.updateApiKey(config.id, newKey);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${config.name} key updated successfully!')),
        );
        _loadApiConfigurations();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update ${config.name} key')),
        );
      }
    }
  }

  Future<void> _testApiConnection(String apiId) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('Testing API connection...'),
          ],
        ),
      ),
    );

    final success = await _apiService.testApiConnection(apiId);
    Navigator.of(context).pop(); // Close loading dialog

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(success ? 'Connection Successful' : 'Connection Failed'),
        content: Text(
          success
              ? 'The API connection is working correctly.'
              : 'Failed to connect to the API. Please check the API key and try again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _copyToClipboard(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('API key copied to clipboard')),
    );
  }
}
