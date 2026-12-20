import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/l10n/app_translations.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/noti_mascot.dart';
import '../../../shared/widgets/toast.dart';
import '../domain/user_model.dart';
import 'auth_controller.dart';

/// Slide-over auth drawer matching `AuthShell.jsx`, `Login.jsx`, `Register.jsx`,
/// `login.png`, and `register.png`.
///
/// Features blurred backdrop, 3D square close button, animated enter/exit/mode
/// switch, Laravel Sanctum login & register calls, 422 inline field validation,
/// and password eye toggles.
class AuthDrawerOverlay extends ConsumerStatefulWidget {
  const AuthDrawerOverlay({
    super.key,
    required this.mode,
    required this.onClose,
    required this.onSwitchMode,
    this.initialEmail,
    this.initialSuccessMessage,
  });

  final String mode; // 'login' | 'register'
  final VoidCallback onClose;
  final void Function(String nextMode, {String? email, String? successMessage})
      onSwitchMode;
  final String? initialEmail;
  final String? initialSuccessMessage;

  @override
  ConsumerState<AuthDrawerOverlay> createState() => _AuthDrawerOverlayState();
}

class _AuthDrawerOverlayState extends ConsumerState<AuthDrawerOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    )..forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _requestClose() async {
    if (_closing) return;
    _closing = true;
    await _anim.reverse();
    if (mounted) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final drawerW = screenW > 480 ? 460.0 : screenW;

    final curved = CurvedAnimation(
      parent: _anim,
      curve: AppMotion.easeOutSnappy,
      reverseCurve: Curves.easeIn,
    );

