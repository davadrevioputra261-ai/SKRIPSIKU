import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

Color statusColor(String s) => switch (s) {
      AppConstants.statusSelesai => Colors.green,
      AppConstants.statusRevisi => Colors.orange,
      AppConstants.statusDraft => Colors.blue,
      _ => Colors.grey,
    };
