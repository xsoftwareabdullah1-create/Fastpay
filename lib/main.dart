import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FastPayApp());
}

class FastPayApp extends StatefulWidget {
  const FastPayApp({super.key});
  @override
  State<FastPayApp> createState() => _FastPayAppState();
}

class _FastPayAppState extends State<FastPayApp> {
  ThemeMode mode = ThemeMode.light;
  String language = 'English';
  bool loaded = false;

  static const languageLocales = <String, Locale>{
    'English': Locale('en'),
    'हिन्दी': Locale('hi'),
    'اردو': Locale('ur'),
    'বাংলা': Locale('bn'),
    'தமிழ்': Locale('ta'),
    'తెలుగు': Locale('te'),
    'मराठी': Locale('mr'),
    'ગુજરાતી': Locale('gu'),
    'ಕನ್ನಡ': Locale('kn'),
    'മലയാളം': Locale('ml'),
    'ਪੰਜਾਬੀ': Locale('pa'),
    'Español': Locale('es'),
    'Français': Locale('fr'),
    'العربية': Locale('ar'),
    '中文': Locale('zh'),
    '日本語': Locale('ja'),
  };

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      mode = prefs.getBool('fastpay_dark_mode') == true ? ThemeMode.dark : ThemeMode.light;
      language = prefs.getString('fastpay_language') ?? 'English';
      if (!languageLocales.containsKey(language)) language = 'English';
      loaded = true;
    });
  }

  void toggleTheme() {
    setState(() => mode = mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light);
    SharedPreferences.getInstance().then((p) => p.setBool('fastpay_dark_mode', mode == ThemeMode.dark));
  }

  void setLanguage(String value) {
    if (!languageLocales.containsKey(value)) return;
    setState(() => language = value);
    SharedPreferences.getInstance().then((p) => p.setString('fastpay_language', value));
  }

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF2563EB);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FastPay',
      locale: languageLocales[language] ?? const Locale('en'),
      supportedLocales: languageLocales.values.toList(),
      themeMode: mode,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: seed), useMaterial3: true, scaffoldBackgroundColor: const Color(0xFFF5F7FA), fontFamily: 'Roboto'),
      darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark), useMaterial3: true, brightness: Brightness.dark),
      builder: (context, child) {
        final rtl = language == 'اردو' || language == 'العربية';
        return Directionality(textDirection: rtl ? TextDirection.rtl : TextDirection.ltr, child: child ?? const SizedBox.shrink());
      },
      home: loaded
          ? FastPayShell(onTheme: toggleTheme, onLanguage: setLanguage, language: language, dark: mode == ThemeMode.dark)
          : const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }
}

class FastPayShell extends StatefulWidget {
  final VoidCallback onTheme;
  final ValueChanged<String> onLanguage;
  final String language;
  final bool dark;
  const FastPayShell({super.key, required this.onTheme, required this.onLanguage, required this.language, required this.dark});
  @override
  State<FastPayShell> createState() => _FastPayShellState();
}

class _FastPayShellState extends State<FastPayShell> {
  int tab = 0;
  final names = ['Home', 'Activity', 'Rewards', 'Profile'];
  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(onSend: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SendMoneyPage())), onScan: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ScanPreviewPage())), onRewards: () => setState(() => tab = 2), onActivity: () => setState(() => tab = 1)),
      const ActivityPage(),
      const RewardsPage(),
      const MoneyLabPage(),
      ProfilePage(onTheme: widget.onTheme, onLanguage: widget.onLanguage, language: widget.language, dark: widget.dark),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: tab, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.receipt_long_rounded), label: 'Activity'),
          NavigationDestination(icon: Icon(Icons.card_giftcard_rounded), label: 'Rewards'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_rounded), label: 'Money Lab'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}

void _showDemo(BuildContext context, String title, String message) {
  showModalBottomSheet(context: context, showDragHandle: true, builder: (ctx) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 8, 24, 30),
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 12), Text(message), const SizedBox(height: 20),
      SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Got it'))),
    ]),
  ));
}


class ScanPreviewPage extends StatefulWidget {
  const ScanPreviewPage({super.key});
  @override
  State<ScanPreviewPage> createState() => _ScanPreviewPageState();
}

