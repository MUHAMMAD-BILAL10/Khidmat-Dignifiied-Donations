import 'package:flutter/foundation.dart';
import '../../domain/entities/zakat_calculation_entity.dart';

enum ZakatStep { assets, liabilities, result }

class ZakatProvider extends ChangeNotifier {
  ZakatInputEntity _input = const ZakatInputEntity();
  ZakatResultEntity? _result;
  ZakatStep _currentStep = ZakatStep.assets;

  ZakatInputEntity get input => _input;
  ZakatResultEntity? get result => _result;
  ZakatStep get currentStep => _currentStep;

  void updateCashAndBank(double value) {
    _input = _input.copyWith(cashAndBank: value);
    notifyListeners();
  }

  void updateGoldGrams(double value) {
    _input = _input.copyWith(goldGrams: value);
    notifyListeners();
  }

  void updateSilverGrams(double value) {
    _input = _input.copyWith(silverGrams: value);
    notifyListeners();
  }

  void updateBusinessInventory(double value) {
    _input = _input.copyWith(businessInventory: value);
    notifyListeners();
  }

  void updateInvestments(double value) {
    _input = _input.copyWith(investments: value);
    notifyListeners();
  }

  void updateReceivables(double value) {
    _input = _input.copyWith(receivables: value);
    notifyListeners();
  }

  void updateDebts(double value) {
    _input = _input.copyWith(totalDebts: value);
    notifyListeners();
  }

  void goToStep(ZakatStep step) {
    _currentStep = step;
    notifyListeners();
  }

  void calculate() {
    _result = ZakatResultEntity.calculate(_input);
    _currentStep = ZakatStep.result;
    notifyListeners();
  }

  void reset() {
    _input = const ZakatInputEntity();
    _result = null;
    _currentStep = ZakatStep.assets;
    notifyListeners();
  }
}