    return Positioned.fill(
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): _requestClose,
        },
        child: Focus(
          autofocus: true,
          child: Stack(
            children: [
              // Blurred translucent backdrop matching Auth.module.css
              FadeTransition(
                opacity: curved,
                child: GestureDetector(
                  onTap: _requestClose,
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                    child: const ColoredBox(
                      color: Color(0x4D0F1E5C), // rgba(15, 30, 92, 0.30)
                      child: SizedBox.expand(),
                    ),
                  ),
                ),
              ),
              // Sliding panel from the right
              Align(
                alignment: Alignment.centerRight,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(1, 0),
                    end: Offset.zero,
                  ).animate(curved),
                  child: Container(
                    width: drawerW,
                    height: double.infinity,
                    decoration: const BoxDecoration(
                      color: AppColors.bg,
                      border: Border(
                        left: BorderSide(color: AppColors.line, width: 2),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x140F1E5C),
                          offset: Offset(-10, 0),
                          blurRadius: 30,
                        ),
                      ],
                    ),
                    child: SafeArea(
                      child: Stack(
                        children: [
                          SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              switchInCurve: Curves.easeOut,
                              switchOutCurve: Curves.easeIn,
                              child: widget.mode == 'register'
                                  ? _RegisterForm(
                                      key: const ValueKey('register'),
                                      onSwitchToLogin: ({
                                        email,
                                        successMessage,
                                      }) =>
                                          widget.onSwitchMode(
                                        'login',
                                        email: email,
                                        successMessage: successMessage,
                                      ),
                                    )
                                  : _LoginForm(
                                      key: const ValueKey('login'),
                                      initialEmail: widget.initialEmail,
                                      initialSuccessMessage:
                                          widget.initialSuccessMessage,
                                      onSwitchToRegister: () =>
                                          widget.onSwitchMode('register'),
                                    ),
                            ),
                          ),
                          // 3D Close button matching .closeBtn in Auth.module.css
                          Positioned(
                            top: 16,
                            right: 16,
                            child: Semantics(
                              button: true,
                              label: 'Tutup panel autentikasi',
                              child: GestureDetector(
                                onTap: _requestClose,
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: AppRadius.smAll,
                                    border: Border.all(
                                      color: AppColors.line,
                                      width: 2,
                                    ),
                                    boxShadow: AppShadows.card3d,
                                  ),
                                  child: const Icon(
                                    RemixIcons.closeLine,
                                    size: 24,
                                    color: AppColors.navy900,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoginForm extends ConsumerStatefulWidget {
  const _LoginForm({
    super.key,
    this.initialEmail,
    this.initialSuccessMessage,
    required this.onSwitchToRegister,
  });

  final String? initialEmail;
  final String? initialSuccessMessage;
  final VoidCallback onSwitchToRegister;

  @override
  ConsumerState<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<_LoginForm> {
  late final TextEditingController _emailCtrl;
  final _passwordCtrl = TextEditingController();
  bool _loading = false;
  String _error = '';
  String _success = '';
  Map<String, String> _fieldErrors = const {};

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(text: widget.initialEmail ?? '');
    _success = widget.initialSuccessMessage ?? '';
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final t = AppStrings.of(ref.read(languageProvider));
    setState(() {
      _error = '';
      _success = '';
      _fieldErrors = const {};
      _loading = true;
    });

    try {
      final res = await ref.read(dioProvider).post<Map<String, dynamic>>(
        '/login',
        data: {
          'email': _emailCtrl.text.trim(),
          'password': _passwordCtrl.text,
        },
      );
      final token = res.data?['token']?.toString();
      final rawUser = res.data?['user'];

      if (token == null || token.isEmpty || rawUser is! Map<String, dynamic>) {
        setState(() {
          _error = t.isEn
              ? 'Invalid login response from server.'
              : 'Respons login dari server tidak valid.';
        });
        return;
      }

      final user = UserModel.fromJson(rawUser);
      await ref
          .read(authControllerProvider.notifier)
          .saveSession(token: token, user: user);

      if (mounted) {
        context.go(user.isAdmin ? AppRoutes.admin : AppRoutes.dashboard);
      }
    } on DioException catch (e) {
      final mapped = ApiException.fromDioException(
        e,
        fallback:
            t.isEn ? 'Incorrect email or password.' : 'Email atau password salah.',
      );
      if (mounted) {
        setState(() {
          _fieldErrors = mapped.fieldErrors;
          _error = mapped.fieldErrors.isNotEmpty
              ? mapped.fieldErrors.values.first
              : mapped.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = t.genericError);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.of(ref.watch(languageProvider));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: NotiMascot(expression: NotiExpression.senang, size: 72),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.only(right: 48),
          child: Text(t.loginTitle, style: AppTextStyles.displayMd),
        ),
        const SizedBox(height: 6),
        Text(t.loginSubtitle, style: AppTextStyles.bodyMuted),
        const SizedBox(height: 24),
        if (_success.isNotEmpty) ...[
          _FormAlertBanner(message: _success, isSuccess: true),
          const SizedBox(height: 16),
        ],
        if (_error.isNotEmpty) ...[
          _FormAlertBanner(message: _error, isSuccess: false),
          const SizedBox(height: 16),
        ],
        AppTextField(
          controller: _emailCtrl,
          label: t.emailLabel,
          hintText: t.emailPlaceholder,
          prefixIcon: RemixIcons.mailLine,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          errorText: _fieldErrors['email'],
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _passwordCtrl,
          label: t.passwordLabel,
          hintText: t.loginPasswordPlaceholder,
          prefixIcon: RemixIcons.lock2Line,
          isPassword: true,
          textInputAction: TextInputAction.done,
          errorText: _fieldErrors['password'],
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 24),
        AppButton(
          fullWidth: true,
          size: AppButtonSize.lg,
          loading: _loading,
          onPressed: _submit,
          child: Text(_loading ? t.processing : t.loginSubmit),
        ),
        const SizedBox(height: 28),
        const Divider(color: AppColors.line, thickness: 2),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(t.loginSwitchText, style: AppTextStyles.small),
            TextButton(
              onPressed: widget.onSwitchToRegister,
              child: Text(
                t.loginSwitchLabel,
                style: AppTextStyles.label.copyWith(color: AppColors.blue600),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RegisterForm extends ConsumerStatefulWidget {
  const _RegisterForm({super.key, required this.onSwitchToLogin});

  final void Function({String? email, String? successMessage}) onSwitchToLogin;

  @override
  ConsumerState<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends ConsumerState<_RegisterForm> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;
  String _error = '';
  Map<String, String> _fieldErrors = const {};

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final t = AppStrings.of(ref.read(languageProvider));
    final clientErrors = <String, String>{};
    if (_confirmCtrl.text.isEmpty) {
      clientErrors['password_confirmation'] = t.isEn
          ? 'Password confirmation is required.'
          : 'Konfirmasi password wajib diisi.';
    } else if (_confirmCtrl.text != _passwordCtrl.text) {
      clientErrors['password_confirmation'] = t.isEn
          ? 'Password confirmation does not match.'
          : 'Konfirmasi password tidak cocok.';
    }

    if (clientErrors.isNotEmpty) {
      setState(() {
        _error = '';
        _fieldErrors = clientErrors;
      });
      return;
    }

    setState(() {
      _error = '';
      _fieldErrors = const {};
      _loading = true;
    });

    try {
      final res = await ref.read(dioProvider).post<Map<String, dynamic>>(
        '/register',
        data: {
          'name': _nameCtrl.text.trim(),
          'email': _emailCtrl.text.trim(),
          'password': _passwordCtrl.text,
          'password_confirmation': _confirmCtrl.text,
        },
      );
      final msg = res.data?['message']?.toString() ??
          (t.isEn
              ? 'Account created successfully. Please sign in.'
              : 'Akun berhasil dibuat, silakan masuk.');

      if (mounted) {
        ref.read(toastProvider.notifier).success(msg);
        widget.onSwitchToLogin(
          email: _emailCtrl.text.trim(),
          successMessage: msg,
        );
      }
    } on DioException catch (e) {
      final mapped = ApiException.fromDioException(
        e,
        fallback: t.isEn
            ? 'Sign up failed. Please double-check your details.'
            : 'Pendaftaran gagal. Periksa kembali datamu.',
      );
      final perField = Map<String, String>.from(mapped.fieldErrors);

      // Mirror Register.jsx: Laravel sometimes returns password confirmation
      // mismatch under `errors.password` instead of `errors.password_confirmation`.
      final rawData = e.response?.data;
      if (rawData is Map<String, dynamic> && rawData['errors'] is Map) {
        final rawErrors = rawData['errors'] as Map;
        final rawPw = rawErrors['password'];
        final pwMsgs = rawPw is List
            ? rawPw.map((v) => v.toString()).toList()
            : (rawPw != null ? [rawPw.toString()] : <String>[]);
        String? confirmMsg;
        for (final msg in pwMsgs) {
          if (msg.toLowerCase().contains('konfirmasi password')) {
            confirmMsg = msg;
            break;
          }
        }
        if (confirmMsg != null && !perField.containsKey('password_confirmation')) {
          perField['password_confirmation'] = confirmMsg;
          final remaining = pwMsgs.where((m) => m != confirmMsg).toList();
          if (remaining.isNotEmpty) {
            perField['password'] = remaining.first;
          } else {
            perField.remove('password');
          }
        }
      }

      if (mounted) {
        setState(() {
          _fieldErrors = perField;
          _error = perField.isNotEmpty ? '' : mapped.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = t.genericError);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.of(ref.watch(languageProvider));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: NotiMascot(expression: NotiExpression.senang, size: 72),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.only(right: 48),
          child: Text(t.registerTitle, style: AppTextStyles.displayMd),
        ),
        const SizedBox(height: 6),
        Text(t.registerSubtitle, style: AppTextStyles.bodyMuted),
        const SizedBox(height: 22),
        if (_error.isNotEmpty) ...[
          _FormAlertBanner(message: _error, isSuccess: false),
          const SizedBox(height: 16),
        ],
        AppTextField(
          controller: _nameCtrl,
          label: t.nameLabel,
          hintText: t.namePlaceholder,
          prefixIcon: RemixIcons.userSmileLine,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          errorText: _fieldErrors['name'],
          onChanged: (_) {
            if (_fieldErrors.containsKey('name')) {
              setState(() {
                _fieldErrors = Map<String, String>.from(_fieldErrors)
                  ..remove('name');
              });
            }
          },
        ),
        const SizedBox(height: 14),
        AppTextField(
          controller: _emailCtrl,
          label: t.emailLabel,
          hintText: t.emailPlaceholder,
          prefixIcon: RemixIcons.mailLine,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          errorText: _fieldErrors['email'],
          onChanged: (_) {
            if (_fieldErrors.containsKey('email')) {
              setState(() {
                _fieldErrors = Map<String, String>.from(_fieldErrors)
                  ..remove('email');
              });
            }
          },
        ),
        const SizedBox(height: 14),
        AppTextField(
          controller: _passwordCtrl,
          label: t.passwordLabel,
          hintText: t.registerPasswordPlaceholder,
          helperText: t.passwordHint,
          prefixIcon: RemixIcons.lock2Line,
          isPassword: true,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newPassword],
          errorText: _fieldErrors['password'],
          onChanged: (val) {
            final next = Map<String, String>.from(_fieldErrors)
              ..remove('password');
            if (_confirmCtrl.text.isNotEmpty) {
              if (val != _confirmCtrl.text) {
                next['password_confirmation'] = t.isEn
                    ? 'Password confirmation does not match.'
                    : 'Konfirmasi password tidak cocok.';
              } else {
                next.remove('password_confirmation');
              }
            }
            if (next.length != _fieldErrors.length ||
                next['password_confirmation'] !=
                    _fieldErrors['password_confirmation']) {
              setState(() => _fieldErrors = next);
            }
          },
        ),
        const SizedBox(height: 14),
        AppTextField(
          controller: _confirmCtrl,
          label: t.confirmPasswordLabel,
          hintText: t.confirmPasswordPlaceholder,
          prefixIcon: RemixIcons.shieldCheckLine,
          isPassword: true,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.newPassword],
          errorText: _fieldErrors['password_confirmation'],
          onChanged: (val) {
            final next = Map<String, String>.from(_fieldErrors);
            if (val.isNotEmpty && val != _passwordCtrl.text) {
              next['password_confirmation'] = t.isEn
                  ? 'Password confirmation does not match.'
                  : 'Konfirmasi password tidak cocok.';
            } else {
              next.remove('password_confirmation');
            }
            if (next['password_confirmation'] !=
                _fieldErrors['password_confirmation']) {
              setState(() => _fieldErrors = next);
            }
          },
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 22),
        AppButton(
          fullWidth: true,
          size: AppButtonSize.lg,
          loading: _loading,
          onPressed: _submit,
          child: Text(_loading ? t.processing : t.registerSubmit),
        ),
        const SizedBox(height: 24),
        const Divider(color: AppColors.line, thickness: 2),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(t.registerSwitchText, style: AppTextStyles.small),
            TextButton(
              onPressed: () => widget.onSwitchToLogin(),
              child: Text(
                t.registerSwitchLabel,
                style: AppTextStyles.label.copyWith(color: AppColors.blue600),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FormAlertBanner extends StatelessWidget {
  const _FormAlertBanner({required this.message, required this.isSuccess});

  final String message;
  final bool isSuccess;

  @override
  Widget build(BuildContext context) {
    final bg = isSuccess ? const Color(0xFFEEFFF8) : const Color(0xFFFFF0EE);
    final border = isSuccess ? AppColors.mint500 : AppColors.coral500;
    final fg = isSuccess ? AppColors.mintNotifInk : AppColors.coralNotifInk;
    final icon = isSuccess
        ? RemixIcons.checkboxCircleLine
        : RemixIcons.errorWarningLine;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.smAll,
        border: Border.all(color: border, width: 2),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.label.copyWith(color: fg, fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}
