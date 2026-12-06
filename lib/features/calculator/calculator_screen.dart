import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/localization/app_text.dart';
import '../rates/rates_provider.dart';
import '../settings/settings_provider.dart';

class CalculatorScreen extends StatefulWidget {
  final String? initialFrom;
  final String? initialTo;

  const CalculatorScreen({super.key, this.initialFrom, this.initialTo});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final TextEditingController _amountController = TextEditingController(text: "100");

  final Map<String, double> _demoToYer = {
    "YER": 1.0,
    "USD": 1530.0,
    "SAR": 408.0,
    "EUR": 1660.0,
    "AED": 416.0,
    "EGP": 31.5,
    "JOD": 2160.0,
  };

  String _from = "YER";
  String _to = "USD";
  String? _lastPreparedBaseCurrency;

  @override
  void initState() {
    super.initState();
    if (widget.initialFrom != null) _from = widget.initialFrom!;
    if (widget.initialTo != null) _to = widget.initialTo!;
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  double _parseAmount() {
    final text = _amountController.text.trim().replaceAll(",", ".");
    return double.tryParse(text) ?? 0.0;
  }

  double _convert({required double amount, required Map<String, double> toYer, required String from, required String to}) {
    final fromRate = toYer[from] ?? 1.0;
    final toRate = toYer[to] ?? 1.0;
    final inYer = amount * fromRate;
    return inYer / toRate;
  }

  String _fmt(double n) => NumberFormat("#,##0.########").format(n);

  void _swap() => setState(() { final temp = _from; _from = _to; _to = temp; });

  void _setQuickAmount(String v) {
    _amountController.text = v;
    _amountController.selection = TextSelection.fromPosition(TextPosition(offset: _amountController.text.length));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final ratesProvider = context.watch<RatesProvider>();
    final lang = settings.languageCode;
    String t(String key) => AppText.tr(lang, key);
    final colorScheme = Theme.of(context).colorScheme;

    final toYer = ratesProvider.toYer.isNotEmpty ? ratesProvider.toYer : _demoToYer;
    final currencies = toYer.keys.toList()..sort();
    final baseCurrency = settings.baseCurrency.trim().toUpperCase();

    if (widget.initialFrom == null && _lastPreparedBaseCurrency != baseCurrency) {
      _from = baseCurrency;
      _to = widget.initialTo?.trim().toUpperCase() ?? "USD";
      _lastPreparedBaseCurrency = baseCurrency;
    }

    if (!toYer.containsKey(_from)) _from = "YER";
    if (!toYer.containsKey(_to)) _to = currencies.firstWhere((c) => c != _from, orElse: () => "USD");

    final amount = _parseAmount();
    final result = _convert(amount: amount, toYer: toYer, from: _from, to: _to);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [colorScheme.primary, colorScheme.primary.withOpacity(0.8)]),
            borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
          ),
        ),
        title: Text(t('calculatorTab'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: 0.5)),
        toolbarHeight: 80,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _TopCard(title: t('calculatorConvertTitle'), swapTooltip: t('swap'), fromLabel: t('from'), toLabel: t('to'), from: _from, to: _to, currencies: currencies, onFromChanged: (v) => setState(() => _from = v), onToChanged: (v) => setState(() => _to = v), onSwap: _swap),
              const SizedBox(height: 14),
              _AmountCard(title: t('amount'), hint: t('enterAmount'), controller: _amountController, onChanged: (_) => setState(() {}), onQuick: _setQuickAmount),
              const SizedBox(height: 14),
              _ResultCard(title: t('result'), amount: amount, from: _from, result: result, to: _to, fmt: _fmt),
              const SizedBox(height: 14),
              _HintCard(text: t('calculatorHint')),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopCard extends StatelessWidget {
  final String title;
  final String swapTooltip;
  final String fromLabel;
  final String toLabel;
  final String from;
  final String to;
  final List<String> currencies;
  final ValueChanged<String> onFromChanged;
  final ValueChanged<String> onToChanged;
  final VoidCallback onSwap;

  const _TopCard({required this.title, required this.swapTooltip, required this.fromLabel, required this.toLabel, required this.from, required this.to, required this.currencies, required this.onFromChanged, required this.onToChanged, required this.onSwap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [colorScheme.primary, colorScheme.primary.withOpacity(0.8)]),
        boxShadow: [BoxShadow(color: colorScheme.primary.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 40, height: 40),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900))),
              IconButton(onPressed: onSwap, icon: const Icon(Icons.sync_alt_rounded, color: Colors.white), tooltip: swapTooltip, style: IconButton.styleFrom(backgroundColor: Colors.white.withOpacity(0.15))),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _DropdownBox(label: fromLabel, value: from, items: currencies, onChanged: onFromChanged)),
              const SizedBox(width: 12),
              Expanded(child: _DropdownBox(label: toLabel, value: to, items: currencies, onChanged: onToChanged)),
            ],
          ),
        ],
      ),
    );
  }
}

