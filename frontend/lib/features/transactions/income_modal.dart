import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/monesa_theme.dart';
import '../../core/widgets/liquid_glass.dart';
import '../dashboard/finance_provider.dart';
import '../dashboard/models.dart';

Future<void> showIncomeModal(BuildContext context, List<WalletModel> wallets) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _IncomeModal(wallets: wallets),
  );
}

class _IncomeModal extends ConsumerStatefulWidget {
  const _IncomeModal({required this.wallets});
  final List<WalletModel> wallets;

  @override
  ConsumerState<_IncomeModal> createState() => _IncomeModalState();
}

class _IncomeModalState extends ConsumerState<_IncomeModal> {
  final _titleCtrl = TextEditingController(text: 'Uang Jajan Minggu Ini');
  final _amountCtrl = TextEditingController();
  late String _selectedWalletId;
  bool _isWeeklyAllowance = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final preferred = widget.wallets.where((w) => w.brandKey == 'ovo').firstOrNull ?? widget.wallets.firstOrNull;
    _selectedWalletId = preferred?.id ?? '';
    _isWeeklyAllowance = preferred?.isSavingPocket == false;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = int.tryParse(_amountCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final title = _titleCtrl.text.trim();
    if (_selectedWalletId.isEmpty || amount <= 0 || title.isEmpty) {
      setState(() => _error = 'Isi keterangan, pilih kantong, dan masukkan nominal > 0.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    final err = await ref.read(financeActionsProvider).recordIncome(
          walletId: _selectedWalletId,
          amount: amount,
          title: title,
          isWeeklyAllowance: _isWeeklyAllowance,
        );
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _saving = false;
        _error = err;
      });
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        left: 16,
        right: 16,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: c.glassModalBg,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: c.glassBorder),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text('+ Input Duit Masuk', style: MoneSaTheme.displayNum(context, size: 19)),
                      const Spacer(),
                      IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
                    ],
                  ),
                  Text(
                    'Saldo hanya menampilkan uang yang benar-benar kamu input.',
                    style: TextStyle(fontSize: 12.5, color: c.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  Text('Keterangan Duit Masuk', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.textSecondary)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(hintText: 'Uang Jajan Minggu Ini, Gaji, Bonus...'),
                  ),
                  const SizedBox(height: 14),
                  Text('Nominal (Rp)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.textSecondary)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _amountCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: MoneSaTheme.displayNum(context, size: 18),
                    decoration: const InputDecoration(hintText: '275000', prefixText: 'Rp '),
                  ),
                  const SizedBox(height: 14),
                  Text('Masuk ke Kantong', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.textSecondary)),
                  const SizedBox(height: 8),
                  Row(
                    children: widget.wallets.take(4).map((w) {
                      final selected = w.id == _selectedWalletId;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => setState(() {
                              _selectedWalletId = w.id;
                              _isWeeklyAllowance = !w.isSavingPocket;
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                              decoration: BoxDecoration(
                                color: selected ? c.emeraldSoft : c.inputBg,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: selected ? c.emerald : c.inputBorder),
                              ),
                              child: Column(
                                children: [
                                  BrandLogoBadge(brandKey: w.brandKey, size: 30),
                                  const SizedBox(height: 5),
                                  Text(
                                    w.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c.textPrimary),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => setState(() => _isWeeklyAllowance = !_isWeeklyAllowance),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: c.inputBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: c.inputBorder),
                      ),
                      child: Row(
                        children: [
                          Checkbox(
                            value: _isWeeklyAllowance,
                            activeColor: c.emerald,
                            onChanged: (v) => setState(() => _isWeeklyAllowance = v ?? false),
                          ),
                          Expanded(
                            child: Text(
                              'Masukkan juga sebagai Uang Jajan Mingguan',
                              style: TextStyle(fontSize: 12.5, color: c.textPrimary, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, style: TextStyle(color: c.rose, fontSize: 12.5, fontWeight: FontWeight.w600)),
                  ],
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: _saving ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: c.accentPrimary,
                      foregroundColor: c.accentPrimaryFg,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                    ),
                    child: Text(_saving ? 'Menyimpan...' : 'Simpan Duit Masuk', style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
