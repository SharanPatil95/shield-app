import 'package:flutter/material.dart';
import '../services/call_blocker_service.dart';
import '../models/blocked_call.dart';
import '../widgets/shield_status_card.dart';
import '../widgets/stat_card.dart';
import '../widgets/call_tile.dart';
import '../widgets/toggle_row.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final _service = CallBlockerService.instance;
  bool _hasPermission = false;
  bool _isDefault = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkStatus();
    }
  }

  Future<void> _checkStatus() async {
    final perm = await _service.hasPermissions();
    final def = await _service.isDefaultScreeningApp();
    await _service.refreshBlockedCalls();
    if (mounted) setState(() { _hasPermission = perm; _isDefault = def; });
  }

  @override
  Widget build(BuildContext context) {
    final settings = _service.settings;
    final stats = _service.getStats();
    final recentCalls = _service.blockedCalls.take(5).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _checkStatus,
          child: ListView(
            padding: const EdgeInsets.all(0),
            children: [
              _buildHeader(),
              const SizedBox(height: 12),

              if (!_hasPermission || !_isDefault) _buildPermissionBanner(),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ShieldStatusCard(
                  enabled: settings.shieldEnabled,
                  onToggle: (val) async {
                    await _service.updateSettings(settings.copyWith(shieldEnabled: val));
                    setState(() {});
                  },
                ),
              ),

              const SizedBox(height: 12),

              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(child: StatCard(label: 'Scams', value: stats['scam']!, color: const Color(0xFFA32D2D))),
                    const SizedBox(width: 10),
                    Expanded(child: StatCard(label: 'Promos', value: stats['promo']!, color: const Color(0xFF854F0B))),
                    const SizedBox(width: 10),
                    Expanded(child: StatCard(label: 'Robocalls', value: stats['robo']!, color: const Color(0xFF534AB7))),
                  ],
                ),
              ),

              const SizedBox(height: 12),
              Container(
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 14, 16, 8),
                      child: Text('Block categories', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
                    ),
                    ToggleRow(
                      icon: Icons.shield_outlined,
                      iconColor: const Color(0xFFA32D2D),
                      iconBg: const Color(0xFFFCEBEB),
                      title: 'Scam calls',
                      subtitle: 'Fraud, impersonation, phishing',
                      value: settings.blockScam,
                      onChanged: (v) async { await _service.updateSettings(settings.copyWith(blockScam: v)); setState(() {}); },
                    ),
                    ToggleRow(
                      icon: Icons.campaign_outlined,
                      iconColor: const Color(0xFF854F0B),
                      iconBg: const Color(0xFFFAEEDA),
                      title: 'Promotional calls',
                      subtitle: 'Sales, offers, telemarketing',
                      value: settings.blockPromo,
                      onChanged: (v) async { await _service.updateSettings(settings.copyWith(blockPromo: v)); setState(() {}); },
                    ),
                    ToggleRow(
                      icon: Icons.smart_toy_outlined,
                      iconColor: const Color(0xFF185FA5),
                      iconBg: const Color(0xFFE6F1FB),
                      title: 'Robocalls',
                      subtitle: 'Automated & pre-recorded calls',
                      value: settings.blockRobo,
                      onChanged: (v) async { await _service.updateSettings(settings.copyWith(blockRobo: v)); setState(() {}); },
                    ),
                    ToggleRow(
                      icon: Icons.help_outline,
                      iconColor: const Color(0xFF534AB7),
                      iconBg: const Color(0xFFEEEDFE),
                      title: 'Unknown numbers',
                      subtitle: 'Unidentified callers',
                      value: settings.blockUnknown,
                      onChanged: (v) async { await _service.updateSettings(settings.copyWith(blockUnknown: v)); setState(() {}); },
                      showDivider: false,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),
              if (recentCalls.isNotEmpty) ...[
                Container(
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Recent blocked calls', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                            Text('${stats['total']} total', style: const TextStyle(fontSize: 13, color: Color(0xFF185FA5))),
                          ],
                        ),
                      ),
                      ...recentCalls.map((call) => CallTile(call: call)),
                    ],
                  ),
                ),
              ] else ...[
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(32),
                  child: const Column(
                    children: [
                      Icon(Icons.check_circle_outline, size: 48, color: Color(0xFF1D9E75)),
                      SizedBox(height: 12),
                      Text('No blocked calls yet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                      SizedBox(height: 4),
                      Text('Shield is watching over your calls', style: TextStyle(fontSize: 13, color: Colors.grey)),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Shield', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFF042C53))),
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F0),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.notifications_none, size: 20, color: Color(0xFF1A1A1A)),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFAEEDA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEF9F27), width: 0.5),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_outlined, color: Color(0xFF854F0B), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              !_hasPermission ? 'Grant permissions to enable call blocking' : 'Set Shield as default call screener',
              style: const TextStyle(fontSize: 13, color: Color(0xFF633806)),
            ),
          ),
          GestureDetector(
            onTap: () async {
              if (!_hasPermission) await _service.requestPermissions();
              else await _service.requestDefaultScreeningApp();
              await Future.delayed(const Duration(seconds: 1));
              _checkStatus();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF854F0B),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('Fix', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}
