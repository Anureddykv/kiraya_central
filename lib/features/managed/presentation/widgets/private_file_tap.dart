import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/core/services/private_files.dart';
import 'package:kiraya_central/shared/widgets/app_top_notification.dart';

/// Opens a private file when tapped, with a spinner over [child] until it is here.
class PrivateFileTap extends StatefulWidget {
  const PrivateFileTap({super.key, required this.url, required this.name, required this.child});

  final String url;
  final String name;
  final Widget child;

  @override
  State<PrivateFileTap> createState() => _PrivateFileTapState();
}

class _PrivateFileTapState extends State<PrivateFileTap> {
  bool _busy = false;

  Future<void> _open() async {
    setState(() => _busy = true);
    final problem = await openPrivateFile(widget.url, name: widget.name);
    if (!mounted) return;
    setState(() => _busy = false);
    if (problem != null) showTopError(context, problem);
  }

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'Open ${widget.name}',
        child: InkWell(
          onTap: _busy ? null : _open,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(opacity: _busy ? 0.4 : 1, child: widget.child),
              if (_busy)
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
        ),
      );
}
