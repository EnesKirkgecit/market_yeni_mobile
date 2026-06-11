// ignore_for_file: unnecessary_import, avoid_types_as_parameter_names, use_build_context_synchronously

import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../controllers/app_controller.dart';
import '../core/app_core.dart';
import '../models/app_models.dart';
import '../services/app_services.dart';

final _moneyFormat = NumberFormat.currency(
  locale: 'tr_TR',
  symbol: '₺',
  decimalDigits: 2,
);
final _dateFormat = DateFormat('dd.MM.yyyy HH:mm', 'tr_TR');
final _shortDateFormat = DateFormat('dd.MM', 'tr_TR');

const _bgPrimary = Color(0xFF061012);
const _bgSecondary = Color(0xFF0A171B);
const _panelBase = Color(0xFF0E1B21);
const _mint = Color(0xFF5EF2B5);
const _cyan = Color(0xFF5EDCFF);
const _amber = Color(0xFFFFC561);
const _borderColor = Color(0x1FFFFFFF);

class MotusMarketApp extends StatefulWidget {
  const MotusMarketApp({super.key});

  @override
  State<MotusMarketApp> createState() => _MotusMarketAppState();
}

class _MotusMarketAppState extends State<MotusMarketApp> {
  @override
  void initState() {
    super.initState();
    initializeDateFormatting('tr_TR');
  }

