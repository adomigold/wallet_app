import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';

class SendScreen extends StatefulWidget {
  const SendScreen({super.key});

  @override
  State<SendScreen> createState() => _SendScreenState();
}

class _SendScreenState extends State<SendScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idCtrl = TextEditingController();
  final _amtCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _loading = false;

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    final confirm = await _showConfirm();
    if (confirm != true) return;

    setState(() => _loading = true);
    try {
      await ApiService().transfer(
        _idCtrl.text.trim(),
        double.parse(_amtCtrl.text),
        description: _descCtrl.text.trim(),
      );
      if (mounted) {
        showSnack(context, 'Transfer successful!');
        Navigator.pop(context);
      }
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<bool?> _showConfirm() => showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Confirm Transfer'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _confirmRow(
                  'To',
                  _idCtrl.text.trim().length > 20
                      ? '${_idCtrl.text.trim().substring(0, 8)}...${_idCtrl.text.trim().substring(_idCtrl.text.trim().length - 6)}'
                      : _idCtrl.text.trim()),
              _confirmRow('Amount', 'TZS ${_amtCtrl.text}'),
              if (_descCtrl.text.isNotEmpty)
                _confirmRow('Note', _descCtrl.text),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(minimumSize: const Size(100, 44)),
              child: const Text('Confirm'),
            ),
          ],
        ),
      );

  Widget _confirmRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
                width: 64,
                child: Text('$label:',
                    style: const TextStyle(
                        color: AppColors.textGrey, fontSize: 14))),
            Expanded(
                child: Text(value,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14))),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Send Money')),
        body: LoadingOverlay(
          isLoading: _loading,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Illustration
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          shape: BoxShape.circle),
                      child: const Icon(Icons.send_rounded,
                          color: AppColors.primary, size: 40),
                    ),
                  ),
                  const SizedBox(height: 28),

                  _label('Recipient User ID'),
                  TextFormField(
                    controller: _idCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Paste receiver UUID here',
                      prefixIcon:
                          Icon(Icons.person_outline, color: AppColors.textGrey),
                      suffixIcon: Icon(Icons.content_paste_outlined,
                          color: AppColors.textGrey),
                    ),
                    validator: (v) {
                      if (v!.trim().isEmpty) return 'Recipient ID is required';
                      final uuidRegex = RegExp(
                          r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$');
                      if (!uuidRegex.hasMatch(v.trim()))
                        return 'Enter a valid user ID (UUID format)';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  _label('Amount (TZS)'),
                  TextFormField(
                    controller: _amtCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'^\d+\.?\d{0,2}'))
                    ],
                    decoration: const InputDecoration(
                      hintText: '0.00',
                      prefixIcon:
                          Icon(Icons.attach_money, color: AppColors.textGrey),
                      prefixText: 'TZS  ',
                    ),
                    validator: (v) {
                      if (v!.isEmpty) return 'Amount is required';
                      final amt = double.tryParse(v);
                      if (amt == null || amt <= 0)
                        return 'Enter a valid amount';
                      if (amt > 1000000)
                        return 'Maximum transfer is TZS 1,000,000';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  _label('Note (optional)'),
                  TextFormField(
                    controller: _descCtrl,
                    maxLength: 100,
                    decoration: const InputDecoration(
                      hintText: 'e.g. Rent payment',
                      prefixIcon:
                          Icon(Icons.notes_outlined, color: AppColors.textGrey),
                    ),
                  ),
                  const SizedBox(height: 32),

                  ElevatedButton.icon(
                    onPressed: _send,
                    icon: const Icon(Icons.send_rounded),
                    label: const Text('Send Money'),
                  ),

                  const SizedBox(height: 12),
                  const Center(
                    child: Text(
                      'Transfers are instant and irreversible.\nPlease double-check the recipient ID.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textGrey, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: AppColors.textDark)),
      );

  @override
  void dispose() {
    _idCtrl.dispose();
    _amtCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }
}
