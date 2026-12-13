import 'package:flutter/material.dart';
import 'controllers/smartfit_controller.dart';
import 'screens/account_screen.dart';
import 'screens/exercises_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/plan_screen.dart';
import 'screens/training_screen.dart';
import 'widgets/bottom_navigation.dart';

class SmartFit extends StatefulWidget {
  final SmartFitController controller;
  const SmartFit({super.key, required this.controller});

  @override
  State<SmartFit> createState() => _SmartFitState();
}

class _SmartFitState extends State<SmartFit> {
  @override
  void dispose() {
    widget.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          final signedIn = controller.profile != null;
          return Scaffold(
            body: SafeArea(
                child: !signedIn
                    ? OnboardingScreen(onSave: controller.saveProfile)
                    : [
                        HomeScreen(controller: controller),
                        TrainingScreen(controller: controller),
                        PlanScreen(controller: controller),
                        ExercisesScreen(controller: controller),
                        AccountScreen(controller: controller)
                      ][controller.tab]),
            bottomNavigationBar: !signedIn
                ? null
                : BottomNavigation(
                    selectedIndex: controller.tab,
                    onSelected: controller.setTab),
          );
        });
  }
}
