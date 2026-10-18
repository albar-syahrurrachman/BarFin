import 'package:flutter/material.dart';

class AnnouncementDialog extends StatelessWidget {
  const AnnouncementDialog({
    required this.announcement,
    required this.onLaunchAction,
    super.key,
  });

  final Map<String, dynamic> announcement;
  final Future<bool> Function(String url) onLaunchAction;

  String get _type => announcement['type']?.toString() ?? 'info';

  IconData get _icon {
    switch (_type) {
      case 'update':
        return Icons.rocket_launch_rounded;
      case 'maintenance':
        return Icons.build_rounded;
      case 'bugfix':
        return Icons.verified_user_rounded;
      default:
        return Icons.campaign_rounded;
    }
  }

  String get _typeLabel {
    switch (_type) {
      case 'update':
        return 'PEMBARUAN APLIKASI';
      case 'maintenance':
        return 'PEMELIHARAAN SISTEM';
      case 'bugfix':
        return 'PERBAIKAN BUG';
      default:
        return 'INFORMASI BARFIN';
    }
  }

  @override
  Widget build(BuildContext context) {
    final actionUrl = announcement['action_url']?.toString();
    final actionLabel = announcement['action_label']?.toString().trim();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 620),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1E3A8A).withValues(alpha: 0.25),
              blurRadius: 32,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Icon(_icon, color: Colors.white, size: 34),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _typeLabel,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.82),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    announcement['title']?.toString() ?? 'Pengumuman BarFin',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      height: 1.25,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    announcement['message']?.toString() ?? '',
                    style: const TextStyle(
                      color: Color(0xFF475569),
                      fontSize: 14,
                      height: 1.65,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (actionUrl != null && actionUrl.isNotEmpty) ...[
                    FilledButton.icon(
                      onPressed: () async {
                        final opened = await onLaunchAction(actionUrl);
                        if (opened && context.mounted) {
                          Navigator.of(context).pop();
                        }
                      },
                      icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      label: Text(
                        actionLabel == null || actionLabel.isEmpty
                            ? 'Buka Tautan'
                            : actionLabel,
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF1E3A8A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF64748B),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Tutup / Nanti Saja'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
