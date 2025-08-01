import 'package:flutter/material.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Lakshya Leap",
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
              ),
              Text(
                "Your Interactive Assessment Platform",
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 48.0),
              Text(
                "Who are you?",
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.orangeAccent,
                    ),
              ),
              const SizedBox(height: 24.0),
              _buildRoleCard(
                context,
                "SCERT Admin",
                "Create and manage question papers, oversee assessment standards, and analyze overall educational outcomes.",
                Icons.people,
                () => Navigator.of(context).pushNamed("/admin_login"),
              ),
              const SizedBox(height: 16.0),
              _buildRoleCard(
                context,
                "Teacher",
                "Conduct student assessments, track progress, and generate insightful performance reports for your class.",
                Icons.school,
                () => Navigator.of(context).pushNamed("/teacher_login"),
              ),
              const SizedBox(height: 16.0),
              _buildRoleCard(
                context,
                "API Management",
                "Manage API keys, monitor API usage, and configure system integrations for optimal performance.",
                Icons.api,
                () => Navigator.of(context).pushNamed("/api_management_login"),
              ),
              const SizedBox(height: 48.0),
              Text(
                "© ${DateTime.now().year} Lakshya Leap. Nurturing potential, one leap at a time.",
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard(
    BuildContext context,
    String roleName,
    String description,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.0),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Icon(
                icon,
                size: 60.0,
                color: Theme.of(context).primaryColor,
              ),
              const SizedBox(height: 16.0),
              Text(
                roleName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8.0),
              Text(
                description,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}