class _ScanPreviewPageState extends State<ScanPreviewPage> {
  bool scanned = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Scan QR')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
        child: Column(
          children: [
            const SizedBox(height: 14),
            Text('Scan a QR code', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('This preview does not read real payment codes or initiate transfers.', textAlign: TextAlign.center, style: TextStyle(color: cs.onSurfaceVariant)),
            const SizedBox(height: 30),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 290, maxHeight: 290),
                    decoration: BoxDecoration(
                      border: Border.all(color: cs.primary, width: 2),
                      borderRadius: BorderRadius.circular(24),
                      color: cs.surface,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(Icons.qr_code_2_rounded, size: 170, color: cs.onSurface.withValues(alpha: .78)),
                        if (!scanned)
                          Positioned(
                            bottom: 20,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(20)),
                              child: Text('DEMO SCANNER', style: TextStyle(color: cs.primary, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (scanned)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(color: cs.primaryContainer.withValues(alpha: .55), borderRadius: BorderRadius.circular(16)),
                child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Sample code detected', style: TextStyle(fontWeight: FontWeight.w800)),
                  SizedBox(height: 5),
                  Text('FASTPAY-DEMO-QR-ONLY'),
                  SizedBox(height: 5),
                  Text('No recipient or payment details were read.', style: TextStyle(fontSize: 12)),
                ]),
              ),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: () => setState(() => scanned = !scanned),
                child: Text(scanned ? 'Reset preview' : 'Simulate demo scan'),
              ),
            ),
            const SizedBox(height: 10),
            Text('Camera access is not enabled in this build.', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

class SecurityCentrePage extends StatelessWidget {
  const SecurityCentrePage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Security centre')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: cs.primaryContainer.withValues(alpha: .55), borderRadius: BorderRadius.circular(20)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.shield_outlined, color: cs.primary, size: 32),
              const SizedBox(height: 12),
              const Text('Your safety matters', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text('FastPay is currently a UI prototype. These controls are a roadmap, not active security features.', style: TextStyle(color: cs.onSurfaceVariant, height: 1.4)),
            ]),
          ),
          const SizedBox(height: 22),
          const Text('APP PROTECTION', style: TextStyle(fontSize: 11, letterSpacing: 1.1, fontWeight: FontWeight.w800, color: Colors.grey)),
          const SizedBox(height: 8),
          Card(elevation: 0, child: Column(children: [
            ListTile(
              leading: const _ProfileIcon(icon: Icons.lock_outline_rounded),
              title: const Text('App PIN', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Not configured in this preview'),
              trailing: const Text('Planned', style: TextStyle(fontSize: 11, color: Colors.grey)),
            ),
            const Divider(height: 1, indent: 62),
            ListTile(
              leading: const _ProfileIcon(icon: Icons.fingerprint_rounded),
              title: const Text('Fingerprint / biometrics', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Device biometric support is not connected'),
              trailing: const Text('Planned', style: TextStyle(fontSize: 11, color: Colors.grey)),
            ),
          ])),
          const SizedBox(height: 20),
          const Text('PAYMENT SAFETY', style: TextStyle(fontSize: 11, letterSpacing: 1.1, fontWeight: FontWeight.w800, color: Colors.grey)),
          const SizedBox(height: 8),
          Card(elevation: 0, child: const Column(children: [
            ListTile(leading: _ProfileIcon(icon: Icons.password_rounded), title: Text('Never share OTPs or PINs'), subtitle: Text('FastPay preview will never ask you to enter bank secrets.')),
            Divider(height: 1, indent: 62),
            ListTile(leading: _ProfileIcon(icon: Icons.verified_user_outlined), title: Text('Verify before confirming'), subtitle: Text('Always review recipient and amount in a trusted payment app.')),
          ])),
          const SizedBox(height: 16),
          Text('No PIN, password, OTP, card security code or bank login is collected or stored by this prototype.', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant, height: 1.45)),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  final VoidCallback onSend, onScan, onRewards, onActivity;
  const HomePage({super.key, required this.onSend, required this.onScan, required this.onRewards, required this.onActivity});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              decoration: const BoxDecoration(
                color: const Color(0xFF245FE0),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        width: 43, height: 43,
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .16), borderRadius: BorderRadius.circular(15)),
                        child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 27),
                      ),
                      const SizedBox(width: 11),
                      const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('FASTPAY', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                        Text('Payments made simple', style: TextStyle(color: Colors.white70, fontSize: 11)),
                      ]),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Scan QR code (demo)',
                        onPressed: onScan,
                        style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: .16)),
                        icon: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white),
                      ),
                      const SizedBox(width: 5),
                      InkWell(
                        borderRadius: BorderRadius.circular(30),
                        onTap: () => _showDemo(context, 'Your profile', 'Profile and account features are shown in this demo.'),
                        child: const CircleAvatar(radius: 20, backgroundColor: Colors.white, child: Icon(Icons.person_rounded, color: Color(0xFF245DAA))),
                      ),
                    ]),
                    const SizedBox(height: 28),
                    const Text('Hello there', style: TextStyle(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 5),
                    const Text('Who would you like\nto pay today?', style: TextStyle(color: Colors.white, fontSize: 29, height: 1.15, fontWeight: FontWeight.w800, letterSpacing: -.5)),
                    const SizedBox(height: 20),
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(17),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(17),
                        onTap: onSend,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
                          child: Row(children: [
                            const Icon(Icons.search_rounded, color: Color(0xFF667085)),
                            const SizedBox(width: 10),
                            const Expanded(child: Text('Search demo contacts', style: TextStyle(color: Color(0xFF667085), fontSize: 13))),
                            Icon(Icons.arrow_forward_rounded, color: cs.primary),
                          ]),
                        ),
                      ),
                    ),
                    const SizedBox(height: 17),
                    Row(children: [
                      Expanded(child: _HeaderAction(icon: Icons.qr_code_scanner_rounded, label: 'Scan any QR', onTap: onScan)),
                      const SizedBox(width: 10),
                      Expanded(child: _HeaderAction(icon: Icons.account_balance_rounded, label: 'Bank transfer', onTap: () => _showDemo(context, 'Bank transfer', 'Bank transfers are not active in this prototype.'))),
                      const SizedBox(width: 10),
                      Expanded(child: _HeaderAction(icon: Icons.phone_android_rounded, label: 'Mobile', onTap: () => _showDemo(context, 'Mobile recharge', 'Mobile recharge is a planned demo section.'))),
                    ]),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 110),
            sliver: SliverList(delegate: SliverChildListDelegate([
              Row(children: [
                Text('People', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const Spacer(),
                TextButton(onPressed: onSend, child: const Text('See all')),
              ]),
              const SizedBox(height: 8),
              SizedBox(
                height: 105,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: const [
                    _Person(name: 'Aarav', initials: 'A', color: Color(0xFF5378CE)),
                    _Person(name: 'Anaya', initials: 'A', color: Color(0xFFE38C72)),
                    _Person(name: 'Rohan', initials: 'R', color: Color(0xFF27A58C)),
                    _Person(name: 'Sara', initials: 'S', color: Color(0xFFB16BD2)),
                    _Person(name: 'Kabir', initials: 'K', color: Color(0xFFD5A13D)),
                    _Person(name: 'Ishita', initials: 'I', color: Color(0xFF568EAA)),
                  ],
                ),
              ),
              const SizedBox(height: 19),
              Row(children: [
                Text('Business and bills', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const Spacer(),
                TextButton(onPressed: () => _showDemo(context, 'Explore services', 'Bill payments and merchant services are planned for a future release.'), child: const Text('Explore')),
              ]),
              const SizedBox(height: 7),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _ServiceChip(icon: Icons.phone_android_rounded, label: 'Mobile'),
                _ServiceChip(icon: Icons.lightbulb_outline_rounded, label: 'Electricity'),
                _ServiceChip(icon: Icons.water_drop_outlined, label: 'Water'),
                _ServiceChip(icon: Icons.wifi_rounded, label: 'Broadband'),
                _ServiceChip(icon: Icons.credit_card_rounded, label: 'Credit card'),
                _ServiceChip(icon: Icons.directions_bus_rounded, label: 'Travel'),
              ]),
              const SizedBox(height: 24),
              Text('Promotions', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              Container(
                width: width,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cs.surface, border: Border.all(color: cs.outlineVariant),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('A smarter way\nto manage money', style: TextStyle(color: cs.onSurface, fontSize: 20, height: 1.2, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 7),
                    Text('Explore money tips and learning missions.', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
                    const SizedBox(height: 13),
                    TextButton(
                      style: TextButton.styleFrom(backgroundColor: cs.primaryContainer, foregroundColor: cs.primary),
                      onPressed: onRewards,
                      child: const Text('Explore now'),
                    ),
                  ])),
                  const SizedBox(width: 8),
                  Icon(Icons.trending_up_rounded, color: cs.primary, size: 52),
                ]),
              ),
              const SizedBox(height: 24),
              Row(children: [
                Text('Recent activity', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const Spacer(),
                TextButton(onPressed: onActivity, child: const Text('View all')),
              ]),
              const SizedBox(height: 4),
              const TransactionRow(name: 'Coffee House', detail: 'Today · 10:42 AM · Demo', amount: '- ₹180', icon: Icons.coffee_rounded, color: Color(0xFFE8A15B)),
              const Divider(height: 1),
              const TransactionRow(name: 'Aarav Sharma', detail: 'Yesterday · 6:18 PM · Demo', amount: '+ ₹500', icon: Icons.person_rounded, color: Color(0xFF6C80D9), incoming: true),
              const Divider(height: 1),
              const TransactionRow(name: 'Metro Recharge', detail: 'Yesterday · 9:05 AM · Demo', amount: '- ₹120', icon: Icons.train_rounded, color: Color(0xFF46A994)),
              const SizedBox(height: 18),
              Card(
                elevation: 0,
                color: cs.surfaceContainerHighest.withValues(alpha: .55),
                child: ListTile(
                  leading: Icon(Icons.account_balance_outlined, color: cs.primary),
                  title: const Text('Check account balance', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('Bank connection is not enabled in this demo.'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showDemo(context, 'Check balance', 'A bank account connection is not configured.'),
                ),
              ),
              const SizedBox(height: 12),
              const Center(child: Text('FastPay preview · No real payments are processed', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.grey))),
            ])),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SendMoneyPage())),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Payment', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _HeaderAction({required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(15),
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 5),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: .14), borderRadius: BorderRadius.circular(15)),
      child: Column(children: [
        Icon(icon, color: Colors.white, size: 22),
        const SizedBox(height: 7),
        Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
      ]),
    ),
  );
}

