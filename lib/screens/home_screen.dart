import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';
import 'send_screen.dart';
import 'topup_request_screen.dart';
import 'transactions_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  final _pages = const [
    _DashboardTab(),
    TransactionsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(index: _tab, children: _pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          backgroundColor: Colors.white,
          indicatorColor: AppColors.primary.withOpacity(0.12),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home'),
            NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: 'History'),
            NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profile'),
          ],
        ),
      );
}

class _DashboardTab extends StatefulWidget {
  const _DashboardTab();

  @override
  State<_DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<_DashboardTab> {
  Wallet? _wallet;
  User? _user;
  List<Transaction> _recent = [];
  bool _loadingWallet = true;
  bool _loadingTx = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await Future.wait([_loadWallet(), _loadUser(), _loadTx()]);
  }

  Future<void> _loadWallet() async {
    setState(() => _loadingWallet = true);
    try {
      final w = await ApiService().getBalance();
      if (mounted)
        setState(() {
          _wallet = w;
          _loadingWallet = false;
        });
    } catch (_) {
      if (mounted) setState(() => _loadingWallet = false);
    }
  }

  Future<void> _loadUser() async {
    try {
      final u = await ApiService().getMe();
      if (mounted) setState(() => _user = u);
    } catch (_) {}
  }

  Future<void> _loadTx() async {
    setState(() => _loadingTx = true);
    try {
      final txs = await ApiService().getTransactions();
      if (mounted)
        setState(() {
          _recent = txs.take(5).toList();
          _loadingTx = false;
        });
    } catch (_) {
      if (mounted) setState(() => _loadingTx = false);
    }
  }

  void _openSend() => Navigator.push(
          context, MaterialPageRoute(builder: (_) => const SendScreen()))
      .then((_) => _load());
  void _openTopup() => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const TopupRequestScreen()))
      .then((_) => _load());
  void _openHistory() => Navigator.push(
      context, MaterialPageRoute(builder: (_) => const TransactionsScreen()));

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Greeting
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            'Hello, ${_user?.fullName.split(' ').first ?? 'there'} 👋',
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark)),
                        const Text('Manage your wallet',
                            style: TextStyle(
                                color: AppColors.textGrey, fontSize: 14)),
                      ],
                    ),
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.primary.withOpacity(0.12),
                      child: Text(
                        _user != null ? _user!.fullName[0].toUpperCase() : '?',
                        style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 20),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Balance card
                BalanceCard(
                    wallet: _wallet,
                    loading: _loadingWallet,
                    onRefresh: _loadWallet),
                const SizedBox(height: 28),

                // Quick actions
                const SectionHeader(title: 'Quick Actions'),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ActionButton(
                        icon: Icons.send_rounded,
                        label: 'Send',
                        color: AppColors.primary,
                        onTap: _openSend),
                    ActionButton(
                        icon: Icons.add_circle_outline,
                        label: 'Top-Up',
                        color: AppColors.secondary,
                        onTap: _openTopup),
                    ActionButton(
                        icon: Icons.receipt_long_outlined,
                        label: 'History',
                        color: AppColors.accent,
                        onTap: _openHistory),
                    ActionButton(
                        icon: Icons.qr_code_scanner_rounded,
                        label: 'Scan',
                        color: Colors.purple,
                        onTap: () =>
                            showSnack(context, 'QR scanner coming soon!')),
                  ],
                ),
                const SizedBox(height: 28),

                // Recent transactions
                SectionHeader(
                  title: 'Recent Transactions',
                  trailing: TextButton(
                    onPressed: _openHistory,
                    child: const Text('See all',
                        style: TextStyle(color: AppColors.primary)),
                  ),
                ),
                const SizedBox(height: 12),

                if (_loadingTx)
                  const Center(
                      child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator()))
                else if (_recent.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: EmptyState(
                        icon: Icons.receipt_long_outlined,
                        message: 'No transactions yet'),
                  )
                else
                  ..._recent.map((tx) => TransactionTile(
                      tx: tx, currentWalletId: _wallet?.walletId)),
              ],
            ),
          ),
        ),
      );
}
