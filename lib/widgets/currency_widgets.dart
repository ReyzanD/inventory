import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

class RupiahText extends StatelessWidget {
  final double amount;
  final bool withDecimals;
  final TextStyle? style;
  final TextAlign? textAlign;

  const RupiahText({
    super.key,
    required this.amount,
    this.withDecimals = false,
    this.style,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    String formattedAmount;
    if (withDecimals) {
      final formatter = NumberFormat.currency(
        locale: 'id_ID',
        symbol: 'Rp ',
        decimalDigits: 2,
      );
      formattedAmount = formatter.format(amount);
    } else {
      final formatter = NumberFormat.currency(
        locale: 'id_ID',
        symbol: 'Rp ',
        decimalDigits: 0,
      );
      formattedAmount = formatter.format(amount);
    }

    final baseStyle = style ?? DefaultTextStyle.of(context).style;
    return Text(
      formattedAmount,
      style: baseStyle.copyWith(fontFeatures: _tabularFigures),
      textAlign: textAlign,
    );
  }
}

class NumberText extends StatelessWidget {
  final double number;
  final TextStyle? style;
  final TextAlign? textAlign;

  const NumberText({
    super.key,
    required this.number,
    this.style,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat('#,##0', 'id_ID');
    final formattedNumber = formatter.format(number);

    final baseStyle = style ?? DefaultTextStyle.of(context).style;
    return Text(
      formattedNumber,
      style: baseStyle.copyWith(fontFeatures: _tabularFigures),
      textAlign: textAlign,
    );
  }
}
