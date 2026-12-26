import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/monesa_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/widgets/liquid_glass.dart';
import '../dashboard/finance_provider.dart';
import '../dashboard/models.dart';

Future<void> showExpenseModal(
  BuildContext context, {
  required List<WalletModel> wallets,
  required List<CategoryModel> categories,
  required int currentWeeklyRemaining,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _ExpenseModal(
      wallets: wallets,
      categories: categories.where((c) => c.kind == 'expense').toList(),
      currentWeeklyRemaining: currentWeeklyRemaining,
    ),
  );
}

class _ExpenseModal extends ConsumerStatefulWidget {
  const _ExpenseModal({
    required this.wallets,
    required this.categories,
    required this.currentWeeklyRemaining,
  });

  final List<WalletModel> wallets;
  final List<CategoryModel> categories;
  final int currentWeeklyRemaining;

  @override
  ConsumerState<_ExpenseModal> createState() => _ExpenseModalState();
}

class _ExpenseModalState extends ConsumerState<_ExpenseModal> {
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  late String _selectedWalletId;
  String? _selectedCategoryId;
  final bool _countsWeekly = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final preferred = widget.wallets.where((w) => w.brandKey == 'ovo').firstOrNull ?? widget.wallets.firstOrNull;
    _selectedWalletId = preferred?.id ?? '';
    _selectedCategoryId = widget.categories.firstOrNull?.id;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  int get _parsedAmount => int.tryParse(_amountCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  Future<void> _submit() async {
    final title = _titleCtrl.text.trim();
    final amount = _parsedAmount;
    if (_selectedWalletId.isEmpty || title.isEmpty || amount <= 0) {
      setState(() => _error = 'Isi nama pengeluaran (misal: Cafe A) dan nominal > 0.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    final err = await ref.read(financeActionsProvider).recordExpense(
          walletId: _selectedWalletId,
          categoryId: _selectedCategoryId,
          amount: amount,
          title: title,
          countsTowardWeeklyBudget: _countsWeekly,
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
    final nextRem = (widget.currentWeeklyRemaining - _parsedAmount).clamp(0, widget.currentWeeklyRemaining);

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
                      Text('Catat Pengeluaran', style: MoneSaTheme.displayNum(context, size: 19)),
                      const Spacer(),
                      IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
                    ],
                  ),
                  Text(
                    'Otomatis mengurangi saldo kantong & uang jajan minggu ini.',
                    style: TextStyle(fontSize: 12.5, color: c.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  Text('Nama Pengeluaran / Tempat', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.textSecondary)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(hintText: 'Contoh: Cafe A, Kopi, GrabBike...'),
                  ),
                  const SizedBox(height: 14),
                  Text('Nominal Pengeluaran (Rp)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.textSecondary)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _amountCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                    style: MoneSaTheme.displayNum(context, size: 18),
                    decoration: const InputDecoration(hintText: '59000', prefixText: 'Rp '),
                  ),
                  const SizedBox(height: 14),
                  Text('Bayar Pakai Kantong', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.textSecondary)),
                  const SizedBox(height: 8),
                  Row(
                    children: widget.wallets.take(4).map((w) {
                      final selected = w.id == _selectedWalletId;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => setState(() => _selectedWalletId = w.id),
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
                  if (widget.categories.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text('Kategori', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.textSecondary)),
                    const SizedBox(height: 8),
                    // Liquid Glass Pill Chips — 100% theme-aware (no native white popup!)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.categories.map((cat) {
                        final selected = cat.id == _selectedCategoryId;
                        return InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: () => setState(() => _selectedCategoryId = cat.id),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                            decoration: BoxDecoration(
                              color: selected ? c.emeraldSoft : c.inputBg,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: selected ? c.emerald : c.inputBorder),
                            ),
                            child: Text(
                              cat.name,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: selected ? c.emerald : c.textSecondary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    decoration: BoxDecoration(
                      color: c.emeraldSoft,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: c.emerald.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      'Sisa uang jajan: ${CurrencyFormatter.format(widget.currentWeeklyRemaining)} → ${CurrencyFormatter.format(nextRem)}',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.emerald),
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
                    child: Text(
                      _saving ? 'Menyimpan...' : 'Simpan & Kurangi Otomatis',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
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
