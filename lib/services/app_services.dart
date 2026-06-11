import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_core.dart';
import '../models/app_models.dart';
import '../src/email_sender.dart';

class UserService {
  final _db = FirebaseFirestore.instance;

  Future<MarketUser?> login(String username, String password) async {
    final snapshot = await _db
        .collection(usersCollection)
        .where('Username', isEqualTo: username)
        .where('Password', isEqualTo: password)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    return MarketUser.fromDoc(snapshot.docs.first);
  }

  Future<bool> usernameExists(String username) async {
    final snapshot = await _db
        .collection(usersCollection)
        .where('Username', isEqualTo: username)
        .limit(1)
        .get();
    return snapshot.docs.isNotEmpty;
  }

  Future<void> register(MarketUser user) async {
    final id = appUuid.v4();
    await _db
        .collection(usersCollection)
        .doc(id)
        .set(user.copyWith(id: id).toMap());
  }

  Future<MarketUser?> getByUsername(String username) async {
    final snapshot = await _db
        .collection(usersCollection)
        .where('Username', isEqualTo: username)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return MarketUser.fromDoc(snapshot.docs.first);
  }

  Future<void> resetPassword(String username, String newPassword) async {
    final user = await getByUsername(username);
    if (user == null) return;
    await _db.collection(usersCollection).doc(user.id).update({
      'Password': newPassword,
    });
  }

  Future<List<MarketUser>> getUsers() async {
    final snapshot = await _db.collection(usersCollection).get();
    return snapshot.docs
        .map(MarketUser.fromDoc)
        .sortedBy((item) => item.fullName.toLowerCase())
        .toList();
  }

