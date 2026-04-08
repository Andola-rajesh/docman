import 'package:intl/intl.dart';

final DateFormat _dateFormatter = DateFormat('dd MMM yyyy');

String formatDate(DateTime date) => _dateFormatter.format(date);

