import 'dart:math';

import 'package:flutter/foundation.dart';

import '../core/app_core.dart';
import '../models/app_models.dart';
import '../services/app_services.dart';

class AppController extends ChangeNotifier {
  AppController()
    : repository = MarketRepository(
        userService: UserService(),
        productService: ProductService(),
        customerService: CustomerService(),
        saleService: SaleService(),
        settingsService: SettingsService(),
        endOfDayService: EndOfDayService(),
        localStore: LocalStore(),
        emailService: EmailService(),
      );

  final MarketRepository repository;
  bool ready = false;
  bool busy = false;
  MarketUser? currentUser;
  AuthView authView = AuthView.login;
  PendingRegistration? pendingRegistration;
  PasswordResetFlow? passwordResetFlow;
  String? helperCode;

  bool get isAdmin => currentUser?.role == 'Admin';

  Future<void> restoreSession() async {
    currentUser = await repository.localStore.restoreUser();
    ready = true;
    notifyListeners();
  }

  Future<void> login(String username, String password) async {
    await _runBusy(() async {
      final user = await repository.userService.login(username, password);
      if (user == null) {
        throw Exception('Kullanici adi veya sifre hatali.');
      }
      if (!user.emailVerified) {
        throw Exception('Mail dogrulamasi tamamlanmamis.');
      }

      currentUser = user;
      helperCode = null;
      passwordResetFlow = null;
      pendingRegistration = null;
      authView = AuthView.login;
      await repository.localStore.saveUser(user);
    });
  }

  Future<void> startRegister({
    required String fullName,
    required String username,
    required String email,
    required String password,
    required String role,
  }) async {
    await _runBusy(() async {
      if (await repository.userService.usernameExists(username)) {
        throw Exception('Bu kullanici adi zaten kayitli.');
      }

      final code = _generateCode();
      final sent = await repository.emailService.sendCode(
        email: email,
        subject: 'MOTUS Market Kayit Kodu',
        code: code,
      );

      helperCode = sent ? null : code;
      pendingRegistration = PendingRegistration(
        user: MarketUser(
          id: '',
          fullName: fullName,
          username: username,
          email: email,
          password: password,
          role: role,
          emailVerified: true,
          createdAt: DateTime.now(),
        ),
        code: code,
      );
      authView = AuthView.verifyRegister;
    });
  }

  Future<void> verifyRegistration(String code) async {
    await _runBusy(() async {
      final pending = pendingRegistration;
      if (pending == null) {
        throw Exception('Kayit oturumu bulunamadi.');
      }
      if (pending.code != code.trim()) {
        throw Exception('Dogrulama kodu hatali.');
      }

      await repository.userService.register(pending.user);
      pendingRegistration = null;
      helperCode = null;
      authView = AuthView.login;
    });
  }

  Future<void> startPasswordReset(String username) async {
    await _runBusy(() async {
      final user = await repository.userService.getByUsername(username);
      if (user == null) {
        throw Exception('Bu kullanici bulunamadi.');
      }
      if (user.email.isEmpty) {
        throw Exception('Kullaniciya ait e-posta adresi yok.');
      }

      final code = _generateCode();
      final sent = await repository.emailService.sendCode(
        email: user.email,
        subject: 'MOTUS Market Sifre Sifirlama',
        code: code,
      );

      helperCode = sent ? null : code;
      passwordResetFlow = PasswordResetFlow(username: username, code: code);
      authView = AuthView.forgotPassword;
    });
  }

  Future<void> completePasswordReset({
    required String code,
    required String newPassword,
  }) async {
    await _runBusy(() async {
      final flow = passwordResetFlow;
      if (flow == null) {
        throw Exception('Sifre sifirlama istegi bulunamadi.');
      }
      if (flow.code != code.trim()) {
        throw Exception('Dogrulama kodu hatali.');
      }
      if (newPassword.trim().length < 4) {
        throw Exception('Yeni sifre en az 4 karakter olmali.');
      }

      await repository.userService.resetPassword(
        flow.username,
        newPassword.trim(),
      );
      helperCode = null;
      passwordResetFlow = null;
      authView = AuthView.login;
    });
  }

  Future<void> logout() async {
    currentUser = null;
    helperCode = null;
    pendingRegistration = null;
    passwordResetFlow = null;
    authView = AuthView.login;
    await repository.localStore.clearUser();
    notifyListeners();
  }

  void showLogin() {
    authView = AuthView.login;
    notifyListeners();
  }

  void showRegister() {
    authView = AuthView.register;
    notifyListeners();
  }

  void showForgotPassword() {
    authView = AuthView.forgotPassword;
    notifyListeners();
  }

  Future<void> _runBusy(Future<void> Function() action) async {
    busy = true;
    notifyListeners();
    try {
      await action();
    } finally {
      busy = false;
      ready = true;
      notifyListeners();
    }
  }

  String _generateCode() => (100000 + Random().nextInt(900000)).toString();
}

class MarketRepository {
  const MarketRepository({
    required this.userService,
    required this.productService,
    required this.customerService,
    required this.saleService,
    required this.settingsService,
    required this.endOfDayService,
    required this.localStore,
    required this.emailService,
  });

  final UserService userService;
  final ProductService productService;
  final CustomerService customerService;
  final SaleService saleService;
  final SettingsService settingsService;
  final EndOfDayService endOfDayService;
  final LocalStore localStore;
  final EmailService emailService;
}
