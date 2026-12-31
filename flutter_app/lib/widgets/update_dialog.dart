import 'package:material_ui/material_ui.dart';
import '../services/update_service.dart';
import '../theme/pixhub_theme.dart';

Future<void> showPiXUpdateDialog(BuildContext context, AppUpdateInfo info) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _UpdateDialog(info: info),
  );
}

class _UpdateDialog extends StatefulWidget {
  final AppUpdateInfo info;
  const _UpdateDialog({required this.info});

  @override
  State<_UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<_UpdateDialog> {
  bool _downloading = false;
  double _progress = 0;
  String? _error;

  Future<void> _startUpdate() async {
    setState(() {
      _downloading = true;
      _progress = 0;
      _error = null;
    });
    final err = await PiXUpdateService.downloadAndInstallApk(
      widget.info,
      onProgress: (p) {
        if (mounted) setState(() => _progress = p);
      },
    );
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _downloading = false;
        _error = err;
      });
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pct = (_progress * 100).round();

    return AlertDialog(
      backgroundColor: cs.surfaceContainerLowest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: PiXColors.accentOf(context),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'v${widget.info.currentVersion} → v${widget.info.latestVersion}',
              style: PiXType.monoSm(PiXColors.onAccentOf(context)).copyWith(fontSize: 11),
            ),
          ),
          const SizedBox(height: 10),
          Text('Update Available', style: PiXType.headlineMd(cs.onSurface)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 160),
            child: SingleChildScrollView(
              child: Text(widget.info.releaseNotes, style: PiXType.bodyMd(cs.onSurfaceVariant)),
            ),
          ),
          if (_downloading) ...[
            const SizedBox(height: 18),
            LinearProgressIndicator(
              value: _progress > 0 ? _progress : null,
              color: PiXColors.accentOf(context),
              backgroundColor: cs.surfaceContainer,
              borderRadius: BorderRadius.circular(999),
              minHeight: 8,
            ),
            const SizedBox(height: 8),
            Text(
              _progress > 0 ? 'Downloading update… $pct%' : 'Preparing download…',
              style: PiXType.monoSm(cs.onSurfaceVariant),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: PiXType.bodySm(cs.error)),
          ],
        ],
      ),
      actions: [
        if (!_downloading)
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later'),
          ),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: PiXColors.accentOf(context),
            foregroundColor: PiXColors.onAccentOf(context),
            shape: const StadiumBorder(),
          ),
          onPressed: _downloading ? null : _startUpdate,
          icon: const Icon(Icons.system_update, size: 18),
          label: Text(_downloading ? 'Downloading…' : 'Download & Install'),
        ),
      ],
    );
  }
}