class _ServiceChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _ServiceChip({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) => ActionChip(
    onPressed: () => _showDemo(context, label, '$label is a visual preview. No bill or payment will be submitted.'),
    avatar: Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
    label: Text(label),
    side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
    backgroundColor: Theme.of(context).colorScheme.surface,
    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
  );
}

class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(tween: Tween(begin: .94, end: 1), duration: const Duration(milliseconds: 700), curve: Curves.easeOutBack, builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
    child: Container(width: double.infinity, padding: const EdgeInsets.all(23), decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(20)), child: Stack(children: [
      
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Text('WALLET BALANCE', style: TextStyle(color: Colors.white.withValues(alpha: .78), fontSize: 11, letterSpacing: 1.4, fontWeight: FontWeight.bold)), const Spacer(), const Icon(Icons.more_horiz, color: Colors.white)]),
        const SizedBox(height: 12), const Text('₹ 24,580.00', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -.8)),
        const SizedBox(height: 22), Row(children: [const Icon(Icons.shield_rounded, color: Color(0xFFB8F5DB), size: 16), const SizedBox(width: 6), Text('Demo balance · Not real money', style: TextStyle(color: Colors.white.withValues(alpha: .82), fontSize: 11)), const Spacer(), const Icon(Icons.contactless_rounded, color: Colors.white70, size: 26)]),
      ]),
    ])),
  );
}

