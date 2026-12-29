import 'package:flutter/foundation.dart';
import '../models/country.dart';

/// MVVM ViewModel for Trip Budget & Currency Calculator math/state.
class BudgetViewModel extends ChangeNotifier {
  final Country country;

  BudgetViewModel({required this.country});

  int _styleIndex = 1; // 0: Budget, 1: Comfort, 2: Luxury
  double _days = 5;
  int _travelers = 1;
  String _convertFrom = 'PKR';
  double _inputAmount = 50000;

  int get styleIndex => _styleIndex;
  double get days => _days;
  int get travelers => _travelers;
  String get convertFrom => _convertFrom;
  TravelBudgetInfo get budget => country.budgetInfo;
  TravelEmergencyInfo get emergency => country.emergencyInfo;

  double get dailyUsdPerPerson {
    switch (_styleIndex) {
      case 0:
        return budget.dailyBackpackerUsd;
      case 2:
        return budget.dailyLuxuryUsd;
      default:
        return budget.dailyComfortUsd;
    }
  }

  double get pkrPerUsd {
    if (budget.exchangeRateToUsd > 0 && budget.exchangeRateToPkr > 0) {
      return budget.exchangeRateToUsd * budget.exchangeRateToPkr;
    }
    return 278.0;
  }

  double get totalUsd => dailyUsdPerPerson * _days * _travelers;
  double get totalPkr => totalUsd * pkrPerUsd;
  double get totalLocal => totalUsd * budget.exchangeRateToUsd;

  ({double usd, double pkr, double local}) get converted {
    if (_inputAmount <= 0) return (usd: 0, pkr: 0, local: 0);
    double usd;
    if (_convertFrom == 'USD') {
      usd = _inputAmount;
    } else if (_convertFrom == 'LOCAL') {
      usd = budget.exchangeRateToUsd > 0
          ? _inputAmount / budget.exchangeRateToUsd
          : _inputAmount;
    } else {
      usd = pkrPerUsd > 0 ? _inputAmount / pkrPerUsd : _inputAmount / 278.0;
    }
    return (
      usd: usd,
      pkr: usd * pkrPerUsd,
      local: usd * budget.exchangeRateToUsd,
    );
  }

  void setStyleIndex(int index) {
    _styleIndex = index;
    notifyListeners();
  }

  void setDays(double days) {
    _days = days;
    notifyListeners();
  }

  void incrementTravelers() {
    if (_travelers < 6) {
      _travelers++;
      notifyListeners();
    }
  }

  void decrementTravelers() {
    if (_travelers > 1) {
      _travelers--;
      notifyListeners();
    }
  }

  void setConvertFrom(String code) {
    _convertFrom = code;
    notifyListeners();
  }

  void setInputAmount(String rawText) {
    _inputAmount =
        double.tryParse(rawText.replaceAll(',', '').trim()) ?? 0;
    notifyListeners();
  }
}