  Future<void> updateUser(MarketUser user) async {
    await _db
        .collection(usersCollection)
        .doc(user.id)
        .set(user.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteUser(String id) async {
    await _db.collection(usersCollection).doc(id).delete();
  }
}

class ProductService {
  final _db = FirebaseFirestore.instance;

  Future<List<Product>> getProducts() async {
    final snapshot = await _db.collection(productsCollection).get();
    final products = snapshot.docs
        .map(Product.fromDoc)
        .sortedBy((item) => item.name.toLowerCase())
        .toList();
    unawaited(LowStockNotificationService.instance.sync(products));
    return products;
  }

  Future<void> addProduct(Product product) async {
    final id = appUuid.v4();
    await _db
        .collection(productsCollection)
        .doc(id)
        .set(product.copyWith(id: id).toMap());
  }

  Future<void> updateProduct(Product product) async {
    await _db
        .collection(productsCollection)
        .doc(product.id)
        .set(product.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteProduct(String id) async {
    await _db.collection(productsCollection).doc(id).delete();
  }

  Future<String> uploadProductImage(XFile file) async {
    final bytes = await file.readAsBytes();
    final mimeType = file.mimeType ?? 'image/jpeg';
    final encoded = base64Encode(bytes);
    return 'data:$mimeType;base64,$encoded';
  }
}

class LowStockNotificationService {
  LowStockNotificationService._();

  static final instance = LowStockNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> ensureInitialized() async {
    if (_initialized || kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.android) {
      _initialized = true;
      return;
    }

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings);

    const channel = AndroidNotificationChannel(
      'low_stock_alerts',
      'Dusuk stok uyarilari',
      description: 'Kritik stok seviyesindeki urun bildirimleri',
      importance: Importance.high,
    );

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.createNotificationChannel(channel);
    await android?.requestNotificationsPermission();
    _initialized = true;
  }

  Future<void> sync(List<Product> products) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    await ensureInitialized();

    final lowStock = products.where((item) => item.stock <= 10).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    final prefs = await SharedPreferences.getInstance();
    if (lowStock.isEmpty) {
      await prefs.remove(prefsLowStockSignatureKey);
      await _plugin.cancel(1001);
      return;
    }

    final signature = lowStock
        .map((item) => '${item.id}:${item.stock}')
        .join('|');
    if (prefs.getString(prefsLowStockSignatureKey) == signature) {
      return;
    }

    final names = lowStock.take(3).map((item) => item.name).join(', ');
    final extra = lowStock.length > 3 ? ' +${lowStock.length - 3} urun' : '';

    await _plugin.show(
      1001,
      'Dusuk stok uyarisi',
      '$names$extra kritik seviyede.',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'low_stock_alerts',
          'Dusuk stok uyarilari',
          channelDescription: 'Kritik stok seviyesindeki urun bildirimleri',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );

    await prefs.setString(prefsLowStockSignatureKey, signature);
  }
}

class CustomerService {
  final _db = FirebaseFirestore.instance;

  Future<List<Customer>> getCustomers() async {
    final snapshot = await _db.collection(customersCollection).get();
    return snapshot.docs
        .map(Customer.fromDoc)
        .sortedBy((item) => item.fullName.toLowerCase())
        .toList();
  }

  Future<void> addCustomer(Customer customer) async {
    final id = appUuid.v4();
    await _db
        .collection(customersCollection)
        .doc(id)
        .set(customer.copyWith(id: id).toMap());
  }

  Future<void> updateCustomer(Customer customer) async {
    await _db
        .collection(customersCollection)
        .doc(customer.id)
        .set(customer.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteCustomer(String id) async {
    await _db.collection(customersCollection).doc(id).delete();
  }

  Future<void> addDebt(String customerId, double amount, String note) async {
    final customer = await _loadCustomer(customerId);
    if (customer == null) return;
    await _db.collection(customersCollection).doc(customerId).update({
      'TotalDebt': customer.totalDebt + amount,
    });
    final movement = CreditMovement(
      id: appUuid.v4(),
      customerId: customer.id,
      customerName: customer.fullName,
      type: 'Borc',
      amount: amount,
      note: note,
      createdAt: DateTime.now(),
    );
    await _db
        .collection(creditsCollection)
        .doc(movement.id)
        .set(movement.toMap());
  }

  Future<void> takePayment(
    String customerId,
    double amount,
    String note,
  ) async {
    final customer = await _loadCustomer(customerId);
    if (customer == null) return;
    final nextDebt = customer.totalDebt - amount;
    await _db.collection(customersCollection).doc(customerId).update({
      'TotalDebt': nextDebt < 0 ? 0 : nextDebt,
    });
    final movement = CreditMovement(
      id: appUuid.v4(),
      customerId: customer.id,
      customerName: customer.fullName,
      type: 'Tahsilat',
      amount: amount,
      note: note,
      createdAt: DateTime.now(),
    );
    await _db
        .collection(creditsCollection)
        .doc(movement.id)
        .set(movement.toMap());
  }

  Future<List<CreditMovement>> getCredits() async {
    final snapshot = await _db
        .collection(creditsCollection)
        .orderBy('CreatedAt', descending: true)
        .get();
    return snapshot.docs.map(CreditMovement.fromDoc).toList();
  }

  Future<CreditBundle> loadCreditBundle() async {
    final customers = await getCustomers();
    final credits = await getCredits();
    return CreditBundle(customers: customers, credits: credits);
  }

  Future<Customer?> _loadCustomer(String customerId) async {
    final snapshot = await _db
        .collection(customersCollection)
        .doc(customerId)
        .get();
    if (!snapshot.exists || snapshot.data() == null) return null;
    return Customer.fromMap(snapshot.id, snapshot.data()!);
  }
}

class SaleService {
  final _db = FirebaseFirestore.instance;

  Future<String> addSale(Sale sale, {String? customerId}) async {
    final id = appUuid.v4();
    final withId = sale.copyWith(id: id, createdAt: DateTime.now());
    await _db.collection(salesCollection).doc(id).set(withId.toMap());

    for (final item in sale.items) {
      final productRef = _db.collection(productsCollection).doc(item.productId);
      await _db.runTransaction((transaction) async {
        final snapshot = await transaction.get(productRef);
        final current = parseInt(snapshot.data()?['Stock']);
        final next = current - item.quantity;
        transaction.update(productRef, {'Stock': next < 0 ? 0 : next});
      });
    }

    if (sale.paymentType == 'Veresiye' && customerId != null) {
      await CustomerService().addDebt(
        customerId,
        sale.grandTotal,
        'Kasadan veresiye satis',
      );
    }

    return id;
  }

  Future<List<Sale>> getSales() async {
    final snapshot = await _db
        .collection(salesCollection)
        .orderBy('CreatedAt', descending: true)
        .get();
    return snapshot.docs.map(Sale.fromDoc).toList();
  }

  Future<DashboardData> loadDashboard() async {
    final sales = await getSales();
    final products = await ProductService().getProducts();
    final todaySales = sales
        .where((item) => sameDay(item.createdAt, DateTime.now()))
        .toList();
    final last7Days = List.generate(7, (index) {
      final day = DateTime.now().subtract(Duration(days: 6 - index));
      final total = sales
          .where((sale) => sameDay(sale.createdAt, day))
          .fold<double>(
            0,
            (runningTotal, sale) => runningTotal + sale.grandTotal,
          );
      return DailySales(date: day, total: total);
    });
    final topProducts = sales
        .expand((sale) => sale.items)
        .groupListsBy((item) => item.productName)
        .entries
        .map(
          (entry) => TopProduct(
            productName: entry.key,
            quantity: entry.value.fold<int>(
              0,
              (runningTotal, item) => runningTotal + item.quantity,
            ),
            total: entry.value.fold<double>(
              0,
              (runningTotal, item) => runningTotal + item.total,
            ),
          ),
        )
        .sorted((a, b) => b.quantity.compareTo(a.quantity))
        .take(5)
        .toList();
    return DashboardData(
      todayTotal: todaySales.fold<double>(
        0,
        (runningTotal, item) => runningTotal + item.grandTotal,
      ),
      totalSales: sales.length,
      productCount: products.length,
      lowStockCount: products.where((item) => item.stock <= 10).length,
      cashTotal: sales
          .where((item) => item.paymentType == 'Nakit')
          .fold<double>(
            0,
            (runningTotal, item) => runningTotal + item.grandTotal,
          ),
      cardTotal: sales
          .where((item) => item.paymentType == 'Kart')
          .fold<double>(
            0,
            (runningTotal, item) => runningTotal + item.grandTotal,
          ),
      creditTotal: sales
          .where((item) => item.paymentType == 'Veresiye')
          .fold<double>(
            0,
            (runningTotal, item) => runningTotal + item.grandTotal,
          ),
      recentSales: sales.take(8).toList(),
      lowProducts: products.where((item) => item.stock <= 10).take(6).toList(),
      last7Days: last7Days,
      topProducts: topProducts,
    );
  }
}

class SettingsService {
  final _db = FirebaseFirestore.instance;

  Future<MarketSettings> getSettings() async {
    final snapshot = await _db.collection(settingsCollection).doc('main').get();
    if (!snapshot.exists || snapshot.data() == null) {
      final initial = MarketSettings.empty();
      await saveSettings(initial);
      return initial;
    }
    return MarketSettings.fromMap(snapshot.id, snapshot.data()!);
  }

  Future<void> saveSettings(MarketSettings settings) async {
    await _db
        .collection(settingsCollection)
        .doc('main')
        .set(settings.copyWith(id: 'main').toMap(), SetOptions(merge: true));
  }
}

class EndOfDayService {
  final _db = FirebaseFirestore.instance;

  Future<List<EndOfDayReport>> getReports() async {
    final snapshot = await _db
        .collection(endOfDayCollection)
        .orderBy('Date', descending: true)
        .get();
    return snapshot.docs.map(EndOfDayReport.fromDoc).toList();
  }

  Future<void> closeDay({
    required String currentUser,
    required List<Sale> todaySales,
  }) async {
    final report = EndOfDayReport(
      id: appUuid.v4(),
      date: DateTime.now(),
      cashTotal: todaySales
          .where((item) => item.paymentType == 'Nakit')
          .fold<double>(
            0,
            (runningTotal, item) => runningTotal + item.grandTotal,
          ),
      cardTotal: todaySales
          .where((item) => item.paymentType == 'Kart')
          .fold<double>(
            0,
            (runningTotal, item) => runningTotal + item.grandTotal,
          ),
      creditTotal: todaySales
          .where((item) => item.paymentType == 'Veresiye')
          .fold<double>(
            0,
            (runningTotal, item) => runningTotal + item.grandTotal,
          ),
      grandTotal: todaySales.fold<double>(
        0,
        (runningTotal, item) => runningTotal + item.grandTotal,
      ),
      saleCount: todaySales.length,
      closedBy: currentUser,
    );
    await _db.collection(endOfDayCollection).doc(report.id).set(report.toMap());
  }

  Future<EndOfDayBundle> loadBundle() async {
    final reports = await getReports();
    final sales = await SaleService().getSales();
    final todaySales = sales
        .where((item) => sameDay(item.createdAt, DateTime.now()))
        .toList();
    return EndOfDayBundle(reports: reports, todaySales: todaySales);
  }
}

class LocalStore {
  Future<void> saveUser(MarketUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefsUserKey, user.toPrefsString());
  }

  Future<MarketUser?> restoreUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(prefsUserKey);
    if (raw == null) return null;
    return MarketUser.fromPrefsString(raw);
  }

  Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(prefsUserKey);
  }

  Future<void> saveHeldCarts(List<SuspendedCart> carts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      prefsHeldCartsKey,
      carts.map((item) => item.toPrefsString()).toList(),
    );
  }

  Future<List<SuspendedCart>> restoreHeldCarts() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(prefsHeldCartsKey) ?? [])
        .map(SuspendedCart.fromPrefsString)
        .toList();
  }
}

class EmailService {
  const EmailService();

  Future<bool> sendCode({
    required String email,
    required String subject,
    required String code,
  }) async {
    const sender = MarketEmailSender();
    return sender.sendCode(toEmail: email, subject: subject, code: code);
  }
}
