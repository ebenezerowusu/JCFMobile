import 'package:flutter/material.dart';
import 'package:jcf_ui/jcf_ui.dart';

/// The frame every settings screen shares (design 21): a back arrow, a
/// title and a scrolling column on the sky background.
class SettingsScaffold extends StatelessWidget {
  const SettingsScaffold({
    super.key,
    required this.title,
    required this.children,
    this.bottom,
  });

  final String title;
  final List<Widget> children;

  /// Pinned under the list (a primary action).
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JcfColors.sky50,
      appBar: AppBar(
        backgroundColor: JcfColors.sky50,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: JcfColors.ink900,
        title: Text(title, style: JcfText.appBar),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: children,
        ),
      ),
      bottomNavigationBar: bottom == null
          ? null
          : SafeArea(
              // Sized to the button, not to the space a bottom bar may take.
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: bottom,
                  ),
                ],
              ),
            ),
    );
  }
}

void settingsSnack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
