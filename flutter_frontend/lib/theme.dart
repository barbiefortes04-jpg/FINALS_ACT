import 'package:flutter/material.dart';

const Color kPrimary = Color(0xFF667EEA);
const Color kPrimaryDark = Color(0xFF5568D3);
const Color kSidebar = Color(0xFF2C3E50);
const Color kSidebarActive = Color(0xFF34495E);
const Color kBackground = Color(0xFFF5F7FA);
const Color kDanger = Color(0xFFE74C3C);
const Color kSuccess = Color(0xFF27AE60);
const Color kWarning = Color(0xFFF39C12);
const Color kInfo = Color(0xFF3498DB);
const Color kTextPrimary = Color(0xFF333333);
const Color kTextSecondary = Color(0xFF666666);
const Color kBorder = Color(0xFFDDDDDD);

final ThemeData appTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: kPrimary,
    primary: kPrimary,
    error: kDanger,
    surface: Colors.white,
  ),
  scaffoldBackgroundColor: kBackground,
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.white,
    foregroundColor: kTextPrimary,
    elevation: 1,
    centerTitle: false,
  ),
  cardTheme: CardThemeData(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    color: Colors.white,
  ),
  inputDecorationTheme: InputDecorationTheme(
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    filled: true,
    fillColor: Colors.white,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: kPrimary,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(foregroundColor: kPrimary),
  ),
  dividerTheme: const DividerThemeData(color: kBorder, thickness: 1),
);

Color statusColor(String status) {
  switch (status) {
    case 'draft':
      return Colors.grey;
    case 'pending_proposal':
      return Colors.orange;
    case 'proposal_approved':
      return kInfo;
    case 'in_progress':
      return kPrimary;
    case 'pending_review':
      return kWarning;
    case 'revision_required':
      return kDanger;
    case 'final_paper_submitted':
      return Colors.teal;
    case 'completed':
      return kSuccess;
    default:
      return Colors.grey;
  }
}

String statusLabel(String status) {
  return status
      .replaceAll('_', ' ')
      .split(' ')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}

Color commentTypeColor(String type) {
  switch (type) {
    case 'feedback':
      return kInfo;
    case 'question':
      return kWarning;
    case 'revision_request':
      return kDanger;
    case 'approval':
      return kSuccess;
    default:
      return Colors.grey;
  }
}
