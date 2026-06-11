import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collection/collection.dart';

import '../core/app_core.dart';

class PendingRegistration {
  const PendingRegistration({required this.user, required this.code});

  final MarketUser user;
  final String code;
}

class PasswordResetFlow {
  const PasswordResetFlow({required this.username, required this.code});

  final String username;
  final String code;
}

class MarketUser {
  const MarketUser({
    required this.id,
    required this.fullName,
    required this.username,
    required this.email,
    required this.password,
    required this.role,
    required this.emailVerified,
    required this.createdAt,
  });

  final String id;
  final String fullName;
  final String username;
  final String email;
  final String password;
  final String role;
  final bool emailVerified;
  final DateTime createdAt;

  MarketUser copyWith({
    String? id,
    String? fullName,
    String? username,
    String? email,
    String? password,
    String? role,
    bool? emailVerified,
    DateTime? createdAt,
  }) {
    return MarketUser(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      username: username ?? this.username,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      emailVerified: emailVerified ?? this.emailVerified,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
    'Id': id,
    'FullName': fullName,
    'Username': username,
    'Email': email,
    'Password': password,
    'Role': role,
    'EmailVerified': emailVerified,
    'CreatedAt': createdAt,
  };

  String toPrefsString() => [
    id,
    fullName,
    username,
    email,
    password,
    role,
    emailVerified.toString(),
    createdAt.toIso8601String(),
  ].join('||');

  factory MarketUser.fromPrefsString(String raw) {
    final parts = raw.split('||');
    return MarketUser(
      id: parts.elementAtOrNull(0) ?? '',
      fullName: parts.elementAtOrNull(1) ?? '',
      username: parts.elementAtOrNull(2) ?? '',
      email: parts.elementAtOrNull(3) ?? '',
      password: parts.elementAtOrNull(4) ?? '',
      role: parts.elementAtOrNull(5) ?? 'Personel',
      emailVerified: (parts.elementAtOrNull(6) ?? 'false') == 'true',
      createdAt:
          DateTime.tryParse(parts.elementAtOrNull(7) ?? '') ?? DateTime.now(),
    );
  }

  factory MarketUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return MarketUser.fromMap(doc.id, doc.data() ?? {});
  }

  factory MarketUser.fromMap(String id, Map<String, dynamic> data) {
    return MarketUser(
      id: readString(data['Id'], fallback: id),
      fullName: readString(data['FullName']),
      username: readString(data['Username']),
      email: readString(data['Email']),
      password: readString(data['Password']),
      role: readString(data['Role'], fallback: 'Personel'),
      emailVerified: data['EmailVerified'] == true,
      createdAt: readDate(data['CreatedAt']),
    );
  }
}

class Product {
  const Product({
    required this.id,
    required this.barcode,
    required this.name,
    required this.category,
    required this.buyPrice,
    required this.sellPrice,
    required this.stock,
    required this.imageUrl,
  });

  final String id;
  final String barcode;
  final String name;
  final String category;
  final double buyPrice;
  final double sellPrice;
  final int stock;
  final String imageUrl;

  Product copyWith({
    String? id,
    String? barcode,
    String? name,
    String? category,
    double? buyPrice,
    double? sellPrice,
    int? stock,
    String? imageUrl,
  }) {
    return Product(
      id: id ?? this.id,
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      category: category ?? this.category,
      buyPrice: buyPrice ?? this.buyPrice,
      sellPrice: sellPrice ?? this.sellPrice,
      stock: stock ?? this.stock,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  Map<String, dynamic> toMap() => {
    'Id': id,
    'Barcode': barcode,
    'Name': name,
    'Category': category,
    'BuyPrice': buyPrice,
    'SellPrice': sellPrice,
    'Stock': stock,
    'ImageUrl': imageUrl,
  };

  factory Product.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return Product.fromMap(doc.id, doc.data() ?? {});
  }

  factory Product.fromMap(String id, Map<String, dynamic> data) {
    return Product(
      id: readString(data['Id'], fallback: id),
      barcode: readString(data['Barcode']),
      name: readString(data['Name']),
      category: readString(data['Category']),
      buyPrice: parseDouble(data['BuyPrice']),
      sellPrice: parseDouble(data['SellPrice']),
      stock: parseInt(data['Stock']),
      imageUrl: readString(data['ImageUrl']),
    );
  }
}

class Customer {
  const Customer({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.address,
    required this.totalDebt,
    required this.createdAt,
  });

