import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/error_view.dart';
import '../../widgets/decor.dart';
import '../about/about_screen.dart';
import '../../core/l10n.dart';
import 'thanks_view.dart';

const _productIds = {
  'support_light',
  'support_medium',
  'support_heavy',
  'support_super',
};

/// Support products from the store, cheapest first. Fails with a readable
/// message instead of spinning forever when the store isn't available.
final supportProductsProvider =
    FutureProvider.autoDispose<List<ProductDetails>>((ref) async {
      final iap = InAppPurchase.instance;
      // Both calls can hang without Google Play, so time out the whole lookup.
      return Future(() async {
        if (!await iap.isAvailable()) {
          throw LocalizedException((l) => l.storeUnavailable);
        }
        final response = await iap.queryProductDetails(_productIds);
        if (response.error != null) {
          throw LocalizedException((l) => l.storeUnavailable);
        }
        return response.productDetails
          ..sort((a, b) => a.rawPrice.compareTo(b.rawPrice));
      }).timeout(
        const Duration(seconds: 12),
        onTimeout: () => throw LocalizedException((l) => l.storeTimeout),
      );
    });

enum SupportStatus { idle, pending, thanked, failed }

/// Listens to the purchase stream for the whole app session, so purchases that
/// finish later (e.g. pending payments) are still completed with the store.
final purchasesProvider = NotifierProvider<PurchasesNotifier, SupportStatus>(
  PurchasesNotifier.new,
);

class PurchasesNotifier extends Notifier<SupportStatus> {
  StreamSubscription<List<PurchaseDetails>>? _sub;

  /// The product of the latest successful purchase, for the thank-you pass.
  String? lastProductId;

  @override
  SupportStatus build() {
    _sub = InAppPurchase.instance.purchaseStream.listen(
      _onPurchases,
      onError: (_) => state = SupportStatus.failed,
    );
    ref.onDispose(() => _sub?.cancel());
    return SupportStatus.idle;
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      if (p.status == PurchaseStatus.purchased) lastProductId = p.productID;
      state = switch (p.status) {
        PurchaseStatus.pending => SupportStatus.pending,
        PurchaseStatus.purchased ||
        PurchaseStatus.restored => SupportStatus.thanked,
        PurchaseStatus.error => SupportStatus.failed,
        PurchaseStatus.canceled => SupportStatus.idle,
      };
      if (p.pendingCompletePurchase) {
        await InAppPurchase.instance.completePurchase(p);
      }
    }
  }

  Future<void> buy(ProductDetails product) async {
    state = SupportStatus.pending;
    try {
      await InAppPurchase.instance.buyConsumable(
        purchaseParam: PurchaseParam(productDetails: product),
      );
    } catch (_) {
      state = SupportStatus.failed;
    }
  }

  void reset() => state = SupportStatus.idle;
}

class SupportScreen extends ConsumerWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(purchasesProvider);
    final products = ref.watch(supportProductsProvider);
    final top = MediaQuery.paddingOf(context).top;

    ref.listen(purchasesProvider, (_, next) {
      if (next == SupportStatus.failed) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.paymentFailed)));
        ref.read(purchasesProvider.notifier).reset();
      }
    });

    if (status == SupportStatus.thanked) {
      final id = ref.read(purchasesProvider.notifier).lastProductId;
      final product = products.value?.where((p) => p.id == id).firstOrNull;
      return Scaffold(
        body: ThanksView(
          item: product?.title.replaceAll(RegExp(r'\s*\(.*\)$'), ''),
          price: product?.price,
          onDone: () {
            ref.read(purchasesProvider.notifier).reset();
            Navigator.of(context).maybePop();
          },
        ),
      );
    }

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: 220 + top,
            child: DottedBackdrop(
              child: Stack(
                children: [
                  Positioned(
                    left: 16,
                    top: top + 8,
                    child: const BackCircleButton(onBackdrop: true),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 22,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.tipJarCaps,
                          style: AppText.eyebrow(
                            color: context.colors.tealBright,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          status == SupportStatus.thanked
                              ? context.l10n.thankYouCaptain
                              : context.l10n.supportTitle,
                          style: AppText.display(36),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  status == SupportStatus.thanked
                      ? context.l10n.supportThanksBody
                      : context.l10n.supportIntro,
                  style: AppText.body(
                    15,
                    color: context.colors.textSoft,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),
                if (status == SupportStatus.thanked)
                  OutlinedButton(
                    onPressed: () =>
                        ref.read(purchasesProvider.notifier).reset(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: context.colors.text,
                      side: BorderSide(color: context.colors.outline),
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: Text(context.l10n.done),
                  )
                else
                  switch (products) {
                    AsyncData(:final value) when value.isEmpty => StateMessage(
                      message: context.l10n.noSupportOptions,
                    ),
                    AsyncData(:final value) => Column(
                      children: [
                        for (final p in value)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _ProductTicket(
                              product: p,
                              busy: status == SupportStatus.pending,
                            ),
                          ),
                      ],
                    ),
                    AsyncError(:final error) => ErrorPanel(
                      error: error,
                      onRetry: () => ref.invalidate(supportProductsProvider),
                    ),
                    _ => const Padding(
                      padding: EdgeInsets.all(24),
                      child: Loading(),
                    ),
                  },
                const SizedBox(height: 18),
                Text(
                  context.l10n.paymentsByGoogle,
                  style: AppText.body(
                    12,
                    color: context.colors.textMuted,
                    height: 1.4,
                  ),
                ),
                TextButton(
                  onPressed: () => openLink(
                    context,
                    'https://support.google.com/googleplay/answer/2479637',
                  ),
                  style: TextButton.styleFrom(
                    alignment: Alignment.centerLeft,
                    padding: EdgeInsets.zero,
                    foregroundColor: context.colors.tealBright,
                  ),
                  child: Text(context.l10n.refundPolicy),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductTicket extends ConsumerWidget {
  final ProductDetails product;
  final bool busy;

  const _ProductTicket({required this.product, required this.busy});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Material(
    color: context.colors.surface,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: busy
          ? null
          : () => ref.read(purchasesProvider.notifier).buy(product),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Icon(Icons.coffee_outlined, color: context.colors.coralInk),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    product.title.replaceAll(RegExp(r'\s*\(.*\)$'), ''),
                    style: AppText.body(16, weight: FontWeight.w600),
                  ),
                ),
                Text(product.price, style: AppText.display(26)),
              ],
            ),
          ),
          const TicketDivider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    product.description,
                    style: AppText.body(12, color: context.colors.textMuted),
                  ),
                ),
                if (busy)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
