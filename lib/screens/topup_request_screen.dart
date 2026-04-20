import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';

class TopupRequestScreen extends StatefulWidget {
  const TopupRequestScreen({super.key});

  @override
  State<TopupRequestScreen> createState() => _TopupRequestScreenState();
}

class _TopupRequestScreenState extends State<TopupRequestScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final _formKey = GlobalKey<FormState>();
  final _amtCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _submitting = false;

  List<TopupRequest> _requests = [];
  bool _loadingReqs = true;

  // Quick amount shortcuts
  final _quickAmounts = [10000.0, 50000.0, 100000.0, 500000.0];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() => _loadingReqs = true);
    try {
      final reqs = await ApiService().getMyTopupRequests();
      if (mounted)
        setState(() {
          _requests = reqs;
          _loadingReqs = false;
        });
    } catch (_) {
      if (mounted) setState(() => _loadingReqs = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      await ApiService().requestTopup(
        double.parse(_amtCtrl.text),
        notes: _noteCtrl.text.trim(),
      );
      if (mounted) {
        _amtCtrl.clear();
        _noteCtrl.clear();
        showSnack(
            context, 'Top-up request submitted! Admin will review shortly.');
        _tabs.animateTo(1);
        _loadRequests();
      }
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Top-Up Request'),
          bottom: TabBar(
            controller: _tabs,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            indicatorColor: Colors.white,
            tabs: const [
              Tab(text: 'Request Funds'),
              Tab(text: 'My Requests'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabs,
          children: [
            LoadingOverlay(
              isLoading: _submitting,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),

                      // Icon
                      Center(
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                              color: AppColors.secondary.withOpacity(0.1),
                              shape: BoxShape.circle),
                          child: const Icon(Icons.add_circle_outline,
                              color: AppColors.secondary, size: 38),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Center(
                        child: Text(
                          'Request a top-up from admin.\nFunds will be credited once approved.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: AppColors.textGrey, fontSize: 13),
                        ),
                      ),
                      const SizedBox(height: 28),

                      const Text('Amount (TZS)',
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: AppColors.textDark)),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _amtCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'^\d+\.?\d{0,2}'))
                        ],
                        decoration: const InputDecoration(
                          hintText: '0.00',
                          prefixText: 'TZS  ',
                          prefixIcon: Icon(Icons.attach_money,
                              color: AppColors.textGrey),
                        ),
                        validator: (v) {
                          if (v!.isEmpty) return 'Amount is required';
                          final amt = double.tryParse(v);
                          if (amt == null || amt <= 0)
                            return 'Enter a valid amount';
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // Quick amount chips
                      Wrap(
                        spacing: 8,
                        children: _quickAmounts
                            .map((a) => ActionChip(
                                  label: Text(
                                      '${(a / 1000).toStringAsFixed(0)}K',
                                      style: const TextStyle(fontSize: 12)),
                                  backgroundColor:
                                      AppColors.primary.withOpacity(0.08),
                                  side: BorderSide(
                                      color:
                                          AppColors.primary.withOpacity(0.3)),
                                  onPressed: () => setState(() =>
                                      _amtCtrl.text = a.toStringAsFixed(0)),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 20),

                      const Text('Note (optional)',
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: AppColors.textDark)),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _noteCtrl,
                        maxLines: 3,
                        maxLength: 200,
                        decoration: const InputDecoration(
                          hintText: 'Reason for top-up request...',
                        ),
                      ),
                      const SizedBox(height: 28),

                      ElevatedButton.icon(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondary),
                        icon: const Icon(Icons.send_outlined),
                        label: const Text('Submit Request'),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            RefreshIndicator(
              onRefresh: _loadRequests,
              child: _loadingReqs
                  ? const Center(child: CircularProgressIndicator())
                  : _requests.isEmpty
                      ? const EmptyState(
                          icon: Icons.inbox_outlined,
                          message: 'No top-up requests yet')
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _requests.length,
                          itemBuilder: (_, i) =>
                              TopupRequestTile(req: _requests[i]),
                        ),
            ),
          ],
        ),
      );

  @override
  void dispose() {
    _tabs.dispose();
    _amtCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }
}