  final String id;
  final String fullName;
  final String phone;
  final String address;
  final double totalDebt;
  final DateTime createdAt;

  Customer copyWith({
    String? id,
    String? fullName,
    String? phone,
    String? address,
    double? totalDebt,
    DateTime? createdAt,
  }) {
    return Customer(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      totalDebt: totalDebt ?? this.totalDebt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
    'Id': id,
    'FullName': fullName,
    'Phone': phone,
    'Address': address,
    'TotalDebt': totalDebt,
    'CreatedAt': createdAt,
  };

  factory Customer.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return Customer.fromMap(doc.id, doc.data() ?? {});
  }

  factory Customer.fromMap(String id, Map<String, dynamic> data) {
    return Customer(
      id: readString(data['Id'], fallback: id),
      fullName: readString(data['FullName']),
      phone: readString(data['Phone']),
      address: readString(data['Address']),
      totalDebt: parseDouble(data['TotalDebt']),
      createdAt: readDate(data['CreatedAt']),
    );
  }
}

class CreditMovement {
  const CreditMovement({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.type,
    required this.amount,
    required this.note,
    required this.createdAt,
  });

  final String id;
  final String customerId;
  final String customerName;
  final String type;
  final double amount;
  final String note;
  final DateTime createdAt;

  Map<String, dynamic> toMap() => {
    'Id': id,
    'CustomerId': customerId,
    'CustomerName': customerName,
    'Type': type,
    'Amount': amount,
    'Note': note,
    'CreatedAt': createdAt,
  };

  factory CreditMovement.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return CreditMovement(
      id: readString(data['Id'], fallback: doc.id),
      customerId: readString(data['CustomerId']),
      customerName: readString(data['CustomerName']),
      type: readString(data['Type']),
      amount: parseDouble(data['Amount']),
      note: readString(data['Note']),
      createdAt: readDate(data['CreatedAt']),
    );
  }
}

class CartItem {
  const CartItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
  });

  final String productId;
  final String productName;
  final double price;
  final int quantity;

  double get total => price * quantity;

  CartItem copyWith({
    String? productId,
    String? productName,
    double? price,
    int? quantity,
  }) {
    return CartItem(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
    );
  }

  String toPrefsString() => [
    productId,
    productName,
    price.toString(),
    quantity.toString(),
  ].join('||');

  factory CartItem.fromPrefsString(String raw) {
    final parts = raw.split('||');
    return CartItem(
      productId: parts.elementAtOrNull(0) ?? '',
      productName: parts.elementAtOrNull(1) ?? '',
      price: parseDouble(parts.elementAtOrNull(2)),
      quantity: parseInt(parts.elementAtOrNull(3)),
    );
  }
}

class SaleItem {
  const SaleItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.total,
  });

  final String productId;
  final String productName;
  final double price;
  final int quantity;
  final double total;

  Map<String, dynamic> toMap() => {
    'ProductId': productId,
    'ProductName': productName,
    'Price': price,
    'Quantity': quantity,
    'Total': total,
  };

  factory SaleItem.fromMap(Map<String, dynamic> data) {
    return SaleItem(
      productId: readString(data['ProductId']),
      productName: readString(data['ProductName']),
      price: parseDouble(data['Price']),
      quantity: parseInt(data['Quantity']),
      total: parseDouble(data['Total']),
    );
  }
}

class Sale {
  const Sale({
    required this.id,
    required this.cashierName,
    required this.paymentType,
    required this.subTotal,
    required this.discount,
    required this.grandTotal,
    required this.items,
    required this.createdAt,
  });

  final String id;
  final String cashierName;
  final String paymentType;
  final double subTotal;
  final double discount;
  final double grandTotal;
  final List<SaleItem> items;
  final DateTime createdAt;