class _DropdownBox extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  const _DropdownBox({required this.label, required this.value, required this.items, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white.withOpacity(0.1))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.white.withOpacity(0.8), fontWeight: FontWeight.w700, fontSize: 11)),
          const SizedBox(height: 4),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor: colorScheme.surface,
              iconEnabledColor: Colors.white,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16),
              items: items.map((c) => DropdownMenuItem<String>(value: c, child: Text(c, style: TextStyle(color: colorScheme.onSurface)))).toList(),
              onChanged: (v) { if (v != null) onChanged(v); },
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountCard extends StatelessWidget {
  final String title;
  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final void Function(String) onQuick;

  const _AmountCard({required this.title, required this.hint, required this.controller, required this.onChanged, required this.onQuick});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.secondary.withOpacity(0.14)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: colorScheme.onSurface)),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: onChanged,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: colorScheme.onSurface),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: colorScheme.onSurface.withOpacity(0.5)),
              prefixIcon: Icon(
                Icons.edit_rounded,
                color: Color.lerp(colorScheme.primary, colorScheme.secondary, 0.35),
              ),
              suffixIcon: controller.text.isNotEmpty ? IconButton(icon: Icon(Icons.clear_rounded, color: colorScheme.onSurface.withOpacity(0.5)), onPressed: () { controller.clear(); onChanged(""); }) : null,
              filled: true,
              fillColor: colorScheme.onSurface.withOpacity(0.05),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _QuickChip(label: "10", onTap: () => onQuick("10")),
                const SizedBox(width: 8),
                _QuickChip(label: "50", onTap: () => onQuick("50")),
                const SizedBox(width: 8),
                _QuickChip(label: "100", onTap: () => onQuick("100")),
                const SizedBox(width: 8),
                _QuickChip(label: "1000", onTap: () => onQuick("1000")),
                const SizedBox(width: 8),
                _QuickChip(label: "5000", onTap: () => onQuick("5000")),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(color: colorScheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: colorScheme.primary.withOpacity(0.2))),
        child: Text(label, style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.w800, fontSize: 13)),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String title;
  final double amount;
  final String from;
  final double result;
  final String to;
  final String Function(double) fmt;

  const _ResultCard({required this.title, required this.amount, required this.from, required this.result, required this.to, required this.fmt});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      width: double.infinity,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.secondary.withOpacity(0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: colorScheme.secondary)),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(fmt(result), style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.w900, fontSize: 28)),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  to,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    color: colorScheme.secondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text("${fmt(amount)} $from =", style: TextStyle(color: colorScheme.onSurface.withOpacity(0.5), fontWeight: FontWeight.w700, fontSize: 14)),
        ],
      ),
    );
  }
}

class _HintCard extends StatelessWidget {
  final String text;
  const _HintCard({required this.text});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: colorScheme.primary.withOpacity(0.05), borderRadius: BorderRadius.circular(20), border: Border.all(color: colorScheme.secondary.withOpacity(0.22))),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: colorScheme.secondary, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: TextStyle(color: colorScheme.onSurface.withOpacity(0.8), fontSize: 12, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