class _Person extends StatelessWidget {
  final String name, initials; final Color color;
  const _Person({required this.name, required this.initials, required this.color});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(right: 20), child: Column(children: [CircleAvatar(radius: 29, backgroundColor: color.withValues(alpha: .16), child: Text(initials, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 20))), const SizedBox(height: 8), Text(name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))]));
}

class TransactionRow extends StatelessWidget {
  final String name, detail, amount; final IconData icon; final Color color; final bool incoming;
  const TransactionRow({super.key, required this.name, required this.detail, required this.amount, required this.icon, required this.color, this.incoming = false});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Row(children: [
    Container(width: 46, height: 46, decoration: BoxDecoration(color: color.withValues(alpha: .13), borderRadius: BorderRadius.circular(15)), child: Icon(icon, color: color)),
    const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(name, style: const TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 4), Text(detail, style: Theme.of(context).textTheme.bodySmall)])),
    Text(amount, style: TextStyle(fontWeight: FontWeight.w800, color: incoming ? const Color(0xFF159B70) : null)),
  ]));
}

class SendMoneyPage extends StatefulWidget {
  const SendMoneyPage({super.key});
  @override
  State<SendMoneyPage> createState() => _SendMoneyPageState();
}
class _SendMoneyPageState extends State<SendMoneyPage> {
  final search = TextEditingController();
  final people = const [
    ('Aarav Sharma', 'Recent contact', Color(0xFF5378CE)),
    ('Anaya Verma', 'Recent contact', Color(0xFFE38C72)),
    ('Rohan Mehta', 'Recent contact', Color(0xFF27A58C)),
    ('Sara Khan', 'Recent contact', Color(0xFFB16BD2)),
    ('Kabir Singh', 'Recent contact', Color(0xFFD5A13D)),
    ('Ishita Patel', 'Recent contact', Color(0xFF568EAA)),
  ];
  @override
  void dispose() { search.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final filtered = people.where((p) => p.$1.toLowerCase().contains(search.text.toLowerCase())).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('New payment'), leading: const BackButton(), actions: [
        IconButton(onPressed: () => _showDemo(context, 'Payment options', 'Only the contact-selection preview is available. No payment method is connected.'), icon: const Icon(Icons.more_horiz_rounded)),
      ]),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 28), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(18)),
          child: const Row(children: [
            Icon(Icons.send_rounded, color: Colors.white, size: 31),
            SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Send with confidence', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
              SizedBox(height: 4),
              Text('Choose a sample contact to preview the flow.', style: TextStyle(color: Colors.white70, fontSize: 11)),
            ])),
          ]),
        ),
        const SizedBox(height: 22),
        Text('Find a person', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 11),
        TextField(
          controller: search, onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded), hintText: 'Search name',
            filled: true, fillColor: cs.surfaceContainerHighest.withValues(alpha: .55),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 21),
        Row(children: [
          Text('Recent people', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const Spacer(), Text('${filtered.length} contacts', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11)),
        ]),
        const SizedBox(height: 8),
        if (filtered.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('No matching sample contacts.', textAlign: TextAlign.center)),
        ...filtered.map((p) => Card(
          elevation: 0, margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
            leading: CircleAvatar(radius: 24, backgroundColor: p.$3.withValues(alpha: .16), child: Text(p.$1[0], style: TextStyle(color: p.$3, fontWeight: FontWeight.w800))),
            title: Text(p.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(p.$2, style: const TextStyle(fontSize: 11)),
            trailing: Icon(Icons.arrow_forward_ios_rounded, size: 15, color: cs.primary),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AmountPage(name: p.$1))),
          ),
        )),
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: cs.errorContainer.withValues(alpha: .45), borderRadius: BorderRadius.circular(16)), child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.info_outline_rounded, size: 18), SizedBox(width: 9),
          Expanded(child: Text('Demo only: these are fictional contacts. FastPay does not read your contacts or send money.', style: TextStyle(fontSize: 11, height: 1.4))),
        ])),
      ]),
    );
  }
}

