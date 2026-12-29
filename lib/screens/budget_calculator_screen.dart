import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/country.dart';
import '../theme/app_theme.dart';
import '../viewmodels/budget_view_model.dart';

/// Budget & Currency Calculator View wired to [BudgetViewModel] (MVVM).
class BudgetCalculatorScreen extends StatelessWidget {
  final Country country;

  const BudgetCalculatorScreen({super.key, required this.country});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<BudgetViewModel>(
      create: (_) => BudgetViewModel(country: country),
      child: _BudgetCalculatorView(country: country),
    );
  }
}

class _BudgetCalculatorView extends StatefulWidget {
  final Country country;

  const _BudgetCalculatorView({required this.country});

  @override
  State<_BudgetCalculatorView> createState() => _BudgetCalculatorViewState();
}

class _BudgetCalculatorViewState extends State<_BudgetCalculatorView> {
  final TextEditingController _amountCtrl = TextEditingController(text: '50000');

  String _formatNum(double value) {
    final rounded = value.round();
    final str = rounded.toString();
    final buf = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buf.write(',');
      buf.write(str[i]);
    }
    return buf.toString();
  }

  String _formatCompactLocal(double value) {
    if (value >= 100) return _formatNum(value);
    return value.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BudgetViewModel>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final c = widget.country;
    final accentText = isDark
        ? Color.lerp(c.primaryColor, Colors.white, 0.45)!
        : c.primaryColor;
    final conv = vm.converted;

    return Scaffold(
      backgroundColor: AppColors.getBg(context),
      appBar: AppBar(
        backgroundColor: AppColors.getBg(context),
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: AppColors.getText(context),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          '${c.flagEmoji} Budget & Currency',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: AppColors.getText(context),
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${c.name.toUpperCase()} / TRIP PLANNER',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: accentText,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Estimate Your Trip',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: AppColors.getText(context),
              ),
            ),
            const SizedBox(height: 16),

            // Total Estimate Hero Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1F2A48), Color(0xFF101830), Color(0xFF0A0F1E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.35),
                  width: 1.3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.navyInk.withValues(alpha: 0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'ESTIMATED TRIP TOTAL',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.4,
                          color: AppColors.gold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${vm.days.round()}d • ${vm.travelers} ${vm.travelers == 1 ? 'person' : 'people'}',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'PKR ${_formatNum(vm.totalPkr)}',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    children: [
                      _heroChip('USD \$${_formatNum(vm.totalUsd)}', AppColors.mint),
                      _heroChip(
                        '${vm.budget.currencyCode} ${vm.budget.currencySymbol}${_formatNum(vm.totalLocal)}',
                        AppColors.gold,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _breakdownCol('Stay (40%)', '\$${_formatNum(vm.totalUsd * 0.4)}'),
                      _breakdownCol('Food (30%)', '\$${_formatNum(vm.totalUsd * 0.3)}'),
                      _breakdownCol('Local (30%)', '\$${_formatNum(vm.totalUsd * 0.3)}'),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Controls Card (Style, Days, Travelers)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.getCardBg(context),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.getBorder(context)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Travel Style',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.getText(context),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _styleButton(vm, 0, '🎒', 'Budget', '\$${vm.budget.dailyBackpackerUsd.round()}/d', isDark),
                      const SizedBox(width: 8),
                      _styleButton(vm, 1, '🏨', 'Comfort', '\$${vm.budget.dailyComfortUsd.round()}/d', isDark),
                      const SizedBox(width: 8),
                      _styleButton(vm, 2, '✨', 'Luxury', '\$${vm.budget.dailyLuxuryUsd.round()}/d', isDark),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Trip Duration',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.getText(context),
                        ),
                      ),
                      Text(
                        '${vm.days.round()} ${vm.days.round() == 1 ? 'Day' : 'Days'}',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: AppColors.getCoral(context),
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: vm.days,
                    min: 1,
                    max: 14,
                    divisions: 13,
                    activeColor: AppColors.coral,
                    inactiveColor: isDark
                        ? AppColors.darkCardBorder
                        : AppColors.creamAccent,
                    onChanged: vm.setDays,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Travelers',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.getText(context),
                        ),
                      ),
                      Row(
                        children: [
                          _roundStepBtn(Icons.remove_rounded, vm.decrementTravelers, isDark),
                          SizedBox(
                            width: 34,
                            child: Text(
                              '${vm.travelers}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: AppColors.getText(context),
                              ),
                            ),
                          ),
                          _roundStepBtn(Icons.add_rounded, vm.incrementTravelers, isDark),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Live Currency Converter
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.getCardBg(context),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.getBorder(context)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('💱', style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Quick Currency Converter',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.getText(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _currencyChip(vm, 'PKR', 'PKR', isDark),
                      const SizedBox(width: 8),
                      _currencyChip(vm, 'USD', 'USD', isDark),
                      const SizedBox(width: 8),
                      _currencyChip(vm, 'LOCAL', vm.budget.currencyCode, isDark),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: vm.setInputAmount,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.getText(context),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Enter amount…',
                      hintStyle: TextStyle(color: AppColors.getSubtext(context)),
                      filled: true,
                      fillColor: isDark
                          ? AppColors.darkBackground
                          : AppColors.warmCream,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: Icon(
                        Icons.payments_rounded,
                        color: AppColors.getCoral(context),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _convertedBox(
                          'Local (${vm.budget.currencyCode})',
                          '${vm.budget.currencySymbol}${_formatCompactLocal(conv.local)}',
                          AppColors.coral,
                          isDark,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _convertedBox(
                          'US Dollars',
                          '\$${_formatCompactLocal(conv.usd)}',
                          AppColors.mint,
                          isDark,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _convertedBox(
                          'Pak Rupee',
                          '₨${_formatNum(conv.pkr)}',
                          AppColors.sky,
                          isDark,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'Money Tips & Etiquette',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.getText(context),
              ),
            ),
            const SizedBox(height: 10),
            _infoCard('💸', 'Tipping Guideline', vm.budget.tippingGuideline, AppColors.gold, isDark),
            const SizedBox(height: 8),
            _infoCard('💳', 'Cash vs Card', vm.budget.cashOrCardAdvice, AppColors.sky, isDark),
            const SizedBox(height: 8),
            _infoCard('🛍️', 'Bargaining Tip', vm.budget.bargainingTip, AppColors.mint, isDark),

            const SizedBox(height: 20),

            Text(
              'Safety & Travel Essentials',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.getText(context),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _emergencyTile('Police', vm.emergency.police, AppColors.coral),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _emergencyTile('Ambulance', vm.emergency.ambulance, AppColors.rose),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _infoCard('☎️', 'Tourist Hotline', vm.emergency.touristHotline, AppColors.coral, isDark),
            const SizedBox(height: 8),
            _infoCard('💧', 'Tap Water', vm.emergency.tapWaterSafety, AppColors.sky, isDark),
            const SizedBox(height: 8),
            _infoCard('🔌', 'Plug Type', vm.emergency.plugType, AppColors.lavender, isDark),
            const SizedBox(height: 8),
            _infoCard('📶', 'SIM & Data', vm.emergency.simCardAdvice, AppColors.mint, isDark),
          ],
        ),
      ),
    );
  }

  Widget _heroChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: color),
      ),
    );
  }

  Widget _breakdownCol(String label, String amount) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.white60,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _styleButton(
    BudgetViewModel vm,
    int index,
    String emoji,
    String label,
    String price,
    bool isDark,
  ) {
    final active = vm.styleIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => vm.setStyleIndex(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: active
                ? AppColors.coral
                : (isDark ? AppColors.darkBackground : AppColors.warmCream),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: active
                  ? AppColors.coral
                  : (isDark ? AppColors.darkCardBorder : AppColors.creamAccent),
            ),
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: active ? Colors.white : AppColors.getText(context),
                ),
              ),
              Text(
                price,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: active ? Colors.white70 : AppColors.getSubtext(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roundStepBtn(IconData icon, VoidCallback onTap, bool isDark) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBackground : AppColors.warmCream,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : AppColors.creamAccent,
          ),
        ),
        child: Icon(icon, size: 18, color: AppColors.getCoral(context)),
      ),
    );
  }

  Widget _currencyChip(
    BudgetViewModel vm,
    String key,
    String label,
    bool isDark,
  ) {
    final active = vm.convertFrom == key;
    return GestureDetector(
      onTap: () => vm.setConvertFrom(key),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active
              ? (isDark ? AppColors.coral : AppColors.navyInk)
              : (isDark ? AppColors.darkBackground : AppColors.warmCream),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: active ? Colors.white : AppColors.getText(context),
          ),
        ),
      ),
    );
  }

  Widget _convertedBox(String label, String value, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.16 : 0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: AppColors.getSubtext(context),
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
                color: isDark ? Color.lerp(color, Colors.white, 0.35) : color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emergencyTile(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.getCardBg(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: AppColors.getText(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(
    String emoji,
    String title,
    String body,
    Color color,
    bool isDark,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.getCardBg(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.18 : 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 16)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.getText(context),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: AppColors.getSubtext(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
