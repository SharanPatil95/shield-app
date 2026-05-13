// lib/widgets/shield_status_card.dart
import 'package:flutter/material.dart';

class ShieldStatusCard extends StatelessWidget {
  final bool enabled;
  final ValueChanged<bool> onToggle;

  const ShieldStatusCard({super.key, required this.enabled, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: enabled ? const Color(0xFF042C53) : const Color(0xFF444441),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            enabled ? Icons.shield : Icons.shield_outlined,
            color: enabled ? const Color(0xFF5DCAA5) : Colors.grey,
            size: 44,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  enabled ? 'Protection active' : 'Protection off',
                  style: TextStyle(fontSize: 13, color: enabled ? const Color(0xFF9FE1CB) : Colors.grey),
                ),
                const SizedBox(height: 2),
                Text(
                  enabled ? 'Blocking scam calls' : 'Shield disabled',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                ),
              ],
            ),
          ),
          Switch(
            value: enabled,
            onChanged: onToggle,
            activeColor: const Color(0xFF1D9E75),
            trackColor: MaterialStateProperty.resolveWith((states) =>
              states.contains(MaterialState.selected) ? const Color(0xFF1D9E75).withOpacity(0.4) : Colors.grey.withOpacity(0.3)),
          ),
        ],
      ),
    );
  }
}