class AmountPage extends StatefulWidget {
  final String name;
  const AmountPage({super.key, required this.name});
  @override
  State<AmountPage> createState() => _AmountPageState();
}
class _AmountPageState extends State<AmountPage> {
  final amount = TextEditingController();
  @override
  void dispose() { amount.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Enter amount')), body: Padding(padding: const EdgeInsets.all(24), child: Column(children: [
    const SizedBox(height: 24), CircleAvatar(radius: 34, child: Text(widget.name[0], style: const TextStyle(fontSize: 25))), const SizedBox(height: 12), Text(widget.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)), const SizedBox(height: 34),
    TextField(controller: amount, keyboardType: TextInputType.number, textAlign: TextAlign.center, style: const TextStyle(fontSize: 38, fontWeight: FontWeight.bold), decoration: const InputDecoration(prefixText: '₹ ', hintText: '0', border: InputBorder.none)),
    const Spacer(), const Text('This is a visual demo. No payment will be processed.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)), const SizedBox(height: 12),
    SizedBox(width: double.infinity, height: 54, child: FilledButton(onPressed: () => _showDemo(context, 'Demo transfer', 'This is only a UI preview. No money was sent.'), child: const Text('Continue'))),
  ])));
}

class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});
  @override
  State<ActivityPage> createState() => _ActivityPageState();
}
class _ActivityPageState extends State<ActivityPage> {
  String filter = 'All';
  final filters = const ['All', 'Sent', 'Received'];
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final items = [
      ('Coffee House', 'Today · 10:42 AM · Food & drinks', '- ₹180', Icons.coffee_rounded, const Color(0xFFE8A15B), false),
      ('Aarav Sharma', 'Yesterday · 6:18 PM · Received', '+ ₹500', Icons.person_rounded, const Color(0xFF6C80D9), true),
      ('Metro Recharge', 'Yesterday · 9:05 AM · Travel', '- ₹120', Icons.train_rounded, const Color(0xFF46A994), false),
      ('Movie tickets', '10 Dec · 8:30 AM · Entertainment', '- ₹420', Icons.movie_rounded, const Color(0xFFB16BD2), false),
      ('Anaya Verma', '09 Dec · 4:15 PM · Received', '+ ₹250', Icons.person_rounded, const Color(0xFF27A58C), true),
    ];
    final visible = items.where((x) => filter == 'All' || (filter == 'Received' ? x.$6 : !x.$6)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Activity'), actions: [
        IconButton(tooltip: 'Activity information', onPressed: () => _showDemo(context, 'Demo activity', 'These sample entries are illustrative only. FastPay has not accessed a bank account.'), icon: const Icon(Icons.info_outline_rounded)),
      ]),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 28), children: [
        Text('Your money, at a glance', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text('A clear view of your sample activity.', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(18)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('DEMO SUMMARY · THIS MONTH', style: TextStyle(color: cs.onPrimary.withValues(alpha: .8), fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.bold)),
            const SizedBox(height: 18),
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
                Text('Money sent', style: TextStyle(color: Colors.white70, fontSize: 12)),
                SizedBox(height: 5), Text('₹720', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w800)),
              ])),
              Container(width: 1, height: 48, color: Colors.white24),
              const SizedBox(width: 18),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Money received', style: TextStyle(color: Colors.white70, fontSize: 12)),
                SizedBox(height: 5), Text('₹750', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w800)),
              ])),
            ]),
            const SizedBox(height: 16),
            const Text('Illustrative totals · Not linked to a bank account', style: TextStyle(color: Colors.white70, fontSize: 10)),
          ]),
        ),
        const SizedBox(height: 22),
        Row(children: [
          Text('Transactions', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const Spacer(),
          Icon(Icons.search_rounded, color: cs.primary),
        ]),
        const SizedBox(height: 12),
        SegmentedButton<String>(
          segments: filters.map((v) => ButtonSegment<String>(value: v, label: Text(v))).toList(),
          selected: {filter},
          onSelectionChanged: (v) => setState(() => filter = v.first),
          showSelectedIcon: false,
        ),
        const SizedBox(height: 16),
        if (visible.isEmpty) const Padding(padding: EdgeInsets.all(28), child: Text('No sample transactions in this filter.', textAlign: TextAlign.center)),
        ...visible.map((x) => Card(
          elevation: 0, margin: const EdgeInsets.only(bottom: 9),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
            leading: Container(width: 46, height: 46, decoration: BoxDecoration(color: x.$5.withValues(alpha: .13), borderRadius: BorderRadius.circular(15)), child: Icon(x.$4, color: x.$5)),
            title: Text(x.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(x.$2, style: const TextStyle(fontSize: 11)),
            trailing: Text(x.$3, style: TextStyle(fontWeight: FontWeight.w800, color: x.$6 ? const Color(0xFF159B70) : null)),
          ),
        )),
        const SizedBox(height: 10),
        const Center(child: Text('FastPay preview · Sample activity only', style: TextStyle(color: Colors.grey, fontSize: 11))),
      ]),
    );
  }
}