  Sale copyWith({
    String? id,
    String? cashierName,
    String? paymentType,
    double? subTotal,
    double? discount,
    double? grandTotal,
    List<SaleItem>? items,
    DateTime? createdAt,
  }) {
    return Sale(
      id: id ?? this.id,
      cashierName: cashierName ?? this.cashierName,
      paymentType: paymentType ?? this.paymentType,
      subTotal: subTotal ?? this.subTotal,
      discount: discount ?? this.discount,
      grandTotal: grandTotal ?? this.grandTotal,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
    'Id': id,
    'CashierName': cashierName,
    'PaymentType': paymentType,
    'SubTotal': subTotal,
    'Discount': discount,
    'GrandTotal': grandTotal,
    'Items': items.map((item) => item.toMap()).toList(),
    'CreatedAt': createdAt,
  };

  factory Sale.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Sale(
      id: readString(data['Id'], fallback: doc.id),
      cashierName: readString(data['CashierName']),
      paymentType: readString(data['PaymentType'], fallback: 'Nakit'),
      subTotal: parseDouble(data['SubTotal']),
      discount: parseDouble(data['Discount']),
      grandTotal: parseDouble(data['GrandTotal']),
      items: ((data['Items'] as List?) ?? const [])
          .map(
            (item) => SaleItem.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
      createdAt: readDate(data['CreatedAt']),
    );
  }
}

class MarketSettings {
  const MarketSettings({
    required this.id,
    required this.marketName,
    required this.address,
    required this.phone,
    required this.receiptFooter,
    required this.theme,
    required this.logoUrl,
    required this.vatRate,
  });

  final String id;
  final String marketName;
  final String address;
  final String phone;
  final String receiptFooter;
  final String theme;
  final String logoUrl;
  final double vatRate;

  MarketSettings copyWith({
    String? id,
    String? marketName,
    String? address,
    String? phone,
    String? receiptFooter,
    String? theme,
    String? logoUrl,
    double? vatRate,
  }) {
    return MarketSettings(
      id: id ?? this.id,
      marketName: marketName ?? this.marketName,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      receiptFooter: receiptFooter ?? this.receiptFooter,
      theme: theme ?? this.theme,
      logoUrl: logoUrl ?? this.logoUrl,
      vatRate: vatRate ?? this.vatRate,
    );
  }

  Map<String, dynamic> toMap() => {
    'Id': id,
    'MarketName': marketName,
    'Address': address,
    'Phone': phone,
    'ReceiptFooter': receiptFooter,
    'Theme': theme,
    'LogoUrl': logoUrl,
    'VatRate': vatRate,
  };

  factory MarketSettings.empty() => const MarketSettings(
    id: 'main',
    marketName: 'MOTUS Market',
    address: '',
    phone: '',
    receiptFooter: 'Bizi tercih ettiginiz icin tesekkur ederiz.',
    theme: 'Dark Neon',
    logoUrl: '',
    vatRate: 20,
  );

  factory MarketSettings.fromMap(String id, Map<String, dynamic> data) {
    return MarketSettings(
      id: readString(data['Id'], fallback: id),
      marketName: readString(data['MarketName'], fallback: 'MOTUS Market'),
      address: readString(data['Address']),
      phone: readString(data['Phone']),
      receiptFooter: readString(
        data['ReceiptFooter'],
        fallback: 'Bizi tercih ettiginiz icin tesekkur ederiz.',
      ),
      theme: readString(data['Theme'], fallback: 'Dark Neon'),
      logoUrl: readString(data['LogoUrl']),
      vatRate: parseDouble(data['VatRate']),
    );
  }
}

class EndOfDayReport {
  const EndOfDayReport({
    required this.id,
    required this.date,
    required this.cashTotal,
    required this.cardTotal,
    required this.creditTotal,
    required this.grandTotal,
    required this.saleCount,
    required this.closedBy,
  });

  final String id;
  final DateTime date;
  final double cashTotal;
  final double cardTotal;
  final double creditTotal;
  final double grandTotal;
  final int saleCount;
  final String closedBy;

