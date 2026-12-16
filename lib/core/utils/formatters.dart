import 'package:intl/intl.dart';

String fmtDate(DateTime d) => DateFormat('d MMM yyyy', 'id_ID').format(d);
String fmtDateTime(DateTime d) => DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(d);
