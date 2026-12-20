import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import 'widgets/login_form.dart';
import 'widgets/register_form.dart';

/// Slide-over auth drawer matching `AuthShell.jsx`, `Login.jsx`, `Register.jsx`,
/// `login.png`, and `register.png`.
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
                      color: AppColors.authOverlayBackdrop,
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
                      boxShadow: AppShadows.authDrawerShadow,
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
                                  ? RegisterForm(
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
                                  : LoginForm(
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
