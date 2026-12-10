import 'package:flutter/material.dart';
import 'package:inzynierka/theme/app_theme.dart';

Color statusColor(String status) {
  switch (status) {
    case 'answered':
    case 'scheduled':
    case 'completed':
    case 'approved':
      return AppColors.green;
    case 'pending':
    case 'new':
      return AppColors.orangeText;
    case 'cancelled':
    case 'rejected':
      return AppColors.error;
    default:
      return AppColors.textSecondary;
  }
}