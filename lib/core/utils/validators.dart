class Validators {
  static String? required(String? value, {String fieldName = 'Field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? price(String? value) {
    if (value == null || value.trim().isEmpty) return 'Price is required';
    final num = double.tryParse(value);
    if (num == null) return 'Enter a valid number';
    if (num <= 0) return 'Price must be greater than 0';
    return null;
  }

  static String? stock(String? value) {
    if (value == null || value.trim().isEmpty) return 'Stock is required';
    final num = int.tryParse(value);
    if (num == null) return 'Enter a valid whole number';
    if (num < 0) return 'Stock cannot be negative';
    return null;
  }

  static String? minLength(String? value, int min, {String fieldName = 'Field'}) {
    if (value == null || value.trim().length < min) {
      return '$fieldName must be at least $min characters';
    }
    return null;
  }
}
