import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _format = NumberFormat("#,##0");

  static String rupees(int amount) => "₹${_format.format(amount)}";
}
