import 'dart:math' as math;

enum ArithmeticOperation {
  add('+'),
  subtract('−'),
  multiply('×'),
  divide('÷');

  const ArithmeticOperation(this.symbol);

  final String symbol;
}

enum CalculatorKey {
  zero('0'),
  one('1'),
  two('2'),
  three('3'),
  four('4'),
  five('5'),
  six('6'),
  seven('7'),
  eight('8'),
  nine('9'),
  decimal('.'),
  add('+', ArithmeticOperation.add),
  subtract('−', ArithmeticOperation.subtract),
  multiply('×', ArithmeticOperation.multiply),
  divide('÷', ArithmeticOperation.divide),
  equals('='),
  clear('C'),
  backspace('⌫'),
  changeSign('+/-'),
  cosine('cos'),
  sine('sin'),
  factorial('!');

  const CalculatorKey(this.label, [this.operation]);

  final String label;
  final ArithmeticOperation? operation;
}

class CalculatorState {
  static const _resultDecimalPlaces = 10;
  static const _maxFactorialInput = 170;

  String _displayValue = '0';
  bool _hasError = false;

  String get display => _hasError ? 'Ошибка' : _displayValue;
  String _expression = '';

  String get expression => _expression;

  (double, ArithmeticOperation)? _pending;
  bool _newNumber = false;

  void press(CalculatorKey key) {
    final operation = key.operation;
    if (operation != null) {
      setOperation(operation);
      return;
    }

    switch (key) {
      case CalculatorKey.clear:
        clear();
      case CalculatorKey.backspace:
        backspace();
      case CalculatorKey.changeSign:
        changeSign();
      case CalculatorKey.equals:
        equals();
      case CalculatorKey.cosine:
        calculateTrig('cos', math.cos);
      case CalculatorKey.sine:
        calculateTrig('sin', math.sin);
      case CalculatorKey.factorial:
        factorial();
      default:
        addDigit(key.label);
    }
  }

  void addDigit(String digit) {
    if (_hasError) clear();

    if (_newNumber) {
      _displayValue = '0';
      _newNumber = false;
    }

    if (digit == '.') {
      if (!_displayValue.contains('.')) _displayValue += '.';
      return;
    }

    _displayValue = _displayValue == '0' ? digit : _displayValue + digit;
  }

  void calculateTrig(String name, double Function(double) calculate) {
    if (_hasError) return;

    final degrees = double.parse(_displayValue);
    final radians = degrees * math.pi / 180;
    final result = calculate(radians);

    _expression = '$name($_displayValue°)';
    _displayValue = format(result);
    _newNumber = true;
  }

  void factorial() {
    if (_hasError) return;

    final number = double.parse(_displayValue);

    String? error;
    if (number < 0 || number != number.truncateToDouble()) {
      error = 'Факториал только для целых чисел >= 0';
    } else if (number > _maxFactorialInput) {
      error = 'Факториал поддерживается до $_maxFactorialInput';
    }

    if (error != null) {
      _hasError = true;
      _expression = error;
      _newNumber = true;
      return;
    }

    final limit = number.toInt();
    var result = BigInt.one;
    for (var i = 2; i <= limit; i++) {
      result *= BigInt.from(i);
    }

    _expression = '$_displayValue!';
    _displayValue = result.toString();
    _newNumber = true;
  }

  void setOperation(ArithmeticOperation operation) {
    if (_hasError) return;

    if (!_newNumber) {
      equals();
      if (_hasError) return;
    }

    _pending = (double.parse(_displayValue), operation);
    _expression = '$_displayValue ${operation.symbol}';
    _newNumber = true;
  }

  void equals() {
    if (_hasError) return;

    final pending = _pending;
    if (pending == null) return;
    final (left, operation) = pending;

    final second = double.parse(_displayValue);
    final result = calculate(left, second, operation);
    if (result == null) {
      handleDivisionByZero();
      return;
    }

    _expression = '${format(left)} ${operation.symbol} ${format(second)} =';
    _displayValue = format(result);
    _pending = null;
    _newNumber = true;
  }

  double? calculate(double a, double b, ArithmeticOperation operation) {
    return switch (operation) {
      ArithmeticOperation.add => a + b,
      ArithmeticOperation.subtract => a - b,
      ArithmeticOperation.multiply => a * b,
      ArithmeticOperation.divide => b == 0 ? null : a / b,
    };
  }

  String format(double number) {
    final rounded = double.parse(number.toStringAsFixed(_resultDecimalPlaces));

    if (rounded == rounded.truncateToDouble()) {
      return rounded.toInt().toString();
    }

    return rounded.toString();
  }

  void handleDivisionByZero() {
    _hasError = true;
    _expression = 'Деление на ноль';
    _pending = null;
    _newNumber = true;
  }

  void changeSign() {
    if (_displayValue == '0' || _hasError) return;

    _displayValue = _displayValue.startsWith('-')
        ? _displayValue.substring(1)
        : '-$_displayValue';
  }

  void backspace() {
    if (_newNumber) return;

    if (_displayValue.length <= 1 ||
        (_displayValue.length == 2 && _displayValue.startsWith('-'))) {
      _displayValue = '0';
    } else {
      _displayValue = _displayValue.substring(0, _displayValue.length - 1);
    }
  }

  void clear() {
    _hasError = false;
    _displayValue = '0';
    _expression = '';
    _pending = null;
    _newNumber = false;
  }
}
