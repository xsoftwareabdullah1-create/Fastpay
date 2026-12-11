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
    const seed = Color(0xFF6558E8);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FastPay',
      locale: languageLocales[language] ?? const Locale('en'),
      supportedLocales: languageLocales.values.toList(),
      themeMode: mode,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: seed), useMaterial3: true, scaffoldBackgroundColor: const Color(0xFFF7F7FC), fontFamily: 'Roboto'),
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
      HomePage(onSend: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SendMoneyPage())), onScan: () => _showDemo(context, 'Scan & Pay', 'Camera and real QR payment processing will be connected only after a secure payment-provider integration.'), onRewards: () => setState(() => tab = 2)),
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

class HomePage extends StatelessWidget {
  final VoidCallback onSend, onScan, onRewards;
  const HomePage({super.key, required this.onSend, required this.onScan, required this.onRewards});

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
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF174EA6), Color(0xFF3478D4), Color(0xFF72A9EA)],
                ),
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
                        Text('FASTPAY', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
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
                    const Text('Hello there 👋', style: TextStyle(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 5),
                    const Text('Who would you like\nto pay today?', style: TextStyle(color: Colors.white, fontSize: 29, height: 1.15, fontWeight: FontWeight.w800, letterSpacing: -.5)),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17)),
                      child: Row(children: [
                        const Icon(Icons.search_rounded, color: Color(0xFF667085)),
                        const SizedBox(width: 10),
                        const Expanded(child: Text('Pay by name, phone or UPI ID', style: TextStyle(color: Color(0xFF667085), fontSize: 13))),
                        Icon(Icons.arrow_forward_rounded, color: cs.primary),
                      ]),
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
                  gradient: const LinearGradient(colors: [Color(0xFF123D72), Color(0xFF2369A8)]),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('A smarter way\nto manage money', style: TextStyle(color: Colors.white, fontSize: 20, height: 1.2, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 7),
                    const Text('Explore money tips and learning missions.', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    const SizedBox(height: 13),
                    TextButton(
                      style: TextButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF174EA6)),
                      onPressed: onRewards,
                      child: const Text('Explore now'),
                    ),
                  ])),
                  const SizedBox(width: 8),
                  const Icon(Icons.auto_awesome_rounded, color: Color(0xFFFFD987), size: 65),
                ]),
              ),
              const SizedBox(height: 24),
              Row(children: [
                Text('Recent activity', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const Spacer(),
                TextButton(onPressed: () => _showDemo(context, 'Payment activity', 'Open Activity from the bottom navigation to view sample entries.'), child: const Text('View all')),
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
    child: Container(width: double.infinity, padding: const EdgeInsets.all(23), decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF776CF4), Color(0xFF5144C9), Color(0xFF30277F)]), borderRadius: BorderRadius.circular(28), boxShadow: [BoxShadow(color: const Color(0xFF5144C9).withValues(alpha: .24), blurRadius: 25, offset: const Offset(0, 13))]), child: Stack(children: [
      Positioned(right: -30, top: -45, child: Container(width: 150, height: 150, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: .10), width: 25)))),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Text('WALLET BALANCE', style: TextStyle(color: Colors.white.withValues(alpha: .78), fontSize: 11, letterSpacing: 1.4, fontWeight: FontWeight.bold)), const Spacer(), const Icon(Icons.more_horiz, color: Colors.white)]),
        const SizedBox(height: 12), const Text('₹ 24,580.00', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -.8)),
        const SizedBox(height: 22), Row(children: [const Icon(Icons.shield_rounded, color: Color(0xFFB8F5DB), size: 16), const SizedBox(width: 6), Text('Demo balance · Not real money', style: TextStyle(color: Colors.white.withValues(alpha: .82), fontSize: 11)), const Spacer(), const Icon(Icons.contactless_rounded, color: Colors.white70, size: 26)]),
      ]),
    ])),
  );
}

class _ActionTile extends StatelessWidget {
  final IconData icon; final String label; final Color color; final VoidCallback onTap;
  const _ActionTile({required this.icon, required this.label, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(20), child: Column(children: [
    Container(height: 58, width: 62, decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)), child: Icon(icon, color: color, size: 27)),
    const SizedBox(height: 9), Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
  ]));
}

