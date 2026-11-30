import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/constants/app_config.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/big_button.dart';
import '../providers/session_provider.dart';

/// Sign-in: server address (only while the default is the placeholder), login and password.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _server = TextEditingController(text: _initialServer());
  final _login = TextEditingController(text: kDebugMode ? AppConfig.debugLogin : '');
  final _password = TextEditingController(text: kDebugMode ? AppConfig.debugPassword : '');
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  String _initialServer() {
    final saved = ref.read(sessionStoreProvider).savedServerUrl;
    return saved.isNotEmpty ? saved : '';
  }

  @override
  void dispose() {
    _server.dispose();
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  String _message(AppLocalizations l10n, ApiException e) {
    if (e.isNetwork) return l10n.loginNetworkError;
    if (e.isTimeout) return l10n.loginTimeout;
    if (e.code == 'not_technician' || e.isForbidden) return l10n.loginNotTechnician;
    if (e.isUnauthorized || e.code == 'invalid_credentials') return l10n.loginInvalid;
    if (e.isNotFound) return l10n.loginServerNotFound;
    return e.message.isEmpty ? l10n.somethingWentWrong : e.message;
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final url = AppConfig.isPlaceholderSite ? _normalise(_server.text) : AppConfig.siteUrl;
    try {
      await ref.read(sessionProvider.notifier).login(serverUrl: url, login: _login.text, password: _password.text);
    } on LoginFailure catch (f) {
      if (mounted) setState(() => _error = _message(l10n, f.error));
    } catch (_) {
      if (mounted) setState(() => _error = l10n.somethingWentWrong);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static String _normalise(String raw) {
    var v = raw.trim();
    if (v.isNotEmpty && !v.startsWith('http://') && !v.startsWith('https://')) v = 'https://$v';
    return AppConfig.normalizeUrl(v);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final session = ref.watch(sessionProvider);
    final needServer = AppConfig.isPlaceholderSite;
    final localeCode = ref.watch(localeSettingProvider);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton.icon(
                      onPressed: () => ref.read(localeSettingProvider.notifier).setLanguage(ref.read(localeProvider).languageCode == 'ar' ? 'en' : 'ar'),
                      icon: const Icon(Icons.language),
                      label: Text(ref.watch(localeProvider).languageCode == 'ar' ? 'English' : 'العربية'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(26),
                      child: Image.asset('assets/branding/icon.png', width: 96, height: 96, errorBuilder: (_, _, _) => Icon(Icons.build_circle_outlined, size: 72, color: theme.colorScheme.primary)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(l10n.appName, textAlign: TextAlign.center, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(l10n.loginSubtitle, textAlign: TextAlign.center, style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 28),
                  if (session.expired)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: theme.colorScheme.tertiaryContainer, borderRadius: BorderRadius.circular(12)),
                      child: Row(children: [
                        Icon(Icons.info_outline, color: theme.colorScheme.onTertiaryContainer),
                        const SizedBox(width: 10),
                        Expanded(child: Text(l10n.sessionExpiredNotice, style: TextStyle(color: theme.colorScheme.onTertiaryContainer))),
                      ]),
                    ),
                  if (needServer) ...[
                    TextFormField(
                      controller: _server,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(labelText: l10n.serverAddress, hintText: 'https://odoo.example.com', prefixIcon: const Icon(Icons.dns_outlined)),
                      validator: (v) {
                        final uri = Uri.tryParse(_normalise(v ?? ''));
                        return uri == null || uri.host.isEmpty ? l10n.serverAddressInvalid : null;
                      },
                    ),
                    const SizedBox(height: 14),
                  ],
                  TextFormField(
                    controller: _login,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.username],
                    decoration: InputDecoration(labelText: l10n.loginField, prefixIcon: const Icon(Icons.person_outline)),
                    validator: (v) => (v ?? '').trim().isEmpty ? l10n.required : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _password,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    onFieldSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: l10n.password,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined), onPressed: () => setState(() => _obscure = !_obscure)),
                    ),
                    validator: (v) => (v ?? '').isEmpty ? l10n.required : null,
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: theme.colorScheme.errorContainer, borderRadius: BorderRadius.circular(12)),
                        child: Row(children: [
                          Icon(Icons.error_outline, color: theme.colorScheme.onErrorContainer),
                          const SizedBox(width: 10),
                          Expanded(child: Text(_error!, style: TextStyle(color: theme.colorScheme.onErrorContainer, fontWeight: FontWeight.w600))),
                        ]),
                      ),
                    ),
                  const SizedBox(height: 24),
                  BigButton(label: l10n.signIn, icon: Icons.login, busy: _busy, onPressed: _submit),
                  if (localeCode.isEmpty) const SizedBox.shrink(),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