class RewardsPage extends StatelessWidget {
  const RewardsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Rewards'), actions: [
        IconButton(onPressed: () => _showDemo(context, 'Rewards', 'Offers are sample illustrations. No reward can currently be redeemed.'), icon: const Icon(Icons.info_outline_rounded)),
      ]),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 28), children: [
        Container(
          padding: const EdgeInsets.all(23),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest, border: Border.all(color: cs.outlineVariant),
            borderRadius: BorderRadius.circular(27),
          ),
          child: Stack(children: [
            
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(30)), child: Text('FASTPAY OFFERS', style: TextStyle(color: cs.primary, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.bold))),
              const SizedBox(height: 22),
              Text('Offers for everyday life', style: TextStyle(color: cs.onSurface, fontSize: 25, height: 1.1, fontWeight: FontWeight.w800)),
              const SizedBox(height: 9),
              Text('Explore sample offers and promotions.', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
              const SizedBox(height: 18),
              OutlinedButton.icon(onPressed: () => _showDemo(context, 'Coming soon', 'Reward redemption will be added after a verified rewards service is available.'), icon: const Icon(Icons.explore_outlined, size: 17), label: const Text('Explore offers'), style: OutlinedButton.styleFrom(foregroundColor: cs.primary, side: BorderSide(color: cs.outline))),
            ]),
          ]),
        ),
        const SizedBox(height: 25),
        Row(children: [
          Text('Made for your day', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const Spacer(), Text('3 offers', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700, fontSize: 12)),
        ]),
        const SizedBox(height: 12),
        _OfferCard(icon: Icons.local_cafe_rounded, color: const Color(0xFFE6A35D), category: 'FOOD & DRINKS', title: 'A coffee break', subtitle: 'Sample offer · Save on your next cup', tag: 'DEMO'),
        _OfferCard(icon: Icons.shopping_bag_rounded, color: const Color(0xFF6A83D8), category: 'SHOPPING', title: 'Everyday finds', subtitle: 'Sample offer · Extra shopping savings', tag: 'NEW'),
        _OfferCard(icon: Icons.movie_rounded, color: const Color(0xFFB16BD2), category: 'ENTERTAINMENT', title: 'Movie moments', subtitle: 'Sample offer · Weekend special', tag: 'DEMO'),
        const SizedBox(height: 13),
        Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: cs.surfaceContainerHighest.withValues(alpha: .6), borderRadius: BorderRadius.circular(18)), child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.info_outline_rounded, size: 19), SizedBox(width: 10),
          Expanded(child: Text('Offers shown here are mock examples. No coupon, cashback or financial reward is being issued.', style: TextStyle(fontSize: 11, height: 1.4))),
        ])),
      ]),
    );
  }
}
class _OfferCard extends StatelessWidget {
  final IconData icon; final Color color; final String category, title, subtitle, tag;
  const _OfferCard({required this.icon, required this.color, required this.category, required this.title, required this.subtitle, required this.tag});
  @override
  Widget build(BuildContext context) => Card(
    elevation: 0, margin: const EdgeInsets.only(bottom: 11),
    child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [
      Container(width: 54, height: 54, decoration: BoxDecoration(color: color.withValues(alpha: .14), borderRadius: BorderRadius.circular(17)), child: Icon(icon, color: color, size: 26)),
      const SizedBox(width: 13),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(category, style: TextStyle(color: color, fontSize: 9, letterSpacing: 1.1, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4), Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 3), Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ])),
      const SizedBox(width: 6),
      Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5), decoration: BoxDecoration(color: Theme.of(context).colorScheme.secondaryContainer, borderRadius: BorderRadius.circular(20)), child: Text(tag, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800))),
    ])),
  );
}