  Map<String, dynamic> toMap() => {
    'Id': id,
    'Date': date,
    'CashTotal': cashTotal,
    'CardTotal': cardTotal,
    'CreditTotal': creditTotal,
    'GrandTotal': grandTotal,
    'SaleCount': saleCount,
    'ClosedBy': closedBy,
  };

  factory EndOfDayReport.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return EndOfDayReport(
      id: readString(data['Id'], fallback: doc.id),
      date: readDate(data['Date']),
      cashTotal: parseDouble(data['CashTotal']),
      cardTotal: parseDouble(data['CardTotal']),
      creditTotal: parseDouble(data['CreditTotal']),
      grandTotal: parseDouble(data['GrandTotal']),
      saleCount: parseInt(data['SaleCount']),
      closedBy: readString(data['ClosedBy']),
    );
  }
}

class SuspendedCart {
  const SuspendedCart({
    required this.id,
    required this.customerName,
    required this.items,
    required this.totalAmount,
    required this.createdAt,
  });

  final String id;
  final String customerName;
  final List<CartItem> items;
  final double totalAmount;
  final DateTime createdAt;

  String toPrefsString() => [
    id,
    customerName,
    totalAmount.toString(),
    createdAt.toIso8601String(),
    items.map((item) => item.toPrefsString()).join('@@'),
  ].join('##');

  factory SuspendedCart.fromPrefsString(String raw) {
    final parts = raw.split('##');
    final itemsRaw = parts.elementAtOrNull(4) ?? '';
    return SuspendedCart(
      id: parts.elementAtOrNull(0) ?? '',
      customerName: parts.elementAtOrNull(1) ?? 'Bekleyen Musteri',
      totalAmount: parseDouble(parts.elementAtOrNull(2)),
      createdAt:
          DateTime.tryParse(parts.elementAtOrNull(3) ?? '') ?? DateTime.now(),
      items: itemsRaw.isEmpty
          ? const []
          : itemsRaw.split('@@').map(CartItem.fromPrefsString).toList(),
    );
  }
}

class DashboardData {
  const DashboardData({
    required this.todayTotal,
    required this.totalSales,
    required this.productCount,
    required this.lowStockCount,
    required this.cashTotal,
    required this.cardTotal,
    required this.creditTotal,
    required this.recentSales,
    required this.lowProducts,
    required this.last7Days,
    required this.topProducts,
  });

  final double todayTotal;
  final int totalSales;
  final int productCount;
  final int lowStockCount;
  final double cashTotal;
  final double cardTotal;
  final double creditTotal;
  final List<Sale> recentSales;
  final List<Product> lowProducts;
  final List<DailySales> last7Days;
  final List<TopProduct> topProducts;
}

class DailySales {
  const DailySales({required this.date, required this.total});

  final DateTime date;
  final double total;
}

class TopProduct {
  const TopProduct({
    required this.productName,
    required this.quantity,
    required this.total,
  });

  final String productName;
  final int quantity;
  final double total;
}

class CreditBundle {
  const CreditBundle({required this.customers, required this.credits});

  final List<Customer> customers;
  final List<CreditMovement> credits;

  double get totalDebt => customers.fold<double>(
    0,
    (runningTotal, item) => runningTotal + item.totalDebt,
  );
}

class EndOfDayBundle {
  const EndOfDayBundle({required this.reports, required this.todaySales});

  final List<EndOfDayReport> reports;
  final List<Sale> todaySales;

  double get todayCash => todaySales
      .where((item) => item.paymentType == 'Nakit')
      .fold<double>(0, (runningTotal, item) => runningTotal + item.grandTotal);
  double get todayCard => todaySales
      .where((item) => item.paymentType == 'Kart')
      .fold<double>(0, (runningTotal, item) => runningTotal + item.grandTotal);
  double get todayCredit => todaySales
      .where((item) => item.paymentType == 'Veresiye')
      .fold<double>(0, (runningTotal, item) => runningTotal + item.grandTotal);
  double get todayTotal => todaySales.fold<double>(
    0,
    (runningTotal, item) => runningTotal + item.grandTotal,
  );
}
