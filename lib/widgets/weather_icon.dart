import 'package:flutter/material.dart';

/// WMO weather code -> icon (the text lives in models/weather.dart).
IconData weatherIcon(int code) => switch (code) {
      0 => Icons.wb_sunny,
      1 => Icons.wb_sunny_outlined,
      2 => Icons.wb_cloudy_outlined,
      3 => Icons.cloud,
      45 || 48 => Icons.blur_on,
      >= 51 && <= 67 => Icons.water_drop,
      >= 71 && <= 77 => Icons.ac_unit,
      >= 80 && <= 82 => Icons.grain,
      85 || 86 => Icons.ac_unit,
      >= 95 => Icons.thunderstorm,
      _ => Icons.help_outline,
    };
