import 'package:flutter/material.dart';

import '../design_system.dart';
import '../models.dart';
import '../utils.dart';

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({
    super.key,
    required this.settings,
    required this.movements,
    required this.onSettingsChanged,
  });

  final AppSettings settings;
  final List<Movement> movements;
  final ValueChanged<AppSettings> onSettingsChanged;

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _balanceController;
  var _hasPendingChanges = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.settings.accountName);
    _balanceController = TextEditingController(
      text: widget.settings.initialBalance.toStringAsFixed(2),
    );
    _nameController.addListener(_markPending);
    _balanceController.addListener(_markPending);
  }

  void _markPending() {
    final hasChanges =
        _nameController.text != widget.settings.accountName ||
        _balanceController.text !=
            widget.settings.initialBalance.toStringAsFixed(2);
    if (hasChanges != _hasPendingChanges) {
      setState(() => _hasPendingChanges = hasChanges);
    }
  }

  @override
  void didUpdateWidget(covariant AccountsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.settings != widget.settings) {
      _nameController.text = widget.settings.accountName;
      _balanceController.text = widget.settings.initialBalance.toStringAsFixed(
        2,
      );
      _hasPendingChanges = false;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  void _save() {
    final initialBalance =
        double.tryParse(_balanceController.text.replaceAll(',', '.')) ?? 0;
    widget.onSettingsChanged(
      widget.settings.copyWith(
        accountName: _nameController.text.trim().isEmpty
            ? 'Mi efectivo'
            : _nameController.text.trim(),
        initialBalance: initialBalance,
      ),
    );
    setState(() => _hasPendingChanges = false);
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Cuenta guardada.')));
  }

  @override
  Widget build(BuildContext context) {
    final balance = totalBalance(widget.movements, widget.settings);
    final income = totalForType(widget.movements, MovementType.income);
    final expense = totalForType(widget.movements, MovementType.expense);

    return ListView(
      padding: kpPagePadding,
      children: [
        const Text('Cuentas', style: KpText.title),
        const SizedBox(height: KpSpace.x2),
        Container(
          padding: const EdgeInsets.all(KpSpace.x3),
          decoration: kpSurface(elevated: true, radius: KpRadius.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: KpColors.primaryContainer,
                      borderRadius: BorderRadius.circular(KpRadius.md),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: KpColors.primary,
                    ),
                  ),
                  const SizedBox(width: KpSpace.x2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.settings.accountName,
                          style: KpText.section,
                        ),
                        const Text('Principal', style: KpText.secondary),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: KpSpace.x4),
              const Text('Saldo acumulado', style: KpText.label),
              const SizedBox(height: 4),
              Text(
                formatMoney(widget.settings.currencySymbol, balance),
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                  color: balance >= 0 ? KpColors.success : KpColors.danger,
                ),
              ),
              const SizedBox(height: KpSpace.x3),
              Row(
                children: [
                  Expanded(
                    child: _Metric(
                      label: 'Ingresos',
                      icon: Icons.trending_up_rounded,
                      value: income,
                      color: KpColors.success,
                      symbol: widget.settings.currencySymbol,
                    ),
                  ),
                  const SizedBox(width: KpSpace.x2),
                  Expanded(
                    child: _Metric(
                      label: 'Gastos',
                      icon: Icons.trending_down_rounded,
                      value: expense,
                      color: KpColors.danger,
                      symbol: widget.settings.currencySymbol,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: KpSpace.x3),
        KpSectionHeader(
          title: 'Ajustes',
          trailing: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: _hasPendingChanges
                ? const _StatusChip(
                    key: ValueKey('pending'),
                    label: 'Pendiente',
                    color: KpColors.primary,
                  )
                : const _StatusChip(
                    key: ValueKey('saved'),
                    label: 'Guardado',
                    color: KpColors.success,
                  ),
          ),
        ),
        const SizedBox(height: KpSpace.x2),
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(labelText: 'Nombre de cuenta'),
        ),
        const SizedBox(height: KpSpace.x2),
        TextField(
          controller: _balanceController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Saldo inicial'),
        ),
        const SizedBox(height: KpSpace.x2),
        FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.save_rounded),
          label: const Text('Guardar cambios'),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.icon,
    required this.value,
    required this.color,
    required this.symbol,
  });

  final String label;
  final IconData icon;
  final double value;
  final Color color;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(KpSpace.x2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(KpRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: KpSpace.x1),
              Text(label, style: KpText.label),
            ],
          ),
          const SizedBox(height: KpSpace.x1),
          Text(
            formatMoney(symbol, value),
            style: TextStyle(color: color, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
