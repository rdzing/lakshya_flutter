import 'package:flutter/material.dart';
import 'package:flutter_ll_up/screens/create_question_paper_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SCERT Admin Dashboard')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Welcome, SCERT Admin! This is your dashboard.'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const CreateQuestionPaperScreen(),
                  ),
                );
              },
              child: const Text('Create Question Paper'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushNamed('/question_paper_list');
              },
              child: const Text('View Question Papers'),
            ),
          ],
        ),
      ),
    );
  }
}