class ProfilePage extends StatelessWidget {
  final VoidCallback onTheme; final ValueChanged<String> onLanguage; final String language; final bool dark;
  const ProfilePage({super.key, required this.onTheme, required this.onLanguage, required this.language, required this.dark});
  static const languages = ['English', 'हिन्दी', 'اردو', 'বাংলা', 'தமிழ்', 'తెలుగు', 'मराठी', 'ગુજરાતી', 'ಕನ್ನಡ', 'മലയാളം', 'ਪੰਜਾਬੀ', 'Español', 'Français', 'العربية', '中文', '日本語'];
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 30), children: [
        Container(
          padding: const EdgeInsets.all(21),
          decoration: BoxDecoration(color: cs.primaryContainer.withValues(alpha: .55), borderRadius: BorderRadius.circular(25)),
          child: Column(children: [
            Stack(alignment: Alignment.bottomRight, children: [
              CircleAvatar(radius: 39, backgroundColor: cs.primary, child: const Icon(Icons.person_rounded, color: Colors.white, size: 42)),
              Container(padding: const EdgeInsets.all(5), decoration: BoxDecoration(color: cs.surface, shape: BoxShape.circle), child: Icon(Icons.edit_rounded, size: 15, color: cs.primary)),
            ]),
            const SizedBox(height: 12),
            Text('FastPay User', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('Your demo profile', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
            const SizedBox(height: 14),
            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7), decoration: BoxDecoration(color: cs.surface.withValues(alpha: .75), borderRadius: BorderRadius.circular(30)), child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.verified_user_outlined, size: 15), SizedBox(width: 6), Text('Prototype account', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700))])),
          ]),
        ),
        const SizedBox(height: 24),
        const _ProfileSectionLabel('PREFERENCES'),
        Card(elevation: 0, child: Column(children: [
          SwitchListTile(
            secondary: const _ProfileIcon(icon: Icons.dark_mode_outlined),
            title: const Text('Dark appearance', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(dark ? 'Dark theme is on' : 'Light theme is on', style: const TextStyle(fontSize: 11)),
            value: dark, onChanged: (_) => onTheme(),
          ),
          const Divider(height: 1, indent: 62),
          ListTile(
            leading: const _ProfileIcon(icon: Icons.language_rounded),
            title: const Text('App language', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(language, style: const TextStyle(fontSize: 11)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showModalBottomSheet(context: context, showDragHandle: true, builder: (ctx) => SafeArea(child: ListView(shrinkWrap: true, children: [
              const Padding(padding: EdgeInsets.fromLTRB(20, 8, 20, 12), child: Text('Choose language', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
              ...languages.map((l) => ListTile(title: Text(l), trailing: l == language ? Icon(Icons.check_circle_rounded, color: cs.primary) : null, onTap: () { onLanguage(l); Navigator.pop(ctx); })),
            ]))),
          ),
        ])),
        const SizedBox(height: 20),
        const _ProfileSectionLabel('ACCOUNT & SUPPORT'),
        Card(elevation: 0, child: Column(children: [
          _ProfileMenuTile(icon: Icons.shield_outlined, title: 'Security centre', subtitle: 'App lock, biometrics and safety', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SecurityCentrePage()))),
          const Divider(height: 1, indent: 62),
          _ProfileMenuTile(icon: Icons.help_outline_rounded, title: 'Help & support', subtitle: 'FAQs and assistance', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FastPayInfoPage(title: 'Help & support', intro: 'FastPay is a prototype app. Here are quick answers about the current demo.', sections: [('Can I send real money?', 'No. All send flows are simulations. No account is debited and no recipient receives funds.'), ('Does QR scanning work?', 'No. The current screen shows a sample QR preview and does not access your camera.'), ('Where can I report a bug?', 'Open the FastPay GitHub Issues page from the project website. Hide personal information in screenshots.'), ('What should I never share?', 'Never share your UPI PIN, OTP, CVV, card PIN, bank password or other financial credentials.')]))))),
          const Divider(height: 1, indent: 62),
          _ProfileMenuTile(icon: Icons.privacy_tip_outlined, title: 'Privacy', subtitle: 'Data and privacy information', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FastPayInfoPage(title: 'Privacy', intro: 'FastPay is currently a prototype and does not connect to financial accounts.', sections: [('Demo data', 'Sample activity and transfer information is illustrative and may be held temporarily in the app session.'), ('Preferences', 'Theme and language preferences may be saved locally on your device.'), ('Financial credentials', 'The prototype does not need your UPI PIN, OTP, CVV, card PIN or bank password. Do not enter these details.'), ('Third-party services', 'Any future external services will be described before they are connected.')]))))),
        ])),
        const SizedBox(height: 20),
        const _ProfileSectionLabel('ABOUT'),
        Card(elevation: 0, child: ListTile(
          leading: const _ProfileIcon(icon: Icons.bolt_rounded),
          title: const Text('FastPay', style: TextStyle(fontWeight: FontWeight.w700)),
          subtitle: const Text('Version 1.1.0 · UI prototype'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FastPayInfoPage(title: 'About FastPay', intro: 'FastPay is an independent app project focused on a clean, understandable payment experience.', sections: [('Current status', 'This build is a UI prototype. Real payment services, bank connections and production accounts are not active.'), ('What is included', 'Home, sample activity, rewards preview, Money Lab, profile preferences and demo send/scan flows.'), ('Development', 'Flutter and Dart power the shared mobile interface. Supporting web and service components are developed separately.')]))),
        )),
        const SizedBox(height: 18),
        const Text('FastPay preview', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
        const SizedBox(height: 5),
        const Text('No real payments, bank connections or financial services are active in this app.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.grey, height: 1.4)),
      ]),
    );
  }
}
class _ProfileSectionLabel extends StatelessWidget {
  final String label;
  const _ProfileSectionLabel(this.label);
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(left: 4, bottom: 9), child: Text(label, style: const TextStyle(fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.w800, color: Colors.grey)));
}
class _ProfileIcon extends StatelessWidget {
  final IconData icon;
  const _ProfileIcon({required this.icon});
  @override
  Widget build(BuildContext context) => Container(width: 38, height: 38, decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: .7), borderRadius: BorderRadius.circular(13)), child: Icon(icon, size: 19, color: Theme.of(context).colorScheme.primary));
}
class _ProfileMenuTile extends StatelessWidget {
  final IconData icon; final String title, subtitle; final VoidCallback onTap;
  const _ProfileMenuTile({required this.icon, required this.title, required this.subtitle, required this.onTap});
  @override
  Widget build(BuildContext context) => ListTile(
    leading: _ProfileIcon(icon: icon), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
    subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)), trailing: const Icon(Icons.chevron_right_rounded), onTap: onTap,
  );
}

