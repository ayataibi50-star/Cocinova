import 'package:flutter/material.dart';

import '../../customization/customization_wizard_screen.dart';

/// Kept for compatibility — opens the customization wizard.
class NewRequestScreen extends StatelessWidget {
  const NewRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomizationWizardScreen();
  }
}