class _SectionHeader extends StatelessWidget {
  final String title, trailing; final VoidCallback onTap;
  const _SectionHeader({required this.title, required this.trailing, required this.onTap});
  @override
  Widget build(BuildContext context) => Row(children: [Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)), const Spacer(), TextButton(onPressed: onTap, child: Text(trailing))]);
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
  final people = ['Aarav Sharma', 'Anaya Verma', 'Rohan Mehta', 'Sara Khan', 'Kabir Singh', 'Ishita Patel'];
  @override
  void dispose() { search.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final filtered = people.where((p) => p.toLowerCase().contains(search.text.toLowerCase())).toList();
    return Scaffold(appBar: AppBar(title: const Text('Send money'), leading: const BackButton()), body: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Who are you paying?', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8), const Text('Choose a contact to preview the transfer flow.'),
      const SizedBox(height: 20), TextField(controller: search, onChanged: (_) => setState(() {}), decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: 'Search name or phone', filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none))),
      const SizedBox(height: 18), Expanded(child: ListView(children: filtered.map((p) => ListTile(contentPadding: const EdgeInsets.symmetric(vertical: 5), leading: CircleAvatar(child: Text(p[0])), title: Text(p, style: const TextStyle(fontWeight: FontWeight.w600)), subtitle: const Text('Demo contact'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AmountPage(name: p)))).toList())),
      Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: Theme.of(context).colorScheme.errorContainer.withValues(alpha: .45), borderRadius: BorderRadius.circular(14)), child: const Text('Demo only: no money will be sent and no contact data is accessed.', style: TextStyle(fontSize: 12))),
    ])));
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

class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Activity'), actions: [IconButton(onPressed: () => _showDemo(context, 'Filters', 'Transaction filters will be available in a future version.'), icon: const Icon(Icons.tune_rounded))]), body: ListView(padding: const EdgeInsets.all(20), children: [
    Text('Your transactions', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)), const SizedBox(height: 6), const Text('A sample history to preview the interface.'), const SizedBox(height: 18),
    const Text('TODAY', style: TextStyle(fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.bold, color: Colors.grey)),
    const TransactionRow(name: 'Coffee House', detail: '10:42 AM · Food & drinks', amount: '- ₹180', icon: Icons.coffee_rounded, color: Color(0xFFE8A15B)),
    const Divider(), const Text('YESTERDAY', style: TextStyle(fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.bold, color: Colors.grey)),
    const TransactionRow(name: 'Aarav Sharma', detail: '6:18 PM · Received', amount: '+ ₹500', icon: Icons.person_rounded, color: Color(0xFF6C80D9), incoming: true),
    const TransactionRow(name: 'Metro Recharge', detail: '9:05 AM · Travel', amount: '- ₹120', icon: Icons.train_rounded, color: Color(0xFF46A994)),
    const TransactionRow(name: 'Movie tickets', detail: '8:30 AM · Entertainment', amount: '- ₹420', icon: Icons.movie_rounded, color: Color(0xFFB16BD2)),
  ]));
}

class RewardsPage extends StatelessWidget {
  const RewardsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Rewards')), body: ListView(padding: const EdgeInsets.all(20), children: [
    Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF6458E8), Color(0xFF30277F)]), borderRadius: BorderRadius.circular(26)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 40), SizedBox(height: 18), Text('Your reward zone', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)), SizedBox(height: 6), Text('Discover offers and celebrate every little win.', style: TextStyle(color: Colors.white70))])),
    const SizedBox(height: 22), const _RewardTile(icon: Icons.local_cafe_rounded, title: 'Coffee treat', subtitle: 'Sample offer · 10% off', tag: 'DEMO'),
    const _RewardTile(icon: Icons.shopping_bag_rounded, title: 'Shopping days', subtitle: 'Sample offer · Extra savings', tag: 'NEW'),
    const _RewardTile(icon: Icons.movie_rounded, title: 'Movie time', subtitle: 'Sample offer · Weekend special', tag: 'HOT'),
  ]));
}
class _RewardTile extends StatelessWidget {
  final IconData icon; final String title, subtitle, tag;
  const _RewardTile({required this.icon, required this.title, required this.subtitle, required this.tag});
  @override
  Widget build(BuildContext context) => Card(elevation: 0, margin: const EdgeInsets.only(bottom: 12), child: ListTile(contentPadding: const EdgeInsets.all(10), leading: CircleAvatar(radius: 25, child: Icon(icon)), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(subtitle), trailing: Text(tag, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 10))));
}

