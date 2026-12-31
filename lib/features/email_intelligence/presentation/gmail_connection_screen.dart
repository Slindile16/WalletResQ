import 'dart:convert';

import 'package:appwrite/appwrite.dart';
import 'package:appwrite/enums.dart' as enums;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/appwrite_providers.dart';

class GmailConnectionScreen extends ConsumerStatefulWidget {
  const GmailConnectionScreen({super.key});

  @override
  ConsumerState<GmailConnectionScreen> createState() =>
      _GmailConnectionScreenState();
}

class _GmailConnectionScreenState
    extends ConsumerState<GmailConnectionScreen> {
  static const _functionId = 'walletresq-gmail-oauth';

  bool _loading = false;
  bool _connected = false;
  String? _email;
  String? _message;

  Functions get _functions =>
      Functions(ref.read(appwriteClientProvider));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshStatus());
  }

  Map<String, dynamic> _decode(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Unexpected server response.');
    }
    return decoded;
  }

  Future<Map<String, dynamic>> _execute({
    required String path,
    required enums.ExecutionMethod method,
  }) async {
    final jwt = await Account(
      ref.read(appwriteClientProvider),
    ).createJWT();

    final execution = await _functions.createExecution(
      functionId: _functionId,
      path: path,
      method: method,
      xasync: false,
      headers: {
        'x-appwrite-user-jwt': jwt.jwt,
      },
    );

    if (execution.responseStatusCode < 200 ||
        execution.responseStatusCode >= 300) {
      final response = _decode(execution.responseBody);
      throw Exception(
        response['message'] as String? ??
            'The Gmail request could not be completed.',
      );
    }
    return _decode(execution.responseBody);
  }

  Future<void> _refreshStatus() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      final result = await _execute(
        path: '/oauth/status',
        method: enums.ExecutionMethod.gET,
      );
      if (!mounted) return;
      setState(() {
        _connected = result['connected'] == true;
        _email = result['email'] as String?;
        _message = _connected
            ? 'Gmail is connected. You can check again after returning from Google.'
            : 'No Gmail account is connected yet.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _message = 'Could not check Gmail connection. Please try again.';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _connect() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      final result = await _execute(
        path: '/oauth/start',
        method: enums.ExecutionMethod.pOST,
      );
      final url = result['authorizationUrl'] as String?;
      if (url == null) {
        throw const FormatException('Google authorization URL is missing.');
      }
      final launched = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        throw Exception('Could not open your browser.');
      }
      if (!mounted) return;
      setState(() {
        _message =
            'Complete Google sign-in in your browser, then return here and tap “I’ve finished”.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _message = 'Could not start Gmail connection. Check your internet and try again.';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _disconnect() async {
    if (_loading) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Disconnect Gmail?'),
        content: const Text(
          'WalletResQ will delete the saved encrypted Gmail refresh token. '
          'Your existing subscriptions will not be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep connected'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Disconnect'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      await _execute(
        path: '/oauth/disconnect',
        method: enums.ExecutionMethod.pOST,
      );
      if (!mounted) return;
      setState(() {
        _connected = false;
        _email = null;
        _message = 'Gmail has been disconnected.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _message = 'Could not disconnect Gmail. Please try again.';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Connect Gmail')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 20),
          Icon(
            Icons.mark_email_read_outlined,
            size: 64,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 20),
          Text(
            _connected ? 'Gmail connected' : 'Find subscriptions in your inbox',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Text(
            _connected
                ? _email ?? 'Your Gmail account is linked.'
                : 'Connect Gmail with read-only access so WalletResQ can identify billing emails. You stay in control of what gets added.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  _PrivacyPoint(
                    icon: Icons.lock_outline,
                    text: 'Gmail read-only permission. WalletResQ cannot send, edit or delete emails.',
                  ),
                  SizedBox(height: 14),
                  _PrivacyPoint(
                    icon: Icons.visibility_outlined,
                    text: 'You review subscription details before they are saved.',
                  ),
                  SizedBox(height: 14),
                  _PrivacyPoint(
                    icon: Icons.shield_outlined,
                    text: 'The refresh token is encrypted on the server and is never shown in the app.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (_connected)
            FilledButton.tonalIcon(
              onPressed: _loading ? null : _disconnect,
              icon: const Icon(Icons.link_off),
              label: const Text('Disconnect Gmail'),
            )
          else
            FilledButton.icon(
              onPressed: _loading ? null : _connect,
              icon: const Icon(Icons.mail_outline),
              label: const Text('Connect Gmail'),
            ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _loading ? null : _refreshStatus,
            icon: const Icon(Icons.refresh),
            label: Text(_connected ? 'Refresh connection' : 'I’ve finished — check connection'),
          ),
          if (_loading) ...[
            const SizedBox(height: 16),
            const Center(child: CircularProgressIndicator()),
          ],
          if (_message != null) ...[
            const SizedBox(height: 16),
            Text(
              _message!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }
}

class _PrivacyPoint extends StatelessWidget {
  const _PrivacyPoint({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ],
    );
  }
}
