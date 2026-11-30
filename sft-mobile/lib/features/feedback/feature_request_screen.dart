import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/live_data_provider.dart';
import '../../data/sft_api.dart';
import '../../widgets/common.dart';
import '../../core/l10n.dart';

class FeatureRequestScreen extends ConsumerStatefulWidget {
  const FeatureRequestScreen({super.key});

  @override
  ConsumerState<FeatureRequestScreen> createState() =>
      _FeatureRequestScreenState();
}

class _FeatureRequestScreenState extends ConsumerState<FeatureRequestScreen> {
  static const _maxDescription = 3000;

  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _title = TextEditingController();
  final _description = TextEditingController();
  bool _consent = false;
  bool _sending = false;

  @override
  void dispose() {
    _email.dispose();
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _sending = true);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      await ref
          .read(sftApiProvider)
          .submitSuggestion(
            submitter: _email.text.trim(),
            title: _title.text.trim(),
            description: _description.text.trim(),
            network: ref.read(networkProvider),
          );
      messenger.showSnackBar(SnackBar(content: Text(l10n.requestSent)));
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(describeError(context, e))),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  InputDecoration _field(String hint) => InputDecoration(
    hintText: hint,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: context.colors.outline),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: context.colors.outline),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.teal),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final hasEmail = _email.text.trim().isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
            children: [
              ScreenHeader(
                eyebrow: context.l10n.feedbackCaps,
                title: context.l10n.requestFeatureTitle,
                showBack: true,
              ),
              const SizedBox(height: 10),
              Text(
                context.l10n.requestFeatureIntro,
                style: AppText.body(
                  14,
                  color: context.colors.textSoft,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 22),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: _field(context.l10n.emailOptional),
                onChanged: (_) => setState(() {}),
                validator: (v) {
                  final value = v?.trim() ?? '';
                  if (value.isEmpty) return null;
                  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)
                      ? null
                      : context.l10n.emailInvalid;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _title,
                textCapitalization: TextCapitalization.sentences,
                decoration: _field(context.l10n.featureTitleHint),
                validator: (v) => (v?.trim().isEmpty ?? true)
                    ? context.l10n.featureTitleRequired
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _description,
                minLines: 8,
                maxLines: 14,
                maxLength: _maxDescription,
                textCapitalization: TextCapitalization.sentences,
                decoration: _field(context.l10n.featureDescriptionHint),
                validator: (v) => (v?.trim().length ?? 0) < 10
                    ? context.l10n.featureDescriptionShort
                    : null,
              ),
              if (hasEmail)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: AppColors.teal,
                  value: _consent,
                  onChanged: (v) => setState(() => _consent = v ?? false),
                  title: Text(
                    context.l10n.contactConsent,
                    style: AppText.body(13, color: context.colors.textSoft),
                  ),
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _sending || (hasEmail && !_consent) ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.coral,
                  foregroundColor: AppColors.onAccent,
                  disabledBackgroundColor: context.colors.surfaceRaised,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: AppText.body(15, weight: FontWeight.w700),
                ),
                child: Text(
                  _sending ? context.l10n.sending : context.l10n.submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
