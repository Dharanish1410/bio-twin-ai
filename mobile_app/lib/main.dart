import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/platform/platform_impl.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BioTwinApp());
}

class BioTwinTokens {
  static const teal = Color(0xFF0F5C63);
  static const leafGreen = Color(0xFF2E9E4F);
  static const lime = Color(0xFFB6E34A);
  static const mist = Color(0xFFF3FAF0);
  static const ink = Color(0xFF10231F);
  static const coral = Color(0xFFE4572E);
}

class BioTwinApp extends StatefulWidget {
  const BioTwinApp({super.key});

  @override
  State<BioTwinApp> createState() => _BioTwinAppState();
}

class _BioTwinAppState extends State<BioTwinApp> {
  bool _isTamil = false;
  ThemeMode _themeMode = ThemeMode.light;

  @override
  Widget build(BuildContext context) {
    final lightScheme = ColorScheme.fromSeed(
      seedColor: BioTwinTokens.teal,
      primary: BioTwinTokens.teal,
      secondary: BioTwinTokens.leafGreen,
      surface: BioTwinTokens.mist,
      error: BioTwinTokens.coral,
    );

    final darkScheme = ColorScheme.fromSeed(
      seedColor: BioTwinTokens.teal,
      brightness: Brightness.dark,
      primary: BioTwinTokens.lime,
      secondary: BioTwinTokens.leafGreen,
      surface: BioTwinTokens.ink,
      error: BioTwinTokens.coral,
    );

    return MaterialApp(
      title: 'BIO TWIN AI',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: lightScheme,
        scaffoldBackgroundColor: BioTwinTokens.mist,
        textTheme: GoogleFonts.interTextTheme(),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: darkScheme,
        scaffoldBackgroundColor: BioTwinTokens.ink,
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
      ),
      home: BioTwinHomeScreen(
        isTamil: _isTamil,
        isDark: _themeMode == ThemeMode.dark,
        onToggleLang: () => setState(() => _isTamil = !_isTamil),
        onToggleTheme: () => setState(
          () => _themeMode =
              _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light,
        ),
      ),
    );
  }
}

class BioTwinHomeScreen extends StatefulWidget {
  final bool isTamil;
  final bool isDark;
  final VoidCallback onToggleLang;
  final VoidCallback onToggleTheme;

  const BioTwinHomeScreen({
    super.key,
    required this.isTamil,
    required this.isDark,
    required this.onToggleLang,
    required this.onToggleTheme,
  });

  @override
  State<BioTwinHomeScreen> createState() => _BioTwinHomeScreenState();
}

class _BioTwinHomeScreenState extends State<BioTwinHomeScreen> {
  final _mediaService = AppMediaService();
  int _navIndex = 0;
  double _twinBlend = 0.5;
  final int _healthScore = 84;
  String? _selectedMediaPath;

  String t(String en, String ta) => widget.isTamil ? ta : en;

  Future<void> _captureOrPick() async {
    final path = isMobilePlatform
        ? await _mediaService.pickFromCamera()
        : await _mediaService.pickFromGallery();
    if (path != null && mounted) {
      setState(() => _selectedMediaPath = path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= 768;

    final destinations = [
      NavigationDestination(
        icon: const Icon(Icons.spa_outlined),
        selectedIcon: const Icon(Icons.spa),
        label: t('Twin View', 'இரட்டை பார்வை'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.camera_alt_outlined),
        selectedIcon: const Icon(Icons.camera_alt),
        label: t('Scan', 'ஸ்கேன்'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.analytics_outlined),
        selectedIcon: const Icon(Icons.analytics),
        label: t('Yield', 'மகசூல்'),
      ),
    ];

    final bodyContent = SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildHealthRingCard(),
              const SizedBox(height: 16),
              _buildTwinViewCard(),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _captureOrPick,
                icon: Icon(isMobilePlatform ? Icons.camera_alt : Icons.upload_file),
                label: Text(
                  isMobilePlatform
                      ? t('Capture Leaf / Crop Photo', 'இலை / பயிர் படம் எடுக்கவும்')
                      : t('Select Crop Photo / Video', 'பயிர் படம் / வீடியோ தேர்வு செய்க'),
                ),
              ),
              if (_selectedMediaPath != null) ...[
                const SizedBox(height: 8),
                Text(
                  '${t('Selected:', 'தேர்ந்தெடுக்கப்பட்டது:')} $_selectedMediaPath',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'BIO TWIN AI',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton(
            onPressed: widget.onToggleLang,
            child: Text(widget.isTamil ? 'EN' : 'தமிழ்'),
          ),
          IconButton(
            tooltip: t('Toggle Theme', 'தீம் மாற்று'),
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      bottomNavigationBar: useRail
          ? null
          : NavigationBar(
              selectedIndex: _navIndex,
              onDestinationSelected: (i) => setState(() => _navIndex = i),
              destinations: destinations,
            ),
      body: useRail
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _navIndex,
                  onDestinationSelected: (i) => setState(() => _navIndex = i),
                  labelType: NavigationRailLabelType.all,
                  destinations: destinations
                      .map((d) => NavigationRailDestination(
                            icon: d.icon,
                            selectedIcon: d.selectedIcon,
                            label: Text(d.label),
                          ))
                      .toList(),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: bodyContent),
              ],
            )
          : bodyContent,
    );
  }

  Widget _buildHealthRingCard() {
    final ringColor = _healthScore >= 75
        ? BioTwinTokens.leafGreen
        : (_healthScore >= 50 ? BioTwinTokens.lime : BioTwinTokens.coral);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            SizedBox(
              width: 84,
              height: 84,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: _healthScore / 100,
                    strokeWidth: 9,
                    color: ringColor,
                    backgroundColor: ringColor.withValues(alpha: 0.2),
                  ),
                  Text(
                    '$_healthScore',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t('Crop Health Ring', 'பயிர் ஆரோக்கிய வளையம்'),
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    t(
                      'Digital Twin baseline synced. Low fungal stress detected.',
                      'டிஜிட்டல் ட்வின் ஒத்திசைக்கப்பட்டது. பூஞ்சை அழுத்தம் குறைவாக உள்ளது.',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTwinViewCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('Twin View (Live vs Predicted)', 'இரட்டை பார்வை (நேரடி vs கணிப்பு)'),
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Container(
              height: 140,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  colors: const [BioTwinTokens.teal, BioTwinTokens.leafGreen],
                  stops: [0.0, _twinBlend.clamp(0.05, 0.95)],
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                '${t('Twin Overlay:', 'இரட்டை அடுக்கு:')} ${(_twinBlend * 100).round()}%',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Slider(
              value: _twinBlend,
              onChanged: (v) => setState(() => _twinBlend = v),
            ),
          ],
        ),
      ),
    );
  }
}
