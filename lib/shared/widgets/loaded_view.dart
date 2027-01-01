import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/core/errors/error_handler.dart';
import 'package:kiraya_central/shared/widgets/app_error_widget.dart';
import 'package:kiraya_central/shared/widgets/app_loading_indicator.dart';

/// A page that is one call to the server: a shimmer placeholder, then [builder], or what
/// went wrong with a retry. Pulling down loads it again, so [builder] must
/// return something that scrolls.
class LoadedView<T> extends StatefulWidget {
  const LoadedView({super.key, required this.load, required this.builder});

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;

  @override
  State<LoadedView<T>> createState() => _LoadedViewState<T>();
}

class _LoadedViewState<T> extends State<LoadedView<T>> {
  late Future<T> _data = widget.load();

  Future<void> _reload() async {
    final next = widget.load();
    setState(() => _data = next);
    try {
      await next;
    } catch (_) {
      // Shown by the builder below.
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
        future: _data,
        builder: (context, answer) {
          if (answer.hasError && answer.connectionState == ConnectionState.done) {
            return AppErrorWidget(
              subtitle: messageFor(answer.error!),
              onRetry: _reload,
            );
          }
          if (!answer.hasData) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 20),
                ShimmerLoading(
                  child: Container(
                    height: 28,
                    width: 200,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ShimmerLoading(
                  child: Container(
                    height: 180,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ShimmerLoading(
                  child: Container(
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ShimmerLoading(
                  child: Container(
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                ),
              ],
            );
          }
          return RefreshIndicator(
            onRefresh: _reload,
            child: widget.builder(context, answer.data as T),
          );
        },
      );
}