  @override
  Widget build(BuildContext context) {
    final baseTextTheme = GoogleFonts.manropeTextTheme(
      ThemeData.dark(useMaterial3: true).textTheme,
    );
    final textTheme = baseTextTheme.copyWith(
      headlineLarge: GoogleFonts.sora(
        textStyle: baseTextTheme.headlineLarge,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.2,
      ),
      headlineMedium: GoogleFonts.sora(
        textStyle: baseTextTheme.headlineMedium,
        fontWeight: FontWeight.w800,
        letterSpacing: -1,
      ),
      headlineSmall: GoogleFonts.sora(
        textStyle: baseTextTheme.headlineSmall,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
      ),
      titleLarge: GoogleFonts.sora(
        textStyle: baseTextTheme.titleLarge,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: GoogleFonts.sora(
        textStyle: baseTextTheme.titleMedium,
        fontWeight: FontWeight.w700,
      ),
    );
    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _mint,
        brightness: Brightness.dark,
        primary: _mint,
        secondary: _amber,
        tertiary: _cyan,
        surface: _panelBase,
      ),
      scaffoldBackgroundColor: _bgPrimary,
      canvasColor: _bgPrimary,
      textTheme: textTheme,
      dividerColor: Colors.white10,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: _panelBase,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        shadowColor: Colors.black.withValues(alpha: 0.35),
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF102127),
        labelStyle: const TextStyle(color: Colors.white70),
        prefixIconColor: _cyan,
        suffixIconColor: Colors.white70,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: _borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: _mint, width: 1.2),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFF0C171D),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      drawerTheme: const DrawerThemeData(backgroundColor: _bgSecondary),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        iconColor: Colors.white,
        textColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF102129),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        behavior: SnackBarBehavior.floating,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _mint,
          foregroundColor: const Color(0xFF041010),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
          textStyle: GoogleFonts.sora(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: _borderColor),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: _mint,
          textStyle: GoogleFonts.sora(fontWeight: FontWeight.w700),
        ),
      ),
    );

    return Consumer<AppController>(
      builder: (context, controller, _) {
        return MaterialApp(
          title: 'MOTUS Market',
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: controller.ready
              ? controller.currentUser == null
                    ? const AuthScreen()
                    : const ShellScreen()
              : const SplashScreen(),
        );
      },
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _loginUsername = TextEditingController();
  final _loginPassword = TextEditingController();
  final _registerFullName = TextEditingController();
  final _registerUsername = TextEditingController();
  final _registerEmail = TextEditingController();
  final _registerPassword = TextEditingController();
  final _verifyCode = TextEditingController();
  final _forgotUsername = TextEditingController();
  final _forgotCode = TextEditingController();
  final _forgotPassword = TextEditingController();
  String _role = 'Personel';

  @override
  void dispose() {
    _loginUsername.dispose();
    _loginPassword.dispose();
    _registerFullName.dispose();
    _registerUsername.dispose();
    _registerEmail.dispose();
    _registerPassword.dispose();
    _verifyCode.dispose();
    _forgotUsername.dispose();
    _forgotCode.dispose();
    _forgotPassword.dispose();
    super.dispose();
  }

  Future<void> _handle(Future<void> Function() action) async {
    try {
      await action();
      if (mounted) {
        final controller = context.read<AppController>();
        if (controller.currentUser == null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Islem basarili.')));
        }
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_messageFromError(error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final wide = MediaQuery.of(context).size.width >= 1024;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DecoratedBox(
        decoration: const BoxDecoration(color: _bgPrimary),
        child: _AppBackdrop(
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: wide
                      ? Row(
                          children: [
                            Expanded(flex: 6, child: _buildHero()),
                            const SizedBox(width: 24),
                            Expanded(flex: 5, child: _buildCard(controller)),
                          ],
                        )
                      : _buildCard(controller),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHero() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF102129), Color(0xFF0A181E), Color(0xFF13232D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: _borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0xAA000000),
            blurRadius: 38,
            offset: Offset(0, 22),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                colors: [_mint, _cyan],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x5536FFC0),
                  blurRadius: 26,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(
              Icons.storefront_rounded,
              size: 48,
              color: Color(0xFF031010),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'MOTUS MARKET',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          Text(
            'Kasadan stok takibine, veresiye yonetiminden personel kontrolune kadar tum market akislarini premium bir kontrol merkezinde toplar.',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white70,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 28),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: const [
              _HeroPill(icon: Icons.bolt_rounded, label: 'Hizli kasa'),
              _HeroPill(
                icon: Icons.cloud_done_rounded,
                label: 'Firebase senkron',
              ),
              _HeroPill(icon: Icons.shield_rounded, label: 'Rol bazli erisim'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCard(AppController controller) {
    final helperCode = controller.helperCode;
    final resetFlow = controller.passwordResetFlow;

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xCC13232A), Color(0xCC0C171D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: _borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0xAA000000),
            blurRadius: 34,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _authTitle(controller.authView),
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              _authSubtitle(controller.authView),
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: Colors.white70),
            ),
            if (helperCode != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2412),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  'Mail gonderimi basarisiz oldu. Bu cihazda kullanman icin kod: $helperCode',
                ),
              ),
            ],
            const SizedBox(height: 28),
            switch (controller.authView) {
              AuthView.login => _buildLogin(controller),
              AuthView.register => _buildRegister(controller),
              AuthView.verifyRegister => _buildVerify(controller),
              AuthView.forgotPassword => _buildForgot(controller, resetFlow),
            },
          ],
        ),
      ),
    );
  }

  Widget _buildLogin(AppController controller) {
    return Column(
      children: [
        TextField(
          controller: _loginUsername,
          decoration: const InputDecoration(labelText: 'Kullanici adi'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _loginPassword,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Sifre'),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: controller.busy
              ? null
              : () => _handle(
                  () => controller.login(
                    _loginUsername.text.trim(),
                    _loginPassword.text,
                  ),
                ),
          icon: const Icon(Icons.login_rounded),
          label: Text(controller.busy ? 'Bekleniyor...' : 'Giris Yap'),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            TextButton(
              onPressed: controller.busy ? null : controller.showRegister,
              child: const Text('Yeni hesap olustur'),
            ),
            const Spacer(),
            TextButton(
              onPressed: controller.busy ? null : controller.showForgotPassword,
              child: const Text('Sifremi unuttum'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRegister(AppController controller) {
    return Column(
      children: [
        TextField(
          controller: _registerFullName,
          decoration: const InputDecoration(labelText: 'Ad soyad'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _registerUsername,
          decoration: const InputDecoration(labelText: 'Kullanici adi'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _registerEmail,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'E-posta'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _registerPassword,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Sifre'),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _role,
          decoration: const InputDecoration(labelText: 'Rol'),
          items: const [
            DropdownMenuItem(value: 'Personel', child: Text('Personel')),
            DropdownMenuItem(value: 'Admin', child: Text('Admin')),
          ],
          onChanged: (value) => setState(() => _role = value ?? 'Personel'),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: controller.busy
              ? null
              : () => _handle(
                  () => controller.startRegister(
                    fullName: _registerFullName.text.trim(),
                    username: _registerUsername.text.trim(),
                    email: _registerEmail.text.trim(),
                    password: _registerPassword.text,
                    role: _role,
                  ),
                ),
          icon: const Icon(Icons.mark_email_read_rounded),
          label: Text(controller.busy ? 'Bekleniyor...' : 'Kod Gonder'),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: controller.busy ? null : controller.showLogin,
            child: const Text('Giris ekranina don'),
          ),
        ),
      ],
    );
  }

  Widget _buildVerify(AppController controller) {
    return Column(
      children: [
        TextField(
          controller: _verifyCode,
          maxLength: 6,
          decoration: const InputDecoration(labelText: 'Dogrulama kodu'),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: controller.busy
              ? null
              : () => _handle(
                  () => controller.verifyRegistration(_verifyCode.text),
                ),
          icon: const Icon(Icons.verified_rounded),
          label: Text(controller.busy ? 'Bekleniyor...' : 'Hesabi Aktiflestir'),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: controller.busy ? null : controller.showRegister,
            child: const Text('Kayit ekranina don'),
          ),
        ),
      ],
    );
  }

  Widget _buildForgot(AppController controller, PasswordResetFlow? resetFlow) {
    if (resetFlow == null) {
      return Column(
        children: [
          TextField(
            controller: _forgotUsername,
            decoration: const InputDecoration(labelText: 'Kullanici adi'),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: controller.busy
                ? null
                : () => _handle(
                    () => controller.startPasswordReset(
                      _forgotUsername.text.trim(),
                    ),
                  ),
            icon: const Icon(Icons.send_rounded),
            label: Text(controller.busy ? 'Bekleniyor...' : 'Kod Gonder'),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: controller.busy ? null : controller.showLogin,
              child: const Text('Giris ekranina don'),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        TextField(
          controller: _forgotCode,
          maxLength: 6,
          decoration: const InputDecoration(labelText: 'Dogrulama kodu'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _forgotPassword,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Yeni sifre'),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: controller.busy
              ? null
              : () => _handle(
                  () => controller.completePasswordReset(
                    code: _forgotCode.text,
                    newPassword: _forgotPassword.text,
                  ),
                ),
          icon: const Icon(Icons.lock_reset_rounded),
          label: Text(controller.busy ? 'Bekleniyor...' : 'Sifreyi Guncelle'),
        ),
      ],
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  AppSection selected = AppSection.cashRegister;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final items = _navItems
        .where((item) => !item.adminOnly || controller.isAdmin)
        .toList();
    if (!items.any((item) => item.section == selected)) {
      selected = AppSection.cashRegister;
    }

    final currentItem = items.firstWhere((item) => item.section == selected);
    final content = _sectionWidget(selected);
    final isWide = MediaQuery.of(context).size.width >= 1180;

    if (isWide) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: _AppBackdrop(
          child: Row(
            children: [
              _SideNav(
                items: items,
                selected: selected,
                onSelect: (section) => setState(() => selected = section),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(6, 10, 10, 10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Scaffold(
                      backgroundColor: Colors.transparent,
                      body: DecoratedBox(
                        decoration: _surfaceDecoration(),
                        child: content,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      drawer: Drawer(
        child: _DrawerNav(
          items: items,
          selected: selected,
          onSelect: (section) {
            Navigator.of(context).pop();
            setState(() => selected = section);
          },
        ),
      ),
      body: Stack(
        children: [
          _AppBackdrop(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 56, 10, 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: DecoratedBox(
                    decoration: _surfaceDecoration(),
                    child: content,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: Row(
                children: [
                  Builder(
                    builder: (context) => FilledButton.tonalIcon(
                      onPressed: () => Scaffold.of(context).openDrawer(),
                      icon: const Icon(Icons.menu_rounded),
                      label: Text(
                        currentItem.label,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionWidget(AppSection section) {
    return switch (section) {
      AppSection.cashRegister => const CashRegisterScreen(),
      AppSection.dashboard => const DashboardScreen(),
      AppSection.products => const ProductsScreen(),
      AppSection.stock => const StockScreen(),
      AppSection.reports => const ReportsScreen(),
      AppSection.files => const FilesScreen(),
      AppSection.accounting => const AccountingScreen(),
      AppSection.endOfDay => const EndOfDayScreen(),
      AppSection.staff => const StaffScreen(),
      AppSection.settings => const SettingsScreen(),
      AppSection.customers => const CustomersScreen(),
      AppSection.credit => const CreditScreen(),
      AppSection.sales => const SalesScreen(),
      AppSection.cashMovement => const CashMovementScreen(),
    };
  }
}

class CashRegisterScreen extends StatefulWidget {
  const CashRegisterScreen({super.key});

  @override
  State<CashRegisterScreen> createState() => _CashRegisterScreenState();
}

class _CashRegisterScreenState extends State<CashRegisterScreen> {
  List<Product> products = const [];
  List<Customer> customers = const [];
  List<SuspendedCart> heldCarts = const [];
  List<CartItem> cart = [];
  String category = 'Tumu';
  String search = '';
  String paymentType = 'Nakit';
  String? selectedCustomerId;
  String customerLabel = 'Yeni Musteri';
  int mobilePaneIndex = 0;
  double discount = 0;
  bool loading = true;

  AppController get _controller => context.read<AppController>();
  MarketRepository get _repo => _controller.repository;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await Future.wait([
      _repo.productService.getProducts(),
      _repo.customerService.getCustomers(),
      _repo.localStore.restoreHeldCarts(),
    ]);

    if (!mounted) return;
    setState(() {
      products = result[0] as List<Product>;
      customers = result[1] as List<Customer>;
      heldCarts = result[2] as List<SuspendedCart>;
      loading = false;
    });
  }

  void _addProduct(Product product) {
    final index = cart.indexWhere((item) => item.productId == product.id);
    setState(() {
      if (index == -1) {
        cart.add(
          CartItem(
            productId: product.id,
            productName: product.name,
            price: product.sellPrice,
            quantity: 1,
          ),
        );
      } else {
        cart[index] = cart[index].copyWith(quantity: cart[index].quantity + 1);
      }
      mobilePaneIndex = 1;
    });
  }

  void _changeQuantity(CartItem item, int delta) {
    final index = cart.indexWhere((entry) => entry.productId == item.productId);
    if (index == -1) return;
    final nextQty = cart[index].quantity + delta;
    setState(() {
      if (nextQty <= 0) {
        cart.removeAt(index);
      } else {
        cart[index] = cart[index].copyWith(quantity: nextQty);
      }
    });
  }

  Future<void> _applyDiscount() async {
    final controller = TextEditingController(text: discount.toStringAsFixed(2));
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Indirim tutari'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Tutar'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Vazgec'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Uygula'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() {
      discount = double.tryParse(controller.text.replaceAll(',', '.')) ?? 0;
      if (discount < 0) discount = 0;
    });
  }

  Future<void> _holdCart() async {
    if (cart.isEmpty) {
      _toast('Askiya alinacak sepet yok.');
      return;
    }

    final nameController = TextEditingController(text: customerLabel);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sepeti askiya al'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: 'Musteri / not'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Vazgec'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final updated = [
      ...heldCarts,
      SuspendedCart(
        id: appUuid.v4(),
        customerName: nameController.text.trim().isEmpty
            ? 'Bekleyen Musteri'
            : nameController.text.trim(),
        items: cart,
        totalAmount: _grandTotal,
        createdAt: DateTime.now(),
      ),
    ];

    await _repo.localStore.saveHeldCarts(updated);
    setState(() {
      heldCarts = updated;
      cart = [];
      discount = 0;
      paymentType = 'Nakit';
      selectedCustomerId = null;
      customerLabel = 'Yeni Musteri';
    });
  }

  Future<void> _openHeldCarts() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) {
          Future<void> removeCart(String id) async {
            final updated = heldCarts.where((item) => item.id != id).toList();
            await _repo.localStore.saveHeldCarts(updated);
            setState(() => heldCarts = updated);
            setSheetState(() {});
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bekleyen musteriler',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: heldCarts.isEmpty
                      ? const Center(child: Text('Bekleyen sepet yok.'))
                      : ListView.separated(
                          itemCount: heldCarts.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final held = heldCarts[index];
                            return ListTile(
                              title: Text(held.customerName),
                              subtitle: Text(
                                '${held.items.length} urun • ${money(held.totalAmount)}',
                              ),
                              trailing: Wrap(
                                spacing: 8,
                                children: [
                                  TextButton(
                                    onPressed: () async {
                                      final updated = heldCarts
                                          .where((item) => item.id != held.id)
                                          .toList();
                                      await _repo.localStore.saveHeldCarts(
                                        updated,
                                      );
                                      if (!mounted) return;
                                      setState(() {
                                        heldCarts = updated;
                                        cart = held.items;
                                        discount = 0;
                                        customerLabel = held.customerName;
                                      });
                                      if (context.mounted) {
                                        Navigator.of(context).pop();
                                      }
                                    },
                                    child: const Text('Al'),
                                  ),
                                  TextButton(
                                    onPressed: () => removeCart(held.id),
                                    child: const Text('Sil'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _completeSale() async {
    if (cart.isEmpty) {
      _toast('Sepet bos.');
      return;
    }
    if (paymentType == 'Veresiye' && selectedCustomerId == null) {
      _toast('Veresiye icin musteri secmelisin.');
      return;
    }

    try {
      final sale = Sale(
        id: '',
        cashierName:
            _controller.currentUser?.fullName ?? 'Bilinmeyen Kullanici',
        paymentType: paymentType,
        subTotal: _subTotal,
        discount: discount,
        grandTotal: _grandTotal,
        items: cart
            .map(
              (item) => SaleItem(
                productId: item.productId,
                productName: item.productName,
                price: item.price,
                quantity: item.quantity,
                total: item.total,
              ),
            )
            .toList(),
        createdAt: DateTime.now(),
      );

      final saleId = await _repo.saleService.addSale(
        sale,
        customerId: paymentType == 'Veresiye' ? selectedCustomerId : null,
      );

      if (!mounted) return;
      final savedSale = sale.copyWith(id: saleId);
      await showDialog<void>(
        context: context,
        builder: (context) => ReceiptDialog(sale: savedSale),
      );

      setState(() {
        cart = [];
        discount = 0;
        paymentType = 'Nakit';
        selectedCustomerId = null;
        customerLabel = 'Yeni Musteri';
      });
      await _load();
    } catch (error) {
      _toast(_messageFromError(error));
    }
  }

  double get _subTotal => cart.fold(0, (sum, item) => sum + item.total);
  double get _grandTotal => max(0, _subTotal - discount);

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final filteredProducts = products.where((product) {
      final byCategory = category == 'Tumu' || product.category == category;
      final query = search.toLowerCase();
      final bySearch =
          query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.barcode.toLowerCase().contains(query);
      return byCategory && bySearch;
    }).toList();

    final categories = [
      'Tumu',
      ...products
          .map((item) => item.category)
          .where((value) => value.isNotEmpty)
          .toSet(),
    ];
    final isWide = MediaQuery.of(context).size.width >= 1180;
    final isPhone = MediaQuery.of(context).size.width < 760;
    final productGridAspectRatio = isPhone ? 0.72 : 0.95;

    final productsPane = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isPhone)
          _MobileCashHeader(
            heldCount: heldCarts.length,
            onHoldCart: _holdCart,
            onHeldCarts: _openHeldCarts,
            onDiscount: _controller.isAdmin ? _applyDiscount : null,
          )
        else
          _ModuleHeader(
            title: 'Kasa Ekrani',
            subtitle: 'Hizli satis, barkod arama ve askida sepet yonetimi',
            actions: [
              OutlinedButton.icon(
                onPressed: _holdCart,
                icon: const Icon(Icons.pause_circle_outline_rounded),
                label: const Text('Askiya Al'),
              ),
              OutlinedButton.icon(
                onPressed: _openHeldCarts,
                icon: const Icon(Icons.people_alt_outlined),
                label: Text('Bekleyenler (${heldCarts.length})'),
              ),
              if (_controller.isAdmin)
                FilledButton.icon(
                  onPressed: _applyDiscount,
                  icon: const Icon(Icons.percent_rounded),
                  label: const Text('Indirim'),
                ),
            ],
          ),
        const SizedBox(height: 16),
        TextField(
          decoration: const InputDecoration(
            labelText: 'Barkod okut veya urun ara',
            prefixIcon: Icon(Icons.search_rounded),
          ),
          onChanged: (value) => setState(() => search = value),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: categories.map((item) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(item),
                  selected: category == item,
                  onSelected: (_) => setState(() => category = item),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: filteredProducts.isEmpty
              ? const Center(child: Text('Eslesen urun yok.'))
              : GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isWide ? 3 : 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: productGridAspectRatio,
                  ),
                  itemCount: filteredProducts.length,
                  itemBuilder: (context, index) {
                    final product = filteredProducts[index];
                    final outOfStock = product.stock <= 0;
                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: outOfStock ? null : () => _addProduct(product),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF16282A),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: _ProductImageThumb(
                                      imageUrl: product.imageUrl,
                                      placeholderIcon:
                                          Icons.shopping_basket_rounded,
                                      iconSize: 42,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                product.name,
                                maxLines: isPhone ? 3 : 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                product.barcode,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white70),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(money(product.sellPrice)),
                                  ),
                                  Text(
                                    'Stok ${product.stock}',
                                    style: TextStyle(
                                      color: outOfStock
                                          ? Colors.redAccent
                                          : product.stock <= 5
                                          ? Colors.amber
                                          : Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );

    final cartPane = Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Sepet',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => setState(() {
                    cart = [];
                    discount = 0;
                    paymentType = 'Nakit';
                    selectedCustomerId = null;
                  }),
                  child: const Text('Temizle'),
                ),
              ],
            ),
            Text(customerLabel, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 12),
            Expanded(
              child: cart.isEmpty
                  ? const Center(child: Text('Sepet bos.'))
                  : ListView.separated(
                      itemCount: cart.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = cart[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(item.productName),
                          subtitle: Text(money(item.total)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () => _changeQuantity(item, -1),
                                icon: const Icon(
                                  Icons.remove_circle_outline_rounded,
                                ),
                              ),
                              Text('${item.quantity}'),
                              IconButton(
                                onPressed: () => _changeQuantity(item, 1),
                                icon: const Icon(
                                  Icons.add_circle_outline_rounded,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            const Divider(height: 24),
            _SummaryRow(label: 'Ara Toplam', value: money(_subTotal)),
            _SummaryRow(label: 'Indirim', value: money(discount)),
            _SummaryRow(
              label: 'Genel Toplam',
              value: money(_grandTotal),
              strong: true,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: ['Nakit', 'Kart', 'Veresiye'].map((type) {
                return ChoiceChip(
                  label: Text(type),
                  selected: paymentType == type,
                  onSelected: (_) => setState(() => paymentType = type),
                );
              }).toList(),
            ),
            if (paymentType == 'Veresiye') ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedCustomerId,
                decoration: const InputDecoration(
                  labelText: 'Veresiye musterisi',
                ),
                items: customers
                    .map(
                      (customer) => DropdownMenuItem(
                        value: customer.id,
                        child: Text(
                          '${customer.fullName} • ${money(customer.totalDebt)}',
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => selectedCustomerId = value),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _completeSale,
              icon: const Icon(Icons.payments_rounded),
              label: const Text('Odeme Al'),
            ),
          ],
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.all(16),
      child: isWide
          ? Row(
              children: [
                Expanded(flex: 7, child: productsPane),
                const SizedBox(width: 16),
                Expanded(flex: 4, child: cartPane),
              ],
            )
          : isPhone
          ? Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _borderColor),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonal(
                          onPressed: () => setState(() => mobilePaneIndex = 0),
                          style: FilledButton.styleFrom(
                            backgroundColor: mobilePaneIndex == 0
                                ? _mint.withValues(alpha: 0.22)
                                : Colors.transparent,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Urunler'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton.tonal(
                          onPressed: () => setState(() => mobilePaneIndex = 1),
                          style: FilledButton.styleFrom(
                            backgroundColor: mobilePaneIndex == 1
                                ? _cyan.withValues(alpha: 0.22)
                                : Colors.transparent,
                            foregroundColor: Colors.white,
                          ),
                          child: Text('Sepet (${cart.length})'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: mobilePaneIndex == 0
                        ? KeyedSubtree(
                            key: const ValueKey('products-pane'),
                            child: productsPane,
                          )
                        : KeyedSubtree(
                            key: const ValueKey('cart-pane'),
                            child: cartPane,
                          ),
                  ),
                ),
              ],
            )
          : Column(
              children: [
                Expanded(child: productsPane),
                const SizedBox(height: 16),
                SizedBox(height: 420, child: cartPane),
              ],
            ),
    );
  }

  void _toast(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<AppController>().repository;
    return FutureBuilder<DashboardData>(
      future: repo.saleService.loadDashboard(),
      builder: (context, snapshot) {
        return AsyncModule(
          title: 'Dashboard',
          subtitle: 'Canli Firebase verileriyle market merkezi',
          snapshot: snapshot,
          builder: (data) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _DashboardShowcase(data: data),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _InfoBanner(
                    icon: Icons.warning_amber_rounded,
                    title: 'Kritik Stok',
                    text: '${data.lowStockCount} urun kritik stok seviyesinde.',
                    color: const Color(0xFF5B4510),
                  ),
                  _InfoBanner(
                    icon: Icons.trending_up_rounded,
                    title: 'Bugunku Ciro',
                    text: '${money(data.todayTotal)} satis yapildi.',
                    color: const Color(0xFF0B4C33),
                  ),
                  const _InfoBanner(
                    icon: Icons.wallet_rounded,
                    title: 'Veresiye Takibi',
                    text:
                        'Veresiye islemleri musteri hesabina otomatik islenir.',
                    color: Color(0xFF123848),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  StatCard(
                    title: 'Bugunku Ciro',
                    value: money(data.todayTotal),
                  ),
                  StatCard(title: 'Toplam Satis', value: '${data.totalSales}'),
                  StatCard(title: 'Toplam Urun', value: '${data.productCount}'),
                  StatCard(
                    title: 'Kritik Stok',
                    value: '${data.lowStockCount}',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _Panel(
                title: 'Son Satislar',
                child: Column(
                  children: data.recentSales
                      .map(
                        (sale) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(_dateFormat.format(sale.createdAt)),
                          subtitle: Text(sale.paymentType),
                          trailing: Text(money(sale.grandTotal)),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 16),
              _Panel(
                title: 'Odeme Dagilimi',
                child: Column(
                  children: [
                    _SummaryRow(label: 'Nakit', value: money(data.cashTotal)),
                    _SummaryRow(label: 'Kart', value: money(data.cardTotal)),
                    _SummaryRow(
                      label: 'Veresiye',
                      value: money(data.creditTotal),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _Panel(
                title: 'Son 7 Gun',
                child: Column(
                  children: data.last7Days
                      .map(
                        (item) => _SummaryRow(
                          label: _shortDateFormat.format(item.date),
                          value: money(item.total),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 16),
              _Panel(
                title: 'En Cok Satan Urunler',
                child: Column(
                  children: data.topProducts
                      .map(
                        (item) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(item.productName),
                          subtitle: Text('${item.quantity} adet'),
                          trailing: Text(money(item.total)),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 16),
              _Panel(
                title: 'Kritik Stok',
                child: Column(
                  children: data.lowProducts
                      .map(
                        (item) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(item.name),
                          subtitle: Text(item.category),
                          trailing: Text('Stok ${item.stock}'),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late Future<List<Product>> future;
  String search = '';

  ProductService get _service =>
      context.read<AppController>().repository.productService;

  @override
  void initState() {
    super.initState();
    future = _service.getProducts();
  }

  void _reload() {
    setState(() => future = _service.getProducts());
  }

  Future<void> _openEditor([Product? product]) async {
    final barcode = TextEditingController(text: product?.barcode ?? '');
    final name = TextEditingController(text: product?.name ?? '');
    final category = TextEditingController(text: product?.category ?? '');
    final buyPrice = TextEditingController(
      text: (product?.buyPrice ?? 0).toString(),
    );
    final sellPrice = TextEditingController(
      text: (product?.sellPrice ?? 0).toString(),
    );
    final stock = TextEditingController(text: (product?.stock ?? 0).toString());
    XFile? image;
    Uint8List? previewBytes;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(product == null ? 'Yeni Urun' : 'Urunu Duzenle'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: barcode,
                    decoration: const InputDecoration(labelText: 'Barkod'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: name,
                    decoration: const InputDecoration(labelText: 'Urun adi'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: category,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: buyPrice,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Alis fiyati'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: sellPrice,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Satis fiyati',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: stock,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Stok'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await _pickProductImage(context);
                      if (picked == null) return;
                      final bytes = await picked.readAsBytes();
                      setDialogState(() {
                        image = picked;
                        previewBytes = bytes;
                      });
                    },
                    icon: const Icon(Icons.add_a_photo_outlined),
                    label: Text(
                      image == null
                          ? 'Kamera veya galeriden sec'
                          : 'Gorsel hazir',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 140,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF122229),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: _borderColor),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: previewBytes != null
                        ? Image.memory(previewBytes!, fit: BoxFit.cover)
                        : product?.imageUrl.isNotEmpty == true
                        ? _ProductImageThumb(
                            imageUrl: product!.imageUrl,
                            placeholderIcon: Icons.inventory_2_rounded,
                            iconSize: 34,
                          )
                        : const Center(
                            child: Text(
                              'Secilen gorsel burada gorunecek',
                              style: TextStyle(color: Colors.white60),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Vazgec'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true) return;

    try {
      var imageUrl = product?.imageUrl ?? '';
      if (image != null) {
        imageUrl = await _service.uploadProductImage(image!);
      }

      final model = Product(
        id: product?.id ?? '',
        barcode: barcode.text.trim(),
        name: name.text.trim(),
        category: category.text.trim(),
        buyPrice: parseDouble(buyPrice.text),
        sellPrice: parseDouble(sellPrice.text),
        stock: parseInt(stock.text),
        imageUrl: imageUrl,
      );

      if (product == null) {
        await _service.addProduct(model);
      } else {
        await _service.updateProduct(model);
      }
      _reload();
    } catch (error) {
      _toast(_messageFromError(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Product>>(
      future: future,
      builder: (context, snapshot) {
        return AsyncModule(
          title: 'Urunler',
          subtitle: 'Urun kartlari, gorsel yukleme ve stok kontrolu',
          snapshot: snapshot,
          actions: [
            FilledButton.icon(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Yeni Urun'),
            ),
          ],
          builder: (items) {
            final filtered = items.where((item) {
              final query = search.toLowerCase();
              return query.isEmpty ||
                  item.name.toLowerCase().contains(query) ||
                  item.barcode.toLowerCase().contains(query);
            }).toList();

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Urun ara',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                  onChanged: (value) => setState(() => search = value),
                ),
                const SizedBox(height: 16),
                ...filtered.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ProductManagementCard(
                      product: item,
                      compact: MediaQuery.of(context).size.width < 760,
                      onEdit: () => _openEditor(item),
                      onDelete: () async {
                        await _service.deleteProduct(item.id);
                        _reload();
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _toast(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class StockScreen extends StatelessWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.read<AppController>().repository.productService;
    return FutureBuilder<List<Product>>(
      future: service.getProducts(),
      builder: (context, snapshot) {
        return AsyncModule(
          title: 'Stok Takibi',
          subtitle: 'Dusuk stok, stokta olmayan urunler ve toplam adet',
          snapshot: snapshot,
          builder: (products) {
            final lowStock = products
                .where((item) => item.stock <= 10)
                .toList();
            final outOfStock = products
                .where((item) => item.stock <= 0)
                .toList();
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    StatCard(title: 'Toplam Urun', value: '${products.length}'),
                    StatCard(
                      title: 'Toplam Stok',
                      value:
                          '${products.fold<int>(0, (sum, item) => sum + item.stock)}',
                    ),
                    StatCard(title: 'Dusuk Stok', value: '${lowStock.length}'),
                    StatCard(title: 'Stok Yok', value: '${outOfStock.length}'),
                  ],
                ),
                const SizedBox(height: 16),
                _Panel(
                  title: 'Kritik Urunler',
                  child: Column(
                    children: lowStock
                        .map(
                          (item) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(item.name),
                            subtitle: Text(item.category),
                            trailing: Text('Stok ${item.stock}'),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTime? startDate;
  DateTime? endDate;
  String search = '';

  @override
  Widget build(BuildContext context) {
    final service = context.read<AppController>().repository.saleService;
    return FutureBuilder<List<Sale>>(
      future: service.getSales(),
      builder: (context, snapshot) {
        return AsyncModule(
          title: 'Raporlar',
          subtitle: 'Tarih filtreleme, odeme ozeti ve satis listesi',
          snapshot: snapshot,
          actions: [
            OutlinedButton(
              onPressed: () async {
                final picked = await _pickDate(context, startDate);
                if (picked != null) {
                  setState(() => startDate = picked);
                }
              },
              child: Text(
                startDate == null
                    ? 'Baslangic'
                    : _shortDateFormat.format(startDate!),
              ),
            ),
            OutlinedButton(
              onPressed: () async {
                final picked = await _pickDate(context, endDate);
                if (picked != null) {
                  setState(() => endDate = picked);
                }
              },
              child: Text(
                endDate == null ? 'Bitis' : _shortDateFormat.format(endDate!),
              ),
            ),
            TextButton(
              onPressed: () => setState(() {
                startDate = null;
                endDate = null;
                search = '';
              }),
              child: const Text('Temizle'),
            ),
            FilledButton.icon(
              onPressed: snapshot.hasData
                  ? () => _exportFilteredSales(context, snapshot.data!)
                  : null,
              icon: const Icon(Icons.download_rounded),
              label: const Text('Excel Indir'),
            ),
          ],
          builder: (sales) {
            final filtered = sales.where((sale) {
              final matchesStart =
                  startDate == null ||
                  !sale.createdAt.isBefore(
                    startDate!.copyWith(hour: 0, minute: 0),
                  );
              final matchesEnd =
                  endDate == null ||
                  !sale.createdAt.isAfter(
                    endDate!.copyWith(hour: 23, minute: 59),
                  );
              return matchesStart && matchesEnd;
            }).toList();

            final cashTotal = filtered
                .where((item) => item.paymentType == 'Nakit')
                .fold<double>(0, (sum, item) => sum + item.grandTotal);
            final cardTotal = filtered
                .where((item) => item.paymentType == 'Kart')
                .fold<double>(0, (sum, item) => sum + item.grandTotal);
            final creditTotal = filtered
                .where((item) => item.paymentType == 'Veresiye')
                .fold<double>(0, (sum, item) => sum + item.grandTotal);
            final total = filtered.fold<double>(
              0,
              (sum, item) => sum + item.grandTotal,
            );
            final searched = filtered.where((sale) {
              final query = search.toLowerCase();
              if (query.isEmpty) return true;
              return sale.cashierName.toLowerCase().contains(query) ||
                  sale.paymentType.toLowerCase().contains(query) ||
                  sale.items.any(
                    (item) => item.productName.toLowerCase().contains(query),
                  ) ||
                  _dateFormat
                      .format(sale.createdAt)
                      .toLowerCase()
                      .contains(query);
            }).toList();

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    StatCard(title: 'Toplam Tutar', value: money(total)),
                    StatCard(
                      title: 'Satis Sayisi',
                      value: '${filtered.length}',
                    ),
                    StatCard(title: 'Nakit', value: money(cashTotal)),
                    StatCard(title: 'Kart', value: money(cardTotal)),
                    StatCard(title: 'Veresiye', value: money(creditTotal)),
                    StatCard(
                      title: 'Ortalama Sepet',
                      value: money(
                        searched.isEmpty
                            ? 0
                            : searched.fold<double>(
                                    0,
                                    (totalAmount, sale) =>
                                        totalAmount + sale.grandTotal,
                                  ) /
                                  searched.length,
                      ),
                    ),
                    const StatCard(title: 'Rapor Durumu', value: 'Hazir'),
                    const StatCard(title: 'Veri Kaynagi', value: 'Firebase'),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Raporda ara',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                  onChanged: (value) => setState(() => search = value),
                ),
                const SizedBox(height: 16),
                ...searched.map(
                  (sale) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text(_dateFormat.format(sale.createdAt)),
                      subtitle: Text(
                        '${sale.cashierName} • ${sale.paymentType} • ${sale.items.length} urun',
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(money(sale.grandTotal)),
                          Text(
                            'Indirim ${money(sale.discount)}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _exportFilteredSales(
    BuildContext context,
    List<Sale> sales,
  ) async {
    final filtered = sales.where((sale) {
      final matchesStart =
          startDate == null ||
          !sale.createdAt.isBefore(startDate!.copyWith(hour: 0, minute: 0));
      final matchesEnd =
          endDate == null ||
          !sale.createdAt.isAfter(endDate!.copyWith(hour: 23, minute: 59));
      return matchesStart && matchesEnd;
    }).toList();

    final excel = Excel.createExcel();
    final sheet = excel['Satis Raporu'];
    const headers = ['Tarih', 'Kasiyer', 'Odeme', 'Urun', 'Indirim', 'Tutar'];
    for (var i = 0; i < headers.length; i++) {
      _writeCell(sheet, i, 0, headers[i]);
    }
    for (var row = 0; row < filtered.length; row++) {
      final sale = filtered[row];
      _writeCell(sheet, 0, row + 1, _dateFormat.format(sale.createdAt));
      _writeCell(sheet, 1, row + 1, sale.cashierName);
      _writeCell(sheet, 2, row + 1, sale.paymentType);
      _writeCell(sheet, 3, row + 1, '${sale.items.length} urun');
      _writeCell(sheet, 4, row + 1, sale.discount.toStringAsFixed(2));
      _writeCell(sheet, 5, row + 1, sale.grandTotal.toStringAsFixed(2));
    }
    await _shareExcelFile(excel, 'satis-raporu.xlsx');
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Rapor paylasima hazirlandi.')),
      );
    }
  }
}

class FilesScreen extends StatelessWidget {
  const FilesScreen({super.key});

  Future<void> _downloadTemplate(BuildContext context) async {
    final excel = Excel.createExcel();
    final sheet = excel['Urun Stok Sablonu'];
    _writeCell(sheet, 0, 0, 'Barkod');
    _writeCell(sheet, 1, 0, 'Urun Adi');
    _writeCell(sheet, 2, 0, 'Kategori');
    _writeCell(sheet, 3, 0, 'Alis Fiyati');
    _writeCell(sheet, 4, 0, 'Satis Fiyati');
    _writeCell(sheet, 5, 0, 'Stok');
    _writeCell(sheet, 0, 1, '869000000001');
    _writeCell(sheet, 1, 1, 'Red Bull 250 ml');
    _writeCell(sheet, 2, 1, 'Icecek');
    _writeCell(sheet, 3, 1, '35');
    _writeCell(sheet, 4, 1, '45');
    _writeCell(sheet, 5, 1, '10');
    await _shareExcelFile(excel, 'urun-stok-sablonu.xlsx');
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sablon paylasima hazirlandi.')),
      );
    }
  }

  Future<void> _importProducts(BuildContext context) async {
    try {
      final picker = await FilePicker.pickFiles(
        withData: true,
        type: FileType.custom,
        allowedExtensions: const ['xlsx', 'xls'],
      );

      final bytes = picker?.files.single.bytes;
      if (bytes == null) return;

      final repo = context.read<AppController>().repository;
      final products = await repo.productService.getProducts();
      final excel = Excel.decodeBytes(bytes);
      final table = excel.tables[excel.tables.keys.first];
      if (table == null) return;

      var added = 0;
      var updated = 0;

      for (var rowIndex = 1; rowIndex < table.maxRows; rowIndex++) {
        final barcode = _readCell(table, 0, rowIndex);
        final name = _readCell(table, 1, rowIndex);
        if (barcode.isEmpty || name.isEmpty) continue;

        final existing = products.firstWhereOrNull(
          (item) => item.barcode == barcode,
        );
        if (existing == null) {
          await repo.productService.addProduct(
            Product(
              id: '',
              barcode: barcode,
              name: name,
              category: _readCell(table, 2, rowIndex),
              buyPrice: parseDouble(_readCell(table, 3, rowIndex)),
              sellPrice: parseDouble(_readCell(table, 4, rowIndex)),
              stock: parseInt(_readCell(table, 5, rowIndex)),
              imageUrl: '',
            ),
          );
          added++;
        } else {
          await repo.productService.updateProduct(
            existing.copyWith(
              name: name,
              category: _readCell(table, 2, rowIndex),
              buyPrice: parseDouble(_readCell(table, 3, rowIndex)),
              sellPrice: parseDouble(_readCell(table, 4, rowIndex)),
              stock: existing.stock + parseInt(_readCell(table, 5, rowIndex)),
            ),
          );
          updated++;
        }
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Excel aktarıldı. Yeni: $added, guncellenen: $updated',
            ),
          ),
        );
      }
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_messageFromError(error))));
    }
  }

  Future<void> _exportSales(BuildContext context) async {
    try {
      final sales = await context
          .read<AppController>()
          .repository
          .saleService
          .getSales();
      final excel = Excel.createExcel();
      final sheet = excel['Satis Raporu'];
      const headers = [
        'Tarih',
        'Kasiyer',
        'Odeme',
        'Ara Toplam',
        'Indirim',
        'Genel Toplam',
      ];
      for (var i = 0; i < headers.length; i++) {
        _writeCell(sheet, i, 0, headers[i]);
      }
      for (var row = 0; row < sales.length; row++) {
        final sale = sales[row];
        _writeCell(sheet, 0, row + 1, _dateFormat.format(sale.createdAt));
        _writeCell(sheet, 1, row + 1, sale.cashierName);
        _writeCell(sheet, 2, row + 1, sale.paymentType);
        _writeCell(sheet, 3, row + 1, sale.subTotal.toStringAsFixed(2));
        _writeCell(sheet, 4, row + 1, sale.discount.toStringAsFixed(2));
        _writeCell(sheet, 5, row + 1, sale.grandTotal.toStringAsFixed(2));
      }
      await _shareExcelFile(excel, 'satis-raporu.xlsx');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Satis raporu paylasima hazirlandi.')),
        );
      }
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_messageFromError(error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _ModuleHeader(
          title: 'Dosya Yonetimi',
          subtitle: 'Excel urun aktarma ve satis raporu disa aktarma',
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _ActionPanel(
              title: 'Urun / Stok Excel Aktar',
              description:
                  'Pazarlamacidan gelen dosyayi sec. Barkod varsa stok eklenir, yoksa yeni urun olusur.',
              buttonLabel: 'Excel Sec',
              onPressed: () => _importProducts(context),
            ),
            _ActionPanel(
              title: 'Ornek Sabloyu Indir',
              description:
                  'Excel formatini paylasim ekranindan alabilir ya da indirebilirsin.',
              buttonLabel: 'Sablon Olustur',
              onPressed: () => _downloadTemplate(context),
            ),
            _ActionPanel(
              title: 'Satis Raporu Indir',
              description: 'Tum satislari xlsx formatinda paylasima hazirlar.',
              buttonLabel: 'Rapor Olustur',
              onPressed: () => _exportSales(context),
            ),
          ],
        ),
      ],
    );
  }
}

class AccountingScreen extends StatelessWidget {
  const AccountingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.read<AppController>().repository.saleService;
    return FutureBuilder<List<Sale>>(
      future: service.getSales(),
      builder: (context, snapshot) {
        return AsyncModule(
          title: 'Muhasebe',
          subtitle: 'Gelir ozetleri ve odeme turu bazli dagilim',
          snapshot: snapshot,
          builder: (sales) {
            final total = sales.fold<double>(
              0,
              (sum, item) => sum + item.grandTotal,
            );
            final cash = sales
                .where((item) => item.paymentType == 'Nakit')
                .fold<double>(0, (sum, item) => sum + item.grandTotal);
            final card = sales
                .where((item) => item.paymentType == 'Kart')
                .fold<double>(0, (sum, item) => sum + item.grandTotal);
            final credit = sales
                .where((item) => item.paymentType == 'Veresiye')
                .fold<double>(0, (sum, item) => sum + item.grandTotal);
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    StatCard(title: 'Toplam Gelir', value: money(total)),
                    StatCard(title: 'Nakit', value: money(cash)),
                    StatCard(title: 'Kart', value: money(card)),
                    StatCard(title: 'Veresiye', value: money(credit)),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class EndOfDayScreen extends StatefulWidget {
  const EndOfDayScreen({super.key});

  @override
  State<EndOfDayScreen> createState() => _EndOfDayScreenState();
}

class _EndOfDayScreenState extends State<EndOfDayScreen> {
  late Future<EndOfDayBundle> future;

  @override
  void initState() {
    super.initState();
    future = context
        .read<AppController>()
        .repository
        .endOfDayService
        .loadBundle();
  }

  void _reload() {
    setState(() {
      future = context
          .read<AppController>()
          .repository
          .endOfDayService
          .loadBundle();
    });
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.read<AppController>().repository;
    return FutureBuilder<EndOfDayBundle>(
      future: future,
      builder: (context, snapshot) {
        return AsyncModule(
          title: 'Gun Sonu',
          subtitle: 'Bugunku ozet, kapanis kaydi ve onceki raporlar',
          snapshot: snapshot,
          actions: [
            FilledButton.icon(
              onPressed: snapshot.hasData
                  ? () async {
                      final data = snapshot.data!;
                      if (data.todaySales.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Bugun satis bulunamadi.'),
                          ),
                        );
                        return;
                      }

                      await repo.endOfDayService.closeDay(
                        currentUser:
                            context
                                .read<AppController>()
                                .currentUser
                                ?.fullName ??
                            'Admin',
                        todaySales: data.todaySales,
                      );
                      _reload();
                    }
                  : null,
              icon: const Icon(Icons.calendar_month_rounded),
              label: const Text('Gun Sonu Al'),
            ),
          ],
          builder: (bundle) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    StatCard(
                      title: 'Bugunku Toplam',
                      value: money(bundle.todayTotal),
                    ),
                    StatCard(title: 'Nakit', value: money(bundle.todayCash)),
                    StatCard(title: 'Kart', value: money(bundle.todayCard)),
                    StatCard(
                      title: 'Veresiye',
                      value: money(bundle.todayCredit),
                    ),
                    StatCard(
                      title: 'Satis Sayisi',
                      value: '${bundle.todaySales.length}',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _Panel(
                  title: 'Gecmis Kapanislar',
                  child: Column(
                    children: bundle.reports
                        .map(
                          (report) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(_dateFormat.format(report.date)),
                            subtitle: Text(
                              '${report.closedBy} • ${report.saleCount} satis',
                            ),
                            trailing: Text(money(report.grandTotal)),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  late Future<List<MarketUser>> future;

  UserService get _service =>
      context.read<AppController>().repository.userService;

  @override
  void initState() {
    super.initState();
    future = _service.getUsers();
  }

  void _reload() {
    setState(() => future = _service.getUsers());
  }

  Future<void> _openEditor([MarketUser? user]) async {
    final fullName = TextEditingController(text: user?.fullName ?? '');
    final username = TextEditingController(text: user?.username ?? '');
    final email = TextEditingController(text: user?.email ?? '');
    final password = TextEditingController(text: user?.password ?? '');
    var role = user?.role ?? 'Personel';
    var verified = user?.emailVerified ?? true;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(user == null ? 'Yeni Personel' : 'Personeli Duzenle'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: fullName,
                    decoration: const InputDecoration(labelText: 'Ad soyad'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: username,
                    decoration: const InputDecoration(
                      labelText: 'Kullanici adi',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: email,
                    decoration: const InputDecoration(labelText: 'E-posta'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: password,
                    decoration: const InputDecoration(labelText: 'Sifre'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: role,
                    decoration: const InputDecoration(labelText: 'Rol'),
                    items: const [
                      DropdownMenuItem(
                        value: 'Personel',
                        child: Text('Personel'),
                      ),
                      DropdownMenuItem(value: 'Admin', child: Text('Admin')),
                    ],
                    onChanged: (value) =>
                        setDialogState(() => role = value ?? 'Personel'),
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile(
                    value: verified,
                    onChanged: (value) =>
                        setDialogState(() => verified = value),
                    title: const Text('Mail dogrulandi'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Vazgec'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true) return;

    final model = MarketUser(
      id: user?.id ?? '',
      fullName: fullName.text.trim(),
      username: username.text.trim(),
      email: email.text.trim(),
      password: password.text,
      role: role,
      emailVerified: verified,
      createdAt: user?.createdAt ?? DateTime.now(),
    );

    if (user == null) {
      await _service.register(model);
    } else {
      await _service.updateUser(model);
    }
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<MarketUser>>(
      future: future,
      builder: (context, snapshot) {
        return AsyncModule(
          title: 'Personeller',
          subtitle: 'Kullanici, rol ve dogrulama yonetimi',
          snapshot: snapshot,
          actions: [
            FilledButton.icon(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text('Yeni Personel'),
            ),
          ],
          builder: (users) => ListView(
            padding: const EdgeInsets.all(16),
            children: users
                .map(
                  (user) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: _StaffManagementCard(
                      user: user,
                      compact: MediaQuery.of(context).size.width < 760,
                      onEdit: () => _openEditor(user),
                      onDelete: () async {
                        await _service.deleteUser(user.id);
                        _reload();
                      },
                    ),
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Future<MarketSettings> future;

  @override
  void initState() {
    super.initState();
    future = context
        .read<AppController>()
        .repository
        .settingsService
        .getSettings();
  }

  @override
  Widget build(BuildContext context) {
    final service = context.read<AppController>().repository.settingsService;
    return FutureBuilder<MarketSettings>(
      future: future,
      builder: (context, snapshot) {
        return AsyncModule(
          title: 'Ayarlar',
          subtitle: 'Market bilgileri, logo ve fis altyapisi',
          snapshot: snapshot,
          builder: (settings) {
            final marketName = TextEditingController(text: settings.marketName);
            final address = TextEditingController(text: settings.address);
            final phone = TextEditingController(text: settings.phone);
            final footer = TextEditingController(text: settings.receiptFooter);
            final logoUrl = TextEditingController(text: settings.logoUrl);
            final vatRate = TextEditingController(
              text: settings.vatRate.toStringAsFixed(2),
            );

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        TextField(
                          controller: marketName,
                          decoration: const InputDecoration(
                            labelText: 'Market adi',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: phone,
                          decoration: const InputDecoration(
                            labelText: 'Telefon',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: address,
                          decoration: const InputDecoration(labelText: 'Adres'),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: logoUrl,
                          decoration: const InputDecoration(
                            labelText: 'Logo URL',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: footer,
                          decoration: const InputDecoration(
                            labelText: 'Fis alt yazisi',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: vatRate,
                          decoration: const InputDecoration(
                            labelText: 'KDV orani',
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () async {
                            await service.saveSettings(
                              settings.copyWith(
                                marketName: marketName.text.trim(),
                                address: address.text.trim(),
                                phone: phone.text.trim(),
                                receiptFooter: footer.text.trim(),
                                logoUrl: logoUrl.text.trim(),
                                vatRate: parseDouble(vatRate.text),
                              ),
                            );
                            if (!mounted) return;
                            setState(() => future = service.getSettings());
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Ayarlar kaydedildi.'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.save_outlined),
                          label: const Text('Ayarlari Kaydet'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ReceiptPreview(settings: settings),
              ],
            );
          },
        );
      },
    );
  }
}

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  late Future<List<Customer>> future;
  String search = '';

  CustomerService get _service =>
      context.read<AppController>().repository.customerService;

  @override
  void initState() {
    super.initState();
    future = _service.getCustomers();
  }

  void _reload() {
    setState(() => future = _service.getCustomers());
  }

  Future<void> _openEditor([Customer? customer]) async {
    final fullName = TextEditingController(text: customer?.fullName ?? '');
    final phone = TextEditingController(text: customer?.phone ?? '');
    final address = TextEditingController(text: customer?.address ?? '');
    final debt = TextEditingController(
      text: (customer?.totalDebt ?? 0).toString(),
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(customer == null ? 'Yeni Musteri' : 'Musteriyi Duzenle'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: fullName,
                decoration: const InputDecoration(labelText: 'Ad soyad'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phone,
                decoration: const InputDecoration(labelText: 'Telefon'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: address,
                decoration: const InputDecoration(labelText: 'Adres'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: debt,
                decoration: const InputDecoration(labelText: 'Toplam borc'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Vazgec'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final model = Customer(
      id: customer?.id ?? '',
      fullName: fullName.text.trim(),
      phone: phone.text.trim(),
      address: address.text.trim(),
      totalDebt: parseDouble(debt.text),
      createdAt: customer?.createdAt ?? DateTime.now(),
    );

    if (customer == null) {
      await _service.addCustomer(model);
    } else {
      await _service.updateCustomer(model);
    }
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Customer>>(
      future: future,
      builder: (context, snapshot) {
        return AsyncModule(
          title: 'Musteriler',
          subtitle: 'Musteri kartlari ve veresiye takibi',
          snapshot: snapshot,
          actions: [
            FilledButton.icon(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.person_add_alt_rounded),
              label: const Text('Yeni Musteri'),
            ),
          ],
          builder: (customers) {
            final filtered = customers.where((customer) {
              final query = search.toLowerCase();
              return query.isEmpty ||
                  customer.fullName.toLowerCase().contains(query) ||
                  customer.phone.toLowerCase().contains(query) ||
                  customer.address.toLowerCase().contains(query);
            }).toList();

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Musteri ara',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                  onChanged: (value) => setState(() => search = value),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    StatCard(
                      title: 'Toplam Musteri',
                      value: '${customers.length}',
                    ),
                    StatCard(
                      title: 'Toplam Veresiye',
                      value: money(
                        customers.fold<double>(
                          0,
                          (sum, item) => sum + item.totalDebt,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...filtered.map(
                  (customer) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      title: Text(customer.fullName),
                      subtitle: Text('${customer.phone} • ${customer.address}'),
                      trailing: Wrap(
                        spacing: 8,
                        children: [
                          Text(money(customer.totalDebt)),
                          IconButton(
                            onPressed: () => _openEditor(customer),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            onPressed: () async {
                              await _service.deleteCustomer(customer.id);
                              _reload();
                            },
                            icon: const Icon(Icons.delete_outline_rounded),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class CreditScreen extends StatefulWidget {
  const CreditScreen({super.key});

  @override
  State<CreditScreen> createState() => _CreditScreenState();
}

class _CreditScreenState extends State<CreditScreen> {
  late Future<CreditBundle> future;
  String? selectedCustomerId;
  final amountController = TextEditingController();
  final noteController = TextEditingController();

  CustomerService get _service =>
      context.read<AppController>().repository.customerService;

  @override
  void initState() {
    super.initState();
    future = _service.loadCreditBundle();
  }

  void _reload() {
    setState(() => future = _service.loadCreditBundle());
  }

  Future<void> _submit(bool payment) async {
    if (selectedCustomerId == null) {
      _toast('Musteri secmelisin.');
      return;
    }
    final amount = parseDouble(amountController.text);
    if (amount <= 0) {
      _toast('Tutar girmelisin.');
      return;
    }
    if (payment) {
      await _service.takePayment(
        selectedCustomerId!,
        amount,
        noteController.text.trim(),
      );
    } else {
      await _service.addDebt(
        selectedCustomerId!,
        amount,
        noteController.text.trim(),
      );
    }
    amountController.clear();
    noteController.clear();
    _reload();
  }

  @override
  void dispose() {
    amountController.dispose();
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<CreditBundle>(
      future: future,
      builder: (context, snapshot) {
        return AsyncModule(
          title: 'Veresiye',
          subtitle: 'Borclar, tahsilatlar ve hareket gecmisi',
          snapshot: snapshot,
          builder: (bundle) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  StatCard(
                    title: 'Toplam Borc',
                    value: money(bundle.totalDebt),
                  ),
                  StatCard(
                    title: 'Borclu Musteri',
                    value:
                        '${bundle.customers.where((item) => item.totalDebt > 0).length}',
                  ),
                  StatCard(
                    title: 'Tahsilat Sayisi',
                    value:
                        '${bundle.credits.where((item) => item.type == 'Tahsilat').length}',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: selectedCustomerId,
                        decoration: const InputDecoration(labelText: 'Musteri'),
                        items: bundle.customers
                            .map(
                              (item) => DropdownMenuItem(
                                value: item.id,
                                child: Text(
                                  '${item.fullName} • ${money(item.totalDebt)}',
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setState(() => selectedCustomerId = value),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: amountController,
                        decoration: const InputDecoration(labelText: 'Tutar'),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: noteController,
                        decoration: const InputDecoration(
                          labelText: 'Aciklama',
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              onPressed: () => _submit(false),
                              child: const Text('Borc Ekle'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _submit(true),
                              child: const Text('Tahsilat Al'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ...bundle.credits.map(
                (credit) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(credit.customerName),
                    subtitle: Text(
                      '${credit.type} • ${credit.note}\n${_dateFormat.format(credit.createdAt)}',
                    ),
                    isThreeLine: true,
                    trailing: Text(money(credit.amount)),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _toast(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  String paymentType = 'Tumu';
  DateTime? startDate;
  DateTime? endDate;

  @override
  Widget build(BuildContext context) {
    final service = context.read<AppController>().repository.saleService;
    return FutureBuilder<List<Sale>>(
      future: service.getSales(),
      builder: (context, snapshot) {
        return AsyncModule(
          title: 'Satis Gecmisi',
          subtitle: 'Filtreleme, satis detayi ve fis gorunumu',
          snapshot: snapshot,
          actions: [
            DropdownButton<String>(
              value: paymentType,
              items: const [
                DropdownMenuItem(value: 'Tumu', child: Text('Tumu')),
                DropdownMenuItem(value: 'Nakit', child: Text('Nakit')),
                DropdownMenuItem(value: 'Kart', child: Text('Kart')),
                DropdownMenuItem(value: 'Veresiye', child: Text('Veresiye')),
              ],
              onChanged: (value) =>
                  setState(() => paymentType = value ?? 'Tumu'),
            ),
          ],
          builder: (sales) {
            final filtered = sales.where((sale) {
              final matchesPayment =
                  paymentType == 'Tumu' || sale.paymentType == paymentType;
              final matchesStart =
                  startDate == null ||
                  !sale.createdAt.isBefore(
                    startDate!.copyWith(hour: 0, minute: 0),
                  );
              final matchesEnd =
                  endDate == null ||
                  !sale.createdAt.isAfter(
                    endDate!.copyWith(hour: 23, minute: 59),
                  );
              return matchesPayment && matchesStart && matchesEnd;
            }).toList();

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: () async {
                        final picked = await _pickDate(context, startDate);
                        if (picked != null) setState(() => startDate = picked);
                      },
                      child: Text(
                        startDate == null
                            ? 'Baslangic'
                            : _shortDateFormat.format(startDate!),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () async {
                        final picked = await _pickDate(context, endDate);
                        if (picked != null) setState(() => endDate = picked);
                      },
                      child: Text(
                        endDate == null
                            ? 'Bitis'
                            : _shortDateFormat.format(endDate!),
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => setState(() {
                        startDate = null;
                        endDate = null;
                        paymentType = 'Tumu';
                      }),
                      child: const Text('Temizle'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...filtered.map(
                  (sale) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ExpansionTile(
                      title: Text(_dateFormat.format(sale.createdAt)),
                      subtitle: Text(
                        '${sale.cashierName} • ${sale.paymentType}',
                      ),
                      trailing: Text(money(sale.grandTotal)),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              ...sale.items.map(
                                (item) => _SummaryRow(
                                  label:
                                      '${item.productName} x${item.quantity}',
                                  value: money(item.total),
                                ),
                              ),
                              const Divider(),
                              _SummaryRow(
                                label: 'Ara Toplam',
                                value: money(sale.subTotal),
                              ),
                              _SummaryRow(
                                label: 'Indirim',
                                value: money(sale.discount),
                              ),
                              _SummaryRow(
                                label: 'Genel Toplam',
                                value: money(sale.grandTotal),
                                strong: true,
                              ),
                              const SizedBox(height: 12),
                              Align(
                                alignment: Alignment.centerRight,
                                child: OutlinedButton(
                                  onPressed: () => showDialog<void>(
                                    context: context,
                                    builder: (context) =>
                                        ReceiptDialog(sale: sale),
                                  ),
                                  child: const Text('Fis Gor'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class CashMovementScreen extends StatelessWidget {
  const CashMovementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.read<AppController>().repository.saleService;
    return FutureBuilder<List<Sale>>(
      future: service.getSales(),
      builder: (context, snapshot) {
        return AsyncModule(
          title: 'Kasa Hareketleri',
          subtitle: 'Canli satis akisi ve odeme turu toplamlari',
          snapshot: snapshot,
          builder: (sales) {
            final today = DateTime.now();
            final todaySales = sales
                .where((sale) => sameDay(sale.createdAt, today))
                .toList();
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    StatCard(
                      title: 'Bugunku Toplam',
                      value: money(
                        todaySales.fold<double>(
                          0,
                          (sum, item) => sum + item.grandTotal,
                        ),
                      ),
                    ),
                    StatCard(
                      title: 'Nakit',
                      value: money(
                        sales
                            .where((item) => item.paymentType == 'Nakit')
                            .fold<double>(
                              0,
                              (sum, item) => sum + item.grandTotal,
                            ),
                      ),
                    ),
                    StatCard(
                      title: 'Kart',
                      value: money(
                        sales
                            .where((item) => item.paymentType == 'Kart')
                            .fold<double>(
                              0,
                              (sum, item) => sum + item.grandTotal,
                            ),
                      ),
                    ),
                    StatCard(
                      title: 'Veresiye',
                      value: money(
                        sales
                            .where((item) => item.paymentType == 'Veresiye')
                            .fold<double>(
                              0,
                              (sum, item) => sum + item.grandTotal,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...sales.map(
                  (sale) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text(_dateFormat.format(sale.createdAt)),
                      subtitle: Text(
                        '${sale.cashierName} • ${sale.paymentType} • ${sale.items.length} urun',
                      ),
                      trailing: Text(money(sale.grandTotal)),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class ReceiptDialog extends StatelessWidget {
  const ReceiptDialog({super.key, required this.sale});

  final Sale sale;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<MarketSettings>(
      future: context
          .read<AppController>()
          .repository
          .settingsService
          .getSettings(),
      builder: (context, snapshot) {
        final settings = snapshot.data ?? MarketSettings.empty();
        return AlertDialog(
          title: const Text('Fis Onizleme'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Column(
                      children: [
                        if (settings.logoUrl.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Image.network(settings.logoUrl, height: 52),
                          ),
                        Text(
                          settings.marketName,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(settings.address, textAlign: TextAlign.center),
                        Text(settings.phone),
                      ],
                    ),
                  ),
                  const Divider(height: 24),
                  Text(_dateFormat.format(sale.createdAt)),
                  Text('Kasiyer: ${sale.cashierName}'),
                  Text('Odeme: ${sale.paymentType}'),
                  const Divider(height: 24),
                  ...sale.items.map(
                    (item) => _SummaryRow(
                      label: '${item.productName} x${item.quantity}',
                      value: money(item.total),
                    ),
                  ),
                  const Divider(height: 24),
                  _SummaryRow(label: 'Ara Toplam', value: money(sale.subTotal)),
                  _SummaryRow(label: 'Indirim', value: money(sale.discount)),
                  _SummaryRow(
                    label: 'Genel Toplam',
                    value: money(sale.grandTotal),
                    strong: true,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    settings.receiptFooter,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Kapat'),
            ),
          ],
        );
      },
    );
  }
}

class ReceiptPreview extends StatelessWidget {
  const ReceiptPreview({super.key, required this.settings});

  final MarketSettings settings;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Fis Onizleme', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (settings.logoUrl.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Image.network(settings.logoUrl, height: 48),
              ),
            Text(
              settings.marketName,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(settings.address),
            Text(settings.phone),
            const Divider(height: 24),
            const _SummaryRow(label: 'Coca Cola 1L', value: '₺25,00'),
            const _SummaryRow(label: 'Doritos Taco', value: '₺30,00'),
            const Divider(height: 24),
            _SummaryRow(label: 'TOPLAM', value: money(55), strong: true),
            const SizedBox(height: 12),
            Text(
              settings.receiptFooter,
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}

class AsyncModule<T> extends StatelessWidget {
  const AsyncModule({
    super.key,
    required this.title,
    required this.subtitle,
    required this.snapshot,
    required this.builder,
    this.actions = const [],
  });

  final String title;
  final String subtitle;
  final AsyncSnapshot<T> snapshot;
  final List<Widget> actions;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: _ModuleHeader(
            title: title,
            subtitle: subtitle,
            actions: actions,
          ),
        ),
        Expanded(
          child: snapshot.connectionState == ConnectionState.waiting
              ? const Center(child: CircularProgressIndicator())
              : snapshot.hasError
              ? Center(child: Text(_messageFromError(snapshot.error!)))
              : builder(snapshot.data as T),
        ),
      ],
    );
  }
}

class _ModuleHeader extends StatelessWidget {
  const _ModuleHeader({
    required this.title,
    required this.subtitle,
    this.actions = const [],
  });

  final String title;
  final String subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.of(context).size.width < 760;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0x54152A33), Color(0x30111D24)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _borderColor),
      ),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white70, height: 1.4),
                ),
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Wrap(spacing: 8, runSpacing: 8, children: actions),
                ],
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Colors.white70,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                if (actions.isNotEmpty)
                  Wrap(spacing: 8, runSpacing: 8, children: actions),
              ],
            ),
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 208,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF132731), Color(0xFF0B171D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: _borderColor),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 22,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                gradient: const LinearGradient(colors: [_mint, _cyan]),
              ),
            ),
            const SizedBox(height: 14),
            Text(title, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppBackdrop extends StatelessWidget {
  const _AppBackdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_bgPrimary, Color(0xFF09171C), Color(0xFF071114)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        const Positioned(
          left: -120,
          top: -80,
          child: _GlowOrb(
            size: 320,
            colors: [Color(0x5536FFC0), Color(0x0036FFC0)],
          ),
        ),
        const Positioned(
          right: -120,
          top: 120,
          child: _GlowOrb(
            size: 280,
            colors: [Color(0x4440D9FF), Color(0x0040D9FF)],
          ),
        ),
        const Positioned(
          right: -80,
          bottom: -100,
          child: _GlowOrb(
            size: 260,
            colors: [Color(0x33FFC967), Color(0x00FFC967)],
          ),
        ),
        child,
      ],
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.colors});

  final double size;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: colors),
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({
    required this.icon,
    required this.title,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withValues(alpha: 0.95), const Color(0xFF0A151A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: _borderColor),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.18),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(text, style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xE0142630), Color(0xD90A161B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 22,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

class _DashboardShowcase extends StatelessWidget {
  const _DashboardShowcase({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final week = data.last7Days;
    final previous = week
        .take(max(week.length - 1, 0))
        .fold<double>(0, (sum, item) => sum + item.total);
    final current = week.isEmpty ? 0 : week.last.total;
    final growth = previous <= 0
        ? 100.0
        : ((current - (previous / max(week.length - 1, 1))) /
                  (previous / max(week.length - 1, 1))) *
              100;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF16323C), Color(0xFF0C171E), Color(0xFF091116)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x55000000),
            blurRadius: 30,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 1040;
          final medium = constraints.maxWidth >= 760;
          final badgeWidth = wide
              ? 170.0
              : medium
              ? ((constraints.maxWidth - 12) / 2).clamp(160.0, 220.0)
              : constraints.maxWidth;
          final chart = _CinematicSalesChart(
            points: week,
            maxWidth: constraints.maxWidth,
          );
          final summary = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: _borderColor),
                ),
                child: const Text(
                  'Canli performans panoramasi',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Marketin nabzi tek bakista burada.',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Son 7 gunun satis ritmi, bugunku ciro, kritik stok baskisi ve en sicak urun hareketleri tek merkezde toplanir.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.white70,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: badgeWidth,
                    child: _MetricBadge(
                      label: 'Bugunku Ciro',
                      value: money(data.todayTotal),
                      tone: _mint,
                    ),
                  ),
                  SizedBox(
                    width: badgeWidth,
                    child: _MetricBadge(
                      label: 'Gunluk Trend',
                      value:
                          '${growth.isFinite ? growth.toStringAsFixed(1) : '0.0'}%',
                      tone: _cyan,
                    ),
                  ),
                  SizedBox(
                    width: badgeWidth,
                    child: _MetricBadge(
                      label: 'Kritik Stok',
                      value: '${data.lowStockCount} urun',
                      tone: _amber,
                    ),
                  ),
                ],
              ),
            ],
          );

          if (!wide) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [summary, const SizedBox(height: 18), chart],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 11, child: summary),
              const SizedBox(width: 18),
              Expanded(flex: 12, child: chart),
            ],
          );
        },
      ),
    );
  }
}

class _MetricBadge extends StatelessWidget {
  const _MetricBadge({
    required this.label,
    required this.value,
    required this.tone,
  });

  final String label;
  final String value;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tone.withValues(alpha: 0.24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: tone,
            ),
          ),
        ],
      ),
    );
  }
}

class _CinematicSalesChart extends StatelessWidget {
  const _CinematicSalesChart({required this.points, required this.maxWidth});

  final List<DailySales> points;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final maxValue = points.fold<double>(
      0,
      (maxSoFar, item) => item.total > maxSoFar ? item.total : maxSoFar,
    );
    final chartHeight = (maxWidth * 0.28).clamp(180.0, 320.0);
    final topValue = maxValue <= 0 ? 0 : maxValue;
    final midValue = topValue / 2;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xAA13242D), Color(0x44111D24)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gelir Akisi',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Yukselen ivmeyi hissettiren premium satis egri gorunumu',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              Text(
                money(maxValue),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: _amber,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: chartHeight,
            child: Row(
              children: [
                SizedBox(
                  width: 52,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        money(topValue),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white54,
                        ),
                      ),
                      Text(
                        money(midValue),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white54,
                        ),
                      ),
                      const Text(
                        '0',
                        style: TextStyle(fontSize: 11, color: Colors.white54),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CustomPaint(
                    painter: _SalesPulsePainter(points),
                    child: Container(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(left: 62),
            child: Row(
              children: points
                  .map(
                    (item) => Expanded(
                      child: Text(
                        _shortDateFormat.format(item.date),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white54,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _SalesPulsePainter extends CustomPainter {
  _SalesPulsePainter(this.points);

  final List<DailySales> points;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final background = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0x2218F0B8), Color(0x1117B4FF), Color(0x00FFFFFF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(24)),
      background,
    );

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = 0; i < 5; i++) {
      final dy = size.height * (i / 4);
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), gridPaint);
    }

    if (points.isEmpty) return;

    final maxValue = points.fold<double>(
      1,
      (maxSoFar, item) => item.total > maxSoFar ? item.total : maxSoFar,
    );
    final stepX = points.length == 1
        ? size.width
        : size.width / (points.length - 1);
    final offsets = <Offset>[];

    for (var i = 0; i < points.length; i++) {
      final x = stepX * i;
      final normalized = points[i].total / maxValue;
      final y = size.height - (normalized * (size.height - 24)) - 12;
      offsets.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (var i = 0; i < offsets.length - 1; i++) {
      final current = offsets[i];
      final next = offsets[i + 1];
      final controlX = (current.dx + next.dx) / 2;
      linePath.cubicTo(
        controlX,
        current.dy,
        controlX,
        next.dy,
        next.dx,
        next.dy,
      );
    }

    final fillPath = Path.from(linePath)
      ..lineTo(offsets.last.dx, size.height)
      ..lineTo(offsets.first.dx, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0x8836FFC0), Color(0x2236FFC0), Color(0x0036FFC0)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect);
    canvas.drawPath(fillPath, fillPaint);

    final glowPaint = Paint()
      ..color = _cyan.withValues(alpha: 0.28)
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(linePath, glowPaint);

    final linePaint = Paint()
      ..shader = const LinearGradient(
        colors: [_mint, _cyan, _amber],
      ).createShader(rect)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(linePath, linePaint);

    for (final point in offsets) {
      final pulse = Paint()..color = _mint.withValues(alpha: 0.18);
      canvas.drawCircle(point, 14, pulse);
      canvas.drawCircle(point, 5, Paint()..color = Colors.white);
      canvas.drawCircle(
        point,
        8,
        Paint()
          ..color = _mint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SalesPulsePainter oldDelegate) {
    return oldDelegate.points != points;
  }
}

class _ActionPanel extends StatelessWidget {
  const _ActionPanel({
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String title;
  final String description;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 10),
              Text(
                description,
                style: const TextStyle(color: Colors.white70, height: 1.4),
              ),
              const SizedBox(height: 14),
              FilledButton(onPressed: onPressed, child: Text(buttonLabel)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.strong = false,
  });

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong
        ? Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)
        : Theme.of(context).textTheme.bodyLarge;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF173039), Color(0xFF102026)],
        ),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: _borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: _mint),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }
}

class _SideNav extends StatelessWidget {
  const _SideNav({
    required this.items,
    required this.selected,
    required this.onSelect,
  });

  final List<NavItem> items;
  final AppSection selected;
  final ValueChanged<AppSection> onSelect;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    return Container(
      width: 268,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF09151A), Color(0xFF102028)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0x441E403F), Color(0x221A2530)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MOTUS',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Market Flutter',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 12),
                Row(
                  children: const [
                    Expanded(
                      child: _MiniStatPill(
                        label: 'Sistem',
                        value: 'Canli',
                        color: _mint,
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: _MiniStatPill(
                        label: 'Veri',
                        value: 'Firebase',
                        color: _cyan,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView(
              children: items.map((item) {
                final active = item.section == selected;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 2,
                    ),
                    tileColor: active
                        ? const Color(0xFF173039).withValues(alpha: 0.9)
                        : Colors.white.withValues(alpha: 0.02),
                    leading: Icon(item.icon),
                    title: Text(item.label),
                    onTap: () => onSelect(item.section),
                  ),
                );
              }).toList(),
            ),
          ),
          Card(
            child: ListTile(
              leading: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [_mint, _cyan]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: Color(0xFF041010),
                ),
              ),
              title: Text(controller.currentUser?.fullName ?? 'Kullanici'),
              subtitle: Text(controller.currentUser?.role ?? 'Personel'),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: () => controller.logout(),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Cikis Yap'),
          ),
        ],
      ),
    );
  }
}

class _DrawerNav extends StatelessWidget {
  const _DrawerNav({
    required this.items,
    required this.selected,
    required this.onSelect,
  });

  final List<NavItem> items;
  final AppSection selected;
  final ValueChanged<AppSection> onSelect;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0x441E403F), Color(0x221A2530)],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MOTUS Market',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Mobil uyumlu kartli yonetim paneli',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    children: [
                      Expanded(
                        child: _MiniStatPill(
                          label: 'Sistem',
                          value: 'Canli',
                          color: _mint,
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: _MiniStatPill(
                          label: 'Veri',
                          value: 'Firebase',
                          color: _cyan,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView(
                children: items.map((item) {
                  final active = item.section == selected;
                  return ListTile(
                    selected: active,
                    tileColor: active
                        ? const Color(0xFF173039).withValues(alpha: 0.85)
                        : Colors.transparent,
                    leading: Icon(item.icon),
                    title: Text(item.label),
                    onTap: () => onSelect(item.section),
                  );
                }).toList(),
              ),
            ),
            ListTile(
              tileColor: Colors.white.withValues(alpha: 0.03),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [_mint, _cyan]),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: Color(0xFF031010),
                ),
              ),
              title: Text(controller.currentUser?.fullName ?? 'Kullanici'),
              subtitle: Text(controller.currentUser?.role ?? ''),
            ),
            FilledButton(
              onPressed: () => controller.logout(),
              child: const Text('Cikis Yap'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStatPill extends StatelessWidget {
  const _MiniStatPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.white70),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );
  }
}

class NavItem {
  const NavItem({
    required this.section,
    required this.label,
    required this.subtitle,
    required this.icon,
    this.adminOnly = false,
  });

  final AppSection section;
  final String label;
  final String subtitle;
  final IconData icon;
  final bool adminOnly;
}

const _navItems = [
  NavItem(
    section: AppSection.cashRegister,
    label: 'Kasa Ekrani',
    subtitle: 'Hizli satis',
    icon: Icons.point_of_sale_rounded,
  ),
  NavItem(
    section: AppSection.dashboard,
    label: 'Dashboard',
    subtitle: 'Genel gorunum',
    icon: Icons.dashboard_rounded,
    adminOnly: true,
  ),
  NavItem(
    section: AppSection.products,
    label: 'Urunler',
    subtitle: 'Kart ve fiyat yonetimi',
    icon: Icons.inventory_2_rounded,
    adminOnly: true,
  ),
  NavItem(
    section: AppSection.stock,
    label: 'Stok Takibi',
    subtitle: 'Stok kontrolu',
    icon: Icons.stacked_bar_chart_rounded,
    adminOnly: true,
  ),
  NavItem(
    section: AppSection.reports,
    label: 'Raporlar',
    subtitle: 'Filtreli satis raporu',
    icon: Icons.bar_chart_rounded,
    adminOnly: true,
  ),
  NavItem(
    section: AppSection.files,
    label: 'Dosya Yonetimi',
    subtitle: 'Excel iceri / disari',
    icon: Icons.folder_open_rounded,
    adminOnly: true,
  ),
  NavItem(
    section: AppSection.accounting,
    label: 'Muhasebe',
    subtitle: 'Gelir ozeti',
    icon: Icons.account_balance_wallet_rounded,
    adminOnly: true,
  ),
  NavItem(
    section: AppSection.endOfDay,
    label: 'Gun Sonu',
    subtitle: 'Kapanis kaydi',
    icon: Icons.event_available_rounded,
    adminOnly: true,
  ),
  NavItem(
    section: AppSection.staff,
    label: 'Personeller',
    subtitle: 'Kullanici yonetimi',
    icon: Icons.badge_rounded,
    adminOnly: true,
  ),
  NavItem(
    section: AppSection.settings,
    label: 'Ayarlar',
    subtitle: 'Market ve fis ayarlari',
    icon: Icons.settings_rounded,
    adminOnly: true,
  ),
  NavItem(
    section: AppSection.customers,
    label: 'Musteriler',
    subtitle: 'Musteri kartlari',
    icon: Icons.people_alt_rounded,
  ),
  NavItem(
    section: AppSection.credit,
    label: 'Veresiye',
    subtitle: 'Borc ve tahsilat',
    icon: Icons.wallet_rounded,
  ),
  NavItem(
    section: AppSection.sales,
    label: 'Satis Gecmisi',
    subtitle: 'Detayli islem listesi',
    icon: Icons.receipt_long_rounded,
  ),
  NavItem(
    section: AppSection.cashMovement,
    label: 'Kasa Hareketleri',
    subtitle: 'Canli satis akisi',
    icon: Icons.swap_horiz_rounded,
  ),
];

String money(num value) => _moneyFormat.format(value);

BoxDecoration _surfaceDecoration() {
  return BoxDecoration(
    gradient: const LinearGradient(
      colors: [Color(0xF20D1A20), Color(0xF2081318), Color(0xF20A171B)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    border: Border.all(color: _borderColor),
  );
}

Future<DateTime?> _pickDate(BuildContext context, DateTime? initial) {
  return showDatePicker(
    context: context,
    initialDate: initial ?? DateTime.now(),
    firstDate: DateTime(2020),
    lastDate: DateTime(2100),
  );
}

Future<XFile?> _pickProductImage(BuildContext context) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.camera_alt_rounded),
            title: const Text('Kamera ile cek'),
            onTap: () => Navigator.of(context).pop(ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_rounded),
            title: const Text('Galeriden sec'),
            onTap: () => Navigator.of(context).pop(ImageSource.gallery),
          ),
        ],
      ),
    ),
  );

  if (source == null) return null;
  return ImagePicker().pickImage(
    source: source,
    imageQuality: 55,
    maxWidth: 1200,
    maxHeight: 1200,
  );
}

Future<String> _resolveStorageValue(Reference ref) async {
  for (var attempt = 0; attempt < 4; attempt++) {
    try {
      return await ref.getDownloadURL();
    } on FirebaseException catch (error) {
      if (error.code != 'object-not-found' || attempt == 3) {
        return ref.fullPath;
      }
      await Future<void>.delayed(Duration(milliseconds: 300 * (attempt + 1)));
    }
  }
  return ref.fullPath;
}

Future<String?> _resolveProductImageUrl(String imageUrl) async {
  if (imageUrl.trim().isEmpty) return null;
  if (imageUrl.startsWith('data:image/')) return imageUrl;
  if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
    return imageUrl;
  }

  try {
    return await _resolveStorageValue(FirebaseStorage.instance.ref(imageUrl));
  } catch (_) {
    return null;
  }
}

class _ProductImageThumb extends StatelessWidget {
  const _ProductImageThumb({
    required this.imageUrl,
    required this.placeholderIcon,
    required this.iconSize,
  });

  final String imageUrl;
  final IconData placeholderIcon;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.trim().isEmpty) {
      return _buildPlaceholder();
    }

    if (imageUrl.startsWith('data:image/')) {
      final bytes = _decodeDataImage(imageUrl);
      if (bytes == null) return _buildPlaceholder();
      return Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true);
    }

    return FutureBuilder<String?>(
      future: _resolveProductImageUrl(imageUrl),
      builder: (context, snapshot) {
        final resolvedUrl = snapshot.data;
        if (resolvedUrl == null || resolvedUrl.isEmpty) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          }
          return _buildPlaceholder();
        }

        return Image.network(
          resolvedUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _buildPlaceholder(),
        );
      },
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: const Color(0xFF12342D),
      alignment: Alignment.center,
      child: Icon(placeholderIcon, size: iconSize, color: Colors.white70),
    );
  }
}

Uint8List? _decodeDataImage(String value) {
  final commaIndex = value.indexOf(',');
  if (commaIndex == -1) return null;
  try {
    return base64Decode(value.substring(commaIndex + 1));
  } catch (_) {
    return null;
  }
}

class _MobileCashHeader extends StatelessWidget {
  const _MobileCashHeader({
    required this.heldCount,
    required this.onHoldCart,
    required this.onHeldCarts,
    this.onDiscount,
  });

  final int heldCount;
  final VoidCallback onHoldCart;
  final VoidCallback onHeldCarts;
  final VoidCallback? onDiscount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0x441A3B37), Color(0x24131D23)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kasa Ekrani',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Hizli satis ve bekleyen sepet yonetimi',
                      style: TextStyle(color: Colors.white70, height: 1.35),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: _mint.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: _borderColor),
                ),
                child: Text(
                  '$heldCount bekleyen',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton.icon(
                onPressed: onHoldCart,
                icon: const Icon(Icons.pause_circle_outline_rounded),
                label: const Text('Askiya Al'),
              ),
              OutlinedButton.icon(
                onPressed: onHeldCarts,
                icon: const Icon(Icons.people_alt_outlined),
                label: const Text('Bekleyenler'),
              ),
              if (onDiscount != null)
                FilledButton.icon(
                  onPressed: onDiscount,
                  icon: const Icon(Icons.percent_rounded),
                  label: const Text('Indirim'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProductManagementCard extends StatelessWidget {
  const _ProductManagementCard({
    required this.product,
    required this.compact,
    required this.onEdit,
    required this.onDelete,
  });

  final Product product;
  final bool compact;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final stockColor = product.stock <= 0
        ? Colors.redAccent
        : product.stock <= 10
        ? _amber
        : _mint;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: const Color(0xFF12342D),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: _ProductImageThumb(
                          imageUrl: product.imageUrl,
                          placeholderIcon: Icons.inventory_2_rounded,
                          iconSize: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              product.category.isEmpty
                                  ? product.barcode
                                  : '${product.category} • ${product.barcode}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _InfoTag(
                          label: 'Fiyat',
                          value: money(product.sellPrice),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _InfoTag(
                          label: 'Stok',
                          value: '${product.stock}',
                          valueColor: stockColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onEdit,
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Duzenle'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onDelete,
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Sil'),
                        ),
                      ),
                    ],
                  ),
                ],
              )
            : Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xFF12342D),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _ProductImageThumb(
                      imageUrl: product.imageUrl,
                      placeholderIcon: Icons.inventory_2_rounded,
                      iconSize: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${product.category} • ${product.barcode}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(money(product.sellPrice)),
                      const SizedBox(height: 4),
                      Text(
                        'Stok ${product.stock}',
                        style: TextStyle(color: stockColor),
                      ),
                    ],
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ],
              ),
      ),
    );
  }
}

class _StaffManagementCard extends StatelessWidget {
  const _StaffManagementCard({
    required this.user,
    required this.compact,
    required this.onEdit,
    required this.onDelete,
  });

  final MarketUser user;
  final bool compact;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  user.username,
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white60),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(label: Text(user.role)),
                    Chip(
                      label: Text(user.emailVerified ? 'Onayli' : 'Onaysiz'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Duzenle'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onDelete,
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text('Sil'),
                      ),
                    ),
                  ],
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.fullName,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      Text('${user.username} • ${user.email}'),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Chip(label: Text(user.role)),
                    Chip(
                      label: Text(user.emailVerified ? 'Onayli' : 'Onaysiz'),
                    ),
                    IconButton(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _InfoTag extends StatelessWidget {
  const _InfoTag({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.white60),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: valueColor ?? Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

String _authTitle(AuthView view) {
  return switch (view) {
    AuthView.login => 'Giris Yap',
    AuthView.register => 'Yeni Hesap',
    AuthView.verifyRegister => 'Mail Dogrulama',
    AuthView.forgotPassword => 'Sifre Sifirla',
  };
}

String _authSubtitle(AuthView view) {
  return switch (view) {
    AuthView.login => 'Market paneline erismek icin bilgilerini gir.',
    AuthView.register => 'Yeni kullanici olustur ve kodu dogrula.',
    AuthView.verifyRegister => 'Mail adresine gonderilen 6 haneli kodu gir.',
    AuthView.forgotPassword => 'Kullaniciyi dogrula ve yeni sifreyi belirle.',
  };
}

String _messageFromError(Object error) {
  final text = error.toString();
  return text.startsWith('Exception: ') ? text.substring(11) : text;
}

void _writeCell(Sheet sheet, int column, int row, String value) {
  sheet
      .cell(CellIndex.indexByColumnRow(columnIndex: column, rowIndex: row))
      .value = TextCellValue(
    value,
  );
}

String _readCell(Sheet table, int column, int row) {
  final cell = table
      .cell(CellIndex.indexByColumnRow(columnIndex: column, rowIndex: row))
      .value;
  return cell?.toString().trim() ?? '';
}

Future<void> _shareExcelFile(Excel excel, String name) async {
  final bytes = excel.encode();
  if (bytes == null) return;
  await SharePlus.instance.share(
    ShareParams(
      files: [
        XFile.fromData(
          Uint8List.fromList(bytes),
          mimeType:
              'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
          name: name,
        ),
      ],
      fileNameOverrides: [name],
      text: name,
      downloadFallbackEnabled: true,
    ),
  );
}
