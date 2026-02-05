import 'package:flutter/material.dart';
import 'package:mhpsc/core/theme/app_palette.dart';

/// Loading state widget displayed while fetching sites
class LoadingStateWidget extends StatelessWidget {
  const LoadingStateWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: Column(
          children: [
            CircularProgressIndicator(color: Palette.primary, strokeWidth: 3),
            const SizedBox(height: 16),
            const Text(
              'Loading sites...',
              style: TextStyle(fontSize: 14, color: Palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
