import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../design_system.dart';
import '../supabase_config.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.onAuthenticated});

  final VoidCallback onAuthenticated;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _dniController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  var _isRegister = false;
  var _isLoading = false;
  String? _message;
  String? _error;
  String? _pendingConfirmationEmail;

  @override
  void dispose() {
    _dniController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final dni = _dniController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() {
      _message = null;
      _error = null;
    });

    if (_isRegister && !RegExp(r'^\d{8}$').hasMatch(dni)) {
      setState(
        () => _error =
            'Qué pasó: el DNI no tiene el formato correcto.\nQué hacer: ingresa exactamente 8 dígitos, sin espacios ni guiones.',
      );
      return;
    }
    if (!email.contains('@')) {
      setState(
        () => _error =
            'Qué pasó: el email no parece válido.\nQué hacer: escribe tu correo completo, por ejemplo nombre@correo.com.',
      );
      return;
    }
    if (password.length < 8) {
      setState(
        () => _error =
            'Qué pasó: la contraseña es muy corta.\nQué hacer: usa al menos 8 caracteres.',
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final auth = Supabase.instance.client.auth;
      if (_isRegister) {
        final response = await auth.signUp(
          email: email,
          password: password,
          data: {'dni': dni},
          emailRedirectTo: _redirectUrl,
        );

        if (response.session != null) {
          widget.onAuthenticated();
          return;
        }

        setState(() {
          _pendingConfirmationEmail = email;
          _message =
              'Cuenta creada. Revisa spam/promociones y confirma tu correo. Si no llega en 1-2 minutos, usa Reenviar confirmación.';
          _isRegister = false;
          _passwordController.clear();
        });
      } else {
        await auth.signInWithPassword(email: email, password: password);
        widget.onAuthenticated();
      }
    } on AuthException catch (error) {
      setState(() {
        if (_isEmailNotConfirmed(error)) {
          _pendingConfirmationEmail = email;
        }
        _error = _friendlyAuthError(error);
      });
    } catch (_) {
      setState(
        () => _error =
            'Qué pasó: no se pudo completar la acción.\nQué hacer: revisa tu conexión a internet e intenta nuevamente.',
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String get _redirectUrl {
    return SupabaseConfig.authRedirectUrl;
  }

  Future<void> _resendConfirmation() async {
    final email = _pendingConfirmationEmail ?? _emailController.text.trim();
    if (!email.contains('@')) {
      setState(
        () => _error =
            'Qué pasó: falta el email para reenviar la confirmación.\nQué hacer: escribe el correo que usaste al registrarte.',
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
      _message = null;
    });
    try {
      await Supabase.instance.client.auth.resend(
        type: OtpType.signup,
        email: email,
        emailRedirectTo: _redirectUrl,
      );
      setState(() {
        _pendingConfirmationEmail = email;
        _message =
            'Solicitamos un nuevo correo. Revisa spam/promociones y espera 1-2 minutos.';
      });
    } on AuthException catch (error) {
      setState(() => _error = _friendlyAuthError(error));
    } catch (_) {
      setState(
        () => _error =
            'Qué pasó: no se pudo reenviar el correo.\nQué hacer: revisa tu conexión a internet e intenta nuevamente.',
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  bool _isEmailNotConfirmed(AuthException error) {
    final lower = _normalizedAuthError(error);
    return lower.contains('email not confirmed') ||
        lower.contains('email_not_confirmed') ||
        lower.contains('not_confirmed');
  }

  String _normalizedAuthError(AuthException error) {
    return '${error.message} ${error.code ?? ''} ${error.statusCode ?? ''}'
        .toLowerCase();
  }

  String _friendlyAuthError(AuthException error) {
    final lower = _normalizedAuthError(error);
    if (lower.contains('invalid login') ||
        lower.contains('invalid credentials') ||
        lower.contains('invalid_grant')) {
      return 'Qué pasó: el email o la contraseña no coinciden.\nQué hacer: revisa que el correo y la contraseña estén escritos correctamente.';
    }
    if (_isEmailNotConfirmed(error)) {
      return 'Qué pasó: tu cuenta existe, pero todavía falta confirmar tu correo.\nQué hacer: abre el correo de confirmación. Si no llegó, toca Reenviar confirmación y revisa spam/promociones.';
    }
    if (lower.contains('rate limit') ||
        lower.contains('too many') ||
        lower.contains('over_email_send_rate_limit') ||
        lower.contains('over_request_rate_limit')) {
      return 'Qué pasó: se hicieron demasiados intentos en poco tiempo.\nQué hacer: espera unos minutos antes de volver a intentar o reenviar el correo.';
    }
    if (lower.contains('already registered') ||
        lower.contains('already exists') ||
        lower.contains('user_already_exists')) {
      return 'Qué pasó: este email ya está registrado.\nQué hacer: entra con tu contraseña o usa Reenviar confirmación si aún no confirmaste tu correo.';
    }
    if (lower.contains('duplicate') || lower.contains('dni')) {
      return 'Qué pasó: ese DNI ya está registrado o no cumple el formato requerido.\nQué hacer: verifica el número o ingresa con la cuenta asociada a ese DNI.';
    }
    if (lower.contains('weak_password') || lower.contains('weak password')) {
      return 'Qué pasó: la contraseña no cumple los requisitos de seguridad.\nQué hacer: usa una contraseña más larga y combina letras, números o símbolos.';
    }
    if (lower.contains('signup_disabled') ||
        lower.contains('signup disabled')) {
      return 'Qué pasó: el registro de nuevas cuentas está desactivado.\nQué hacer: avísanos para habilitarlo en Supabase.';
    }
    if (lower.contains('otp_expired') ||
        lower.contains('expired') ||
        lower.contains('invalid token')) {
      return 'Qué pasó: el enlace o código de confirmación venció o ya no es válido.\nQué hacer: toca Reenviar confirmación y usa el correo más reciente.';
    }
    if (lower.contains('database') || lower.contains('saving new user')) {
      return 'Qué pasó: la cuenta se creó en Auth, pero falló guardar tu perfil.\nQué hacer: intenta nuevamente. Si se repite, avísanos para revisar la base de datos.';
    }
    if (lower.contains('network') ||
        lower.contains('fetch') ||
        lower.contains('timeout')) {
      return 'Qué pasó: no se pudo conectar con Supabase.\nQué hacer: revisa tu internet y vuelve a intentar.';
    }
    if (lower.contains('500') || lower.contains('503')) {
      return 'Qué pasó: Supabase respondió con un problema temporal del servicio.\nQué hacer: espera un momento y vuelve a intentar.';
    }
    return 'Qué pasó: Supabase no pudo autenticar la solicitud.\nQué hacer: revisa tus datos e intenta nuevamente. Detalle: ${error.message}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(KpSpace.x3),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                padding: const EdgeInsets.all(KpSpace.x3),
                decoration: kpSurface(elevated: true, radius: KpRadius.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: KpColors.primaryContainer,
                        borderRadius: BorderRadius.circular(KpRadius.lg),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: KpColors.primary,
                      ),
                    ),
                    const SizedBox(height: KpSpace.x3),
                    Text(
                      _isRegister ? 'Crea tu cuenta' : 'Bienvenido',
                      style: KpText.title,
                    ),
                    const SizedBox(height: KpSpace.x1),
                    Text(
                      _isRegister
                          ? 'Regístrate con DNI, email y contraseña. Tendrás que confirmar tu correo.'
                          : 'Ingresa para registrar y consultar tus gastos.',
                      style: KpText.secondary,
                    ),
                    const SizedBox(height: KpSpace.x3),
                    if (_isRegister) ...[
                      TextField(
                        controller: _dniController,
                        keyboardType: TextInputType.number,
                        maxLength: 8,
                        decoration: const InputDecoration(
                          labelText: 'DNI',
                          counterText: '',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                      ),
                      const SizedBox(height: KpSpace.x2),
                    ],
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.mail_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: KpSpace.x2),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      autofillHints: const [AutofillHints.password],
                      decoration: const InputDecoration(
                        labelText: 'Contraseña',
                        prefixIcon: Icon(Icons.lock_outline_rounded),
                      ),
                      onSubmitted: (_) => _submit(),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: KpSpace.x2),
                      _Notice(text: _error!, color: KpColors.danger),
                    ],
                    if (_message != null) ...[
                      const SizedBox(height: KpSpace.x2),
                      _Notice(text: _message!, color: KpColors.success),
                    ],
                    if (!_isRegister) ...[
                      const SizedBox(height: KpSpace.x1),
                      OutlinedButton.icon(
                        onPressed: _isLoading ? null : _resendConfirmation,
                        icon: const Icon(Icons.mark_email_unread_outlined),
                        label: const Text('Reenviar confirmación'),
                      ),
                    ],
                    const SizedBox(height: KpSpace.x3),
                    FilledButton.icon(
                      onPressed: _isLoading ? null : _submit,
                      icon: _isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              _isRegister
                                  ? Icons.person_add_alt_1_rounded
                                  : Icons.login_rounded,
                            ),
                      label: Text(_isRegister ? 'Crear cuenta' : 'Ingresar'),
                    ),
                    const SizedBox(height: KpSpace.x1),
                    TextButton(
                      onPressed: _isLoading
                          ? null
                          : () {
                              setState(() {
                                _isRegister = !_isRegister;
                                _error = null;
                                _message = null;
                              });
                            },
                      child: Text(
                        _isRegister
                            ? 'Ya tengo cuenta'
                            : 'Crear cuenta con DNI',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(KpSpace.x2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(KpRadius.md),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}