class ProfilePage extends StatelessWidget {
  final VoidCallback onTheme; final ValueChanged<String> onLanguage; final String language; final bool dark;
  const ProfilePage({super.key, required this.onTheme, required this.onLanguage, required this.language, required this.dark});
  static const languages = ['English', 'हिन्दी', 'اردو', 'বাংলা', 'தமிழ்', 'తెలుగు', 'मराठी', 'ગુજરાતી', 'ಕನ್ನಡ', 'മലയാളം', 'ਪੰਜਾਬੀ', 'Español', 'Français', 'العربية', '中文', '日本語'];
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Profile & settings')), body: ListView(padding: const EdgeInsets.all(20), children: [
    const SizedBox(height: 12), const Center(child: CircleAvatar(radius: 42, child: Icon(Icons.person_rounded, size: 42))), const SizedBox(height: 12),
    const Center(child: Text('FastPay User', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))), const Center(child: Text('Demo profile', style: TextStyle(color: Colors.grey))),
    const SizedBox(height: 28), const Text('PREFERENCES', style: TextStyle(fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.bold, color: Colors.grey)),
    SwitchListTile(contentPadding: EdgeInsets.zero, secondary: const Icon(Icons.dark_mode_outlined), title: const Text('Dark theme'), value: dark, onChanged: (_) => onTheme()),
    ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.language_rounded), title: const Text('App language'), subtitle: Text(language), trailing: const Icon(Icons.chevron_right), onTap: () => showModalBottomSheet(context: context, showDragHandle: true, builder: (ctx) => ListView(shrinkWrap: true, children: languages.map((l) => ListTile(title: Text(l), trailing: l == language ? const Icon(Icons.check) : null, onTap: () { onLanguage(l); Navigator.pop(ctx); })).toList()))),
    const Divider(height: 30), const Text('APP', style: TextStyle(fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.bold, color: Colors.grey)),
    ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.security_rounded), title: const Text('Security centre'), onTap: () => _showDemo(context, 'Security centre', 'Security features are not active in this prototype.')),
    ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.help_outline_rounded), title: const Text('Help & support'), onTap: () => _showDemo(context, 'Help & support', 'Support information will be added here.')),
    ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.info_outline_rounded), title: const Text('About FastPay'), subtitle: const Text('Version 1.0.0 · UI prototype')),
    const SizedBox(height: 18), const Text('FastPay is a demo interface. It does not provide financial services or process payments.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.grey)),
  ]));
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
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF173D50), Color(0xFF176E72), Color(0xFF43A58A)]),
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const Icon(Icons.auto_awesome_rounded, color: Color(0xFFFFD987)), const SizedBox(width: 8), Text('FASTPAY ORIGINAL', style: TextStyle(color: Colors.white.withValues(alpha: .8), fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.bold))]),
            const SizedBox(height: 18),
            const Text('Small steps.\nSmarter money habits.', style: TextStyle(color: Colors.white, fontSize: 27, height: 1.12, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Text('A friendly space to practise planning, saving and thoughtful spending.', style: TextStyle(color: Colors.white.withValues(alpha: .82), height: 1.4)),
            const SizedBox(height: 20),
            Row(children: [const Icon(Icons.local_fire_department_rounded, color: Color(0xFFFFD987)), const SizedBox(width: 6), const Text('2-day learning streak', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)), const Spacer(), Text('$completed / 4 missions', style: const TextStyle(color: Colors.white70, fontSize: 12))]),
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
