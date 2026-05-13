import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/blocked_call.dart';

class CallTile extends StatelessWidget {
  final BlockedCall call;
  final bool showActions;

  const CallTile({super.key, required this.call, this.showActions = false});

  @override
  Widget build(BuildContext context) {
    final (bgColor, iconColor, icon) = _typeStyle(call.type);

    return Container(
      color: Colors.white,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: bgColor,
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(call.label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
        subtitle: Text(call.number, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(call.typeLabel, style: TextStyle(fontSize: 11, color: iconColor, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 4),
            Text(_formatTime(call.timestamp), style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  (Color, Color, IconData) _typeStyle(CallType type) {
    switch (type) {
      case CallType.scam: return (const Color(0xFFFCEBEB), const Color(0xFFA32D2D), Icons.shield_outlined);
      case CallType.promo: return (const Color(0xFFFAEEDA), const Color(0xFF854F0B), Icons.campaign_outlined);
      case CallType.robocall: return (const Color(0xFFEEEDFE), const Color(0xFF534AB7), Icons.smart_toy_outlined);
      case CallType.unknown: return (const Color(0xFFF1EFE8), const Color(0xFF5F5E5A), Icons.help_outline);
      case CallType.safe: return (const Color(0xFFEAF3DE), const Color(0xFF3B6D11), Icons.check_circle_outline);
    }
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return DateFormat('MMM d').format(dt);
  }
}
