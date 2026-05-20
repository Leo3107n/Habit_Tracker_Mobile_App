import 'package:flutter/material.dart';
import 'primary_button.dart';

class EmptyState extends StatelessWidget {
  final VoidCallback onCreateHabit;

  const EmptyState({super.key, required this.onCreateHabit});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.track_changes,
            size: 80,
            color: Color(0xFF6C63FF),
          ),

          const SizedBox(height: 16),

          const Text(
            "No habits yet",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            "Start building better routines today 🚀",
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 20),

          PrimaryButton(
            text: "Create Habit",
            onPressed: onCreateHabit,
          ),
        ],
      ),
    );
  }
}