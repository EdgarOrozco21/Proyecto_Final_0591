import 'package:intl/intl.dart';

/// Utilidades de formateo para moneda y fechas.
class CurrencyFormatter {
  CurrencyFormatter._();

  /// Formato de moneda: $1,500.00
  static final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'es_MX',
    symbol: '\$',
    decimalDigits: 2,
  );

  /// Formato de fecha: 24/05/2026
  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  /// Formato de fecha corta: 24 May
  static final DateFormat _dateShortFormat = DateFormat('dd MMM', 'es');

  /// Formato de fecha larga: 24 de mayo de 2026
  static final DateFormat _dateLongFormat = DateFormat('dd \'de\' MMMM \'de\' yyyy', 'es');

  /// Formatear un monto como moneda: $1,500.00
  static String formatMonto(double monto) {
    return _currencyFormat.format(monto);
  }

  /// Formatear una fecha: 24/05/2026
  static String formatFecha(DateTime fecha) {
    return _dateFormat.format(fecha);
  }

  /// Formatear fecha corta: 24 May
  static String formatFechaCorta(DateTime fecha) {
    try {
      return _dateShortFormat.format(fecha);
    } catch (_) {
      return '${fecha.day}/${fecha.month}/${fecha.year}';
    }
  }

  /// Formatear fecha larga: 24 de mayo de 2026
  static String formatFechaLarga(DateTime fecha) {
    try {
      return _dateLongFormat.format(fecha);
    } catch (_) {
      return '${fecha.day}/${fecha.month}/${fecha.year}';
    }
  }
}