/// FastPay's signature feature: a playful, local-only money skills studio.
class MoneyLabPage extends StatefulWidget {
  const MoneyLabPage({super.key});
  @override
  State<MoneyLabPage> createState() => _MoneyLabPageState();
}
class _MoneyLabPageState extends State<MoneyLabPage> {
  int completed = 2;
  double weeklyPlan = 1200;
  final List<String> missions = [
    'Separate needs from wants',
    'Build a tiny emergency buffer',
    'Compare prices before buying',
    'Plan one no-spend afternoon',
  ];
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Money Lab'), actions: [
        IconButton(onPressed: () => _showDemo(context, 'Money Lab', 'Progress is illustrative and stays in this demo. No bank or payment data is used.'), icon: const Icon(Icons.info_outline_rounded)),
      ]),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 28), children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest, border: Border.all(color: cs.outlineVariant),
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Icon(Icons.insights_outlined, color: cs.primary), const SizedBox(width: 8), Text('FASTPAY MONEY LAB', style: TextStyle(color: cs.primary, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.bold))]),
            const SizedBox(height: 18),
            Text('Build smarter money habits', style: TextStyle(color: cs.onSurface, fontSize: 25, height: 1.12, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Text('Practise planning, saving and thoughtful spending.', style: TextStyle(color: cs.onSurfaceVariant, height: 1.4)),
            const SizedBox(height: 20),
            Row(children: [Icon(Icons.local_fire_department_outlined, color: cs.primary), const SizedBox(width: 6), Text('Learning progress', style: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w700)), const Spacer(), Text('$completed / 4 missions', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12))]),
          ]),
        ),
        const SizedBox(height: 24),
        Text('Your weekly plan', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text('Adjust a practice budget. This is a learning exercise, not a real wallet limit.', style: TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 14),
        Card(elevation: 0, child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const Text('Practice budget', style: TextStyle(fontWeight: FontWeight.w700)), const Spacer(), Text('₹${weeklyPlan.round()}', style: TextStyle(color: cs.primary, fontSize: 20, fontWeight: FontWeight.w800))]),
          Slider(value: weeklyPlan, min: 300, max: 5000, divisions: 47, label: '₹${weeklyPlan.round()}', onChanged: (v) => setState(() => weeklyPlan = v)),
          const Row(children: [Text('₹300', style: TextStyle(fontSize: 11, color: Colors.grey)), Spacer(), Text('₹5,000', style: TextStyle(fontSize: 11, color: Colors.grey))]),
        ]))),
        const SizedBox(height: 24),
        Text('Your missions', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text('Complete bite-sized challenges and build confidence.', style: TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 12),
        ...List.generate(missions.length, (i) => Card(elevation: 0, margin: const EdgeInsets.only(bottom: 9), child: CheckboxListTile(
          value: i < completed,
          onChanged: (v) => setState(() => completed = v == true ? (completed < i + 1 ? i + 1 : completed) : (completed > i ? i : completed)),
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(missions[i], style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: const Text('A quick practice challenge', style: TextStyle(fontSize: 11)),
        ))),
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: cs.secondaryContainer.withValues(alpha: .5), borderRadius: BorderRadius.circular(18)), child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.lightbulb_outline_rounded), SizedBox(width: 10),
          Expanded(child: Text('FastPay idea: financial confidence should feel simple, positive and accessible—not stressful.', style: TextStyle(fontSize: 12, height: 1.4))),
        ])),
      ]),
    );
  }
}


class FastPayInfoPage extends StatelessWidget {
  final String title;
  final String intro;
  final List<(String, String)> sections;
  const FastPayInfoPage({super.key, required this.title, required this.intro, required this.sections});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: cs.primaryContainer.withValues(alpha: .55), borderRadius: BorderRadius.circular(18)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.info_outline_rounded, color: cs.primary, size: 27),
              const SizedBox(height: 12),
              Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 7),
              Text(intro, style: TextStyle(color: cs.onSurfaceVariant, height: 1.5)),
            ]),
          ),
          const SizedBox(height: 16),
          ...sections.map((section) => Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(section.$1, style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 7),
                Text(section.$2, style: TextStyle(color: cs.onSurfaceVariant, height: 1.5)),
              ]),
            ),
          )),
          const SizedBox(height: 10),
          const Text('FastPay preview · No real payments, bank connections or financial services are active.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.grey, height: 1.5)),
        ],
      ),
    );
  }
}
