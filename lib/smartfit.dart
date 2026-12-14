import 'package:flutter/material.dart';
import 'controllers/smartfit_controller.dart';
import 'screens/account_screen.dart';
import 'screens/exercises_screen.dart';
import 'screens/home_screen.dart';
import 'screens/plan_screen.dart';
import 'screens/training_screen.dart';
import 'widgets/bottom_navigation.dart';

class SmartFit extends StatefulWidget {
  final SmartFitController controller;
  final Future<void> Function() onSignOut;
  final bool remote;
  const SmartFit({super.key, required this.controller, required this.onSignOut, required this.remote});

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
          
          return Scaffold(
            body: SafeArea(
                child: [
                        HomeScreen(controller: controller),
                        TrainingScreen(controller: controller),
                        PlanScreen(controller: controller),
                        ExercisesScreen(controller: controller),
                        AccountScreen(controller: controller, onSignOut: widget.onSignOut, remote: widget.remote)
                      ][controller.tab]),
            bottomNavigationBar: BottomNavigation(
                    selectedIndex: controller.tab,
                    onSelected: controller.setTab),
          );
        });
  }
}
