import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../widgets/widgets.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  List<Transaction> _txs = [];
  Wallet? _wallet;
  bool _loading = true;
  int _page = 1;
  bool _hasMore = true;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadAll();
    _scroll.addListener(_onScroll);
  }

  Future<void> _loadAll() async {
    await Future.wait([_loadWallet(), _loadTx(reset: true)]);
  }

  Future<void> _loadWallet() async {
    try {
      final w = await ApiService().getBalance();
      if (mounted) setState(() => _wallet = w);
    } catch (_) {}
  }

  Future<void> _loadTx({bool reset = false}) async {
    if (reset) {
      _page = 1;
      _hasMore = true;
    }
    if (!_hasMore) return;
    setState(() => _loading = true);
    try {
      final txs = await ApiService().getTransactions(page: _page);
      if (mounted) {
        setState(() {
          if (reset)
            _txs = txs;
          else
            _txs.addAll(txs);
          _hasMore = txs.length == 20;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200 &&
        !_loading &&
        _hasMore) {
      _page++;
      _loadTx();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Transaction History')),
        body: RefreshIndicator(
          onRefresh: _loadAll,
          child: _txs.isEmpty && _loading
              ? const Center(child: CircularProgressIndicator())
              : _txs.isEmpty
                  ? const EmptyState(
                      icon: Icons.receipt_long_outlined,
                      message: 'No transactions yet')
                  : ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.all(16),
                      itemCount: _txs.length + (_hasMore ? 1 : 0),
                      itemBuilder: (_, i) {
                        if (i == _txs.length) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }
                        return TransactionTile(
                            tx: _txs[i], currentWalletId: _wallet?.walletId);
                      },
                    ),
        ),
      );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }
}
