import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

enum AuthView { login, register, verifyRegister, forgotPassword }

enum AppSection {
  cashRegister,
  dashboard,
  products,
  stock,
  reports,
  files,
  accounting,
  endOfDay,
  staff,
  settings,
  customers,
  credit,
  sales,
  cashMovement,
}

const usersCollection = 'Users';
const productsCollection = 'Products';
const salesCollection = 'Sales';
const customersCollection = 'Customers';
const creditsCollection = 'Credits';
const settingsCollection = 'Settings';
const endOfDayCollection = 'EndOfDay';
const prefsUserKey = 'motus_current_user';
const prefsHeldCartsKey = 'motus_held_carts';
const prefsLowStockSignatureKey = 'motus_low_stock_signature';

final appUuid = Uuid();

String readString(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  return value.toString();
}

double parseDouble(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString().replaceAll(',', '.')) ?? 0;
}

int parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

DateTime readDate(dynamic value) {
  if (value == null) return DateTime.now();
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return DateTime.tryParse(value.toString()) ?? DateTime.now();
}

bool sameDay(DateTime left, DateTime right) {
  return left.year == right.year &&
      left.month == right.month &&
      left.day == right.day;
}
