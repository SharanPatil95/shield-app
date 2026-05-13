import 'package:shared_preferences/shared_preferences.dart';

class ShieldSettings {
  bool shieldEnabled;
  bool blockScam;
  bool blockPromo;
  bool blockRobo;
  bool blockUnknown;
  Set<String> allowlist;

  ShieldSettings({
    this.shieldEnabled = true,
    this.blockScam = true,
    this.blockPromo = true,
    this.blockRobo = true,
    this.blockUnknown = false,
    Set<String>? allowlist,
  }) : allowlist = allowlist ?? {};

  factory ShieldSettings.fromPrefs(SharedPreferences prefs) {
    return ShieldSettings(
      shieldEnabled: prefs.getBool('shieldEnabled') ?? true,
      blockScam: prefs.getBool('blockScam') ?? true,
      blockPromo: prefs.getBool('blockPromo') ?? true,
      blockRobo: prefs.getBool('blockRobo') ?? true,
      blockUnknown: prefs.getBool('blockUnknown') ?? false,
      allowlist: (prefs.getStringList('allowlist') ?? []).toSet(),
    );
  }

  void saveToPrefs(SharedPreferences prefs) {
    prefs.setBool('shieldEnabled', shieldEnabled);
    prefs.setBool('blockScam', blockScam);
    prefs.setBool('blockPromo', blockPromo);
    prefs.setBool('blockRobo', blockRobo);
    prefs.setBool('blockUnknown', blockUnknown);
    prefs.setStringList('allowlist', allowlist.toList());
  }

  ShieldSettings copyWith({
    bool? shieldEnabled,
    bool? blockScam,
    bool? blockPromo,
    bool? blockRobo,
    bool? blockUnknown,
    Set<String>? allowlist,
  }) {
    return ShieldSettings(
      shieldEnabled: shieldEnabled ?? this.shieldEnabled,
      blockScam: blockScam ?? this.blockScam,
      blockPromo: blockPromo ?? this.blockPromo,
      blockRobo: blockRobo ?? this.blockRobo,
      blockUnknown: blockUnknown ?? this.blockUnknown,
      allowlist: allowlist ?? Set.from(this.allowlist),
    );
  }
}
