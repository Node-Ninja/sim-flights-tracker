import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/common.dart';
import 'auth.dart';
import '../../core/l10n.dart';

/// Hosts the VATSIM OAuth pages and watches for the backend's completion
/// redirect.
class VatsimSignInScreen extends ConsumerStatefulWidget {
  final Uri authUri;

  const VatsimSignInScreen({super.key, required this.authUri});

  @override
  ConsumerState<VatsimSignInScreen> createState() => _VatsimSignInScreenState();
}

class _VatsimSignInScreenState extends ConsumerState<VatsimSignInScreen> {
  late final WebViewController _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            if (!request.url.startsWith(authCompletePrefix)) {
              return NavigationDecision.navigate;
            }
            _finish(Uri.parse(request.url));
            return NavigationDecision.prevent;
          },
          onPageStarted: (_) => setState(() => _loading = true),
          onPageFinished: (_) => setState(() => _loading = false),
        ),
      )
      ..loadRequest(widget.authUri);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.setBackgroundColor(context.colors.background);
  }

  Future<void> _finish(Uri uri) async {
    final authId = uri.queryParameters['state'];
    final ok = authId != null && uri.queryParameters['status'] == 'success';
    final messenger = ScaffoldMessenger.of(context);
    if (ok) {
      await ref.read(authIdProvider.notifier).complete(authId);
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(context.l10n.signInCancelled)),
      );
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.all(12),
              child: BackCircleButton(),
            ),
          ),
          if (_loading)
            const LinearProgressIndicator(color: AppColors.coral, minHeight: 2),
          Expanded(child: WebViewWidget(controller: _controller)),
        ],
      ),
    ),
  );
}
