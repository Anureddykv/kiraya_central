import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';

/// Temporary body used by every screen: shows the screen name in the centre.
/// The small button (bottom-right) opens a list to jump to any screen.
/// Remove this widget when the real UI is built.
class ScreenPlaceholder extends StatelessWidget {
  const ScreenPlaceholder({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.small(
        heroTag: null,
        tooltip: 'All screens',
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          builder: (sheetContext) => SafeArea(
            child: ListView(
              children: [
                for (final entry in kDevScreenRoutes.entries)
                  ListTile(
                    dense: true,
                    title: Text(entry.key),
                    subtitle: Text(entry.value),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      context.go(entry.value);
                    },
                  ),
              ],
            ),
          ),
        ),
        child: const Icon(Icons.apps),
      ),
    );
  }
}