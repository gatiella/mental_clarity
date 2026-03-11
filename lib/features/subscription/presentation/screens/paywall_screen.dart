import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mental_clarity_dashboard/core/services/subscription_service.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/subscription_provider.dart';

/// Set to false before releasing to production
const bool kDevBypassEnabled = false;

class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  final _emailController = TextEditingController();
  final _codeController  = TextEditingController();
  bool _isYearly = false;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subState = ref.watch(subscriptionProvider);
    final notifier  = ref.read(subscriptionProvider.notifier);

    // Auto-close when Pro activates
    ref.listen(subscriptionProvider, (prev, next) {
      if (!(prev?.isPro ?? false) && next.isPro && context.mounted) {
        _showSuccessAndPop();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Upgrade to Pro'),
        actions: [
          TextButton(
            onPressed: subState.isLoading ? null : () => notifier.restore(),
            child: const Text('Restore'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // ── Header ────────────────────────────────────────────────────────
          Icon(Icons.workspace_premium_rounded,
              size: 80, color: AppTheme.analyticsColor),
          const SizedBox(height: 16),
          Text(
            'Unlock Full Insights',
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Pay via PayPal · No account or credit card needed',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),

          // ── Dev bypass (remove before release) ────────────────────────────
          if (kDevBypassEnabled)
            _DevBypassBanner(isPro: subState.isPro),

          const SizedBox(height: 16),

          // ── Benefits ──────────────────────────────────────────────────────
          ..._benefits.map((b) => _BenefitTile(
                icon: b['icon'] as IconData,
                text: b['text'] as String,
              )),
          const SizedBox(height: 32),

          // ── Plan toggle ───────────────────────────────────────────────────
          _PlanToggle(
            isYearly: _isYearly,
            onChanged: (v) => setState(() => _isYearly = v),
          ),
          const SizedBox(height: 24),

          // ── Step 1 — Pay ──────────────────────────────────────────────────
          _StepCard(
            step: '1',
            title: 'Pay via PayPal',
            child: Column(
              children: [
                Text(
                  _isYearly
                      ? 'Send \$29.99 to our PayPal — save over 35% vs monthly!'
                      : 'Send \$3.99/month to our PayPal.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => _launchPayPal(),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: Text(_isYearly
                      ? 'Pay \$29.99/year via PayPal'
                      : 'Pay \$3.99/month via PayPal'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF003087), // PayPal blue
                    minimumSize: const Size(double.infinity, 48),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Include your email address in the PayPal note so we can send your code.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Step 2 — Enter code ───────────────────────────────────────────
          _StepCard(
            step: '2',
            title: 'Enter your license code',
            child: Column(
              children: [
                Text(
                  'After payment, you\'ll receive a code via email within a few hours.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'PayPal email address',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _codeController,
                  decoration: InputDecoration(
                    labelText: 'License code (e.g. ABCD-1234-MCD1)',
                    prefixIcon: const Icon(Icons.vpn_key_outlined),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.content_paste_rounded),
                      tooltip: 'Paste',
                      onPressed: () async {
                        final data = await Clipboard.getData('text/plain');
                        if (data?.text != null) {
                          _codeController.text = data!.text!.trim();
                        }
                      },
                    ),
                  ),
                  textCapitalization: TextCapitalization.characters,
                  autocorrect: false,
                ),
                const SizedBox(height: 16),

                // Error message
                if (subState.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      subState.errorMessage!,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error),
                      textAlign: TextAlign.center,
                    ),
                  ),

                FilledButton(
                  onPressed: subState.isLoading
                      ? null
                      : () => notifier.activate(
                            _emailController.text,
                            _codeController.text,
                          ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.analyticsColor,
                    minimumSize: const Size(double.infinity, 48),
                  ),
                  child: subState.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Activate Pro',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── Fine print ────────────────────────────────────────────────────
          Text(
            'Your license is stored on this device. Keep your code safe in case you reinstall the app.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _launchPayPal() async {
    final url = _isYearly
        ? LicenseConstants.paypalYearlyUrl
        : LicenseConstants.paypalMonthlyUrl;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open PayPal. Visit: $url')),
      );
    }
  }

  void _showSuccessAndPop() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        icon: Icon(Icons.check_circle_rounded,
            color: AppTheme.analyticsColor, size: 48),
        title: const Text('Pro Activated! 🎉'),
        content: const Text(
            'Welcome to Pro! All insights and features are now unlocked.'),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.pop();
            },
            child: const Text('Get Started'),
          ),
        ],
      ),
    );
  }

  static const _benefits = [
    {'icon': Icons.insights_rounded,      'text': 'Unlock all AI-powered insights'},
    {'icon': Icons.analytics_rounded,     'text': 'Detailed correlation breakdowns'},
    {'icon': Icons.cloud_sync_rounded,    'text': 'Cloud backup & sync'},
    {'icon': Icons.support_agent_rounded, 'text': 'Priority support'},
  ];
}

// ─── Step Card ───────────────────────────────────────────────────────────────

class _StepCard extends StatelessWidget {
  final String step;
  final String title;
  final Widget child;
  const _StepCard({required this.step, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: AppTheme.analyticsColor,
                  child: Text(step,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 12)),
                ),
                const SizedBox(width: 10),
                Text(title,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

// ─── Plan Toggle ─────────────────────────────────────────────────────────────

class _PlanToggle extends StatelessWidget {
  final bool isYearly;
  final ValueChanged<bool> onChanged;
  const _PlanToggle({required this.isYearly, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _PlanChip(
          label: 'Monthly',
          sublabel: '\$3.99/mo',
          selected: !isYearly,
          onTap: () => onChanged(false),
        ),
        const SizedBox(width: 12),
        _PlanChip(
          label: 'Yearly',
          sublabel: '\$29.99/yr',
          badge: 'Save 35%',
          selected: isYearly,
          onTap: () => onChanged(true),
        ),
      ],
    );
  }
}

class _PlanChip extends StatelessWidget {
  final String label;
  final String sublabel;
  final String? badge;
  final bool selected;
  final VoidCallback onTap;
  const _PlanChip({
    required this.label,
    required this.sublabel,
    this.badge,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected
                ? AppTheme.analyticsColor.withOpacity(0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? AppTheme.analyticsColor
                  : Theme.of(context).colorScheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(label,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: selected ? AppTheme.analyticsColor : null,
                          )),
                  if (badge != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.focusColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(badge!,
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(
                                color: AppTheme.focusColor,
                                fontWeight: FontWeight.w700,
                              )),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(sublabel,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      )),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Dev Bypass Banner ────────────────────────────────────────────────────────

class _DevBypassBanner extends ConsumerWidget {
  final bool isPro;
  const _DevBypassBanner({required this.isPro});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.amber, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row
          Row(
            children: [
              const Icon(Icons.developer_mode, color: Colors.amber, size: 16),
              const SizedBox(width: 6),
              const Text(
                'DEV MODE',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Colors.amber,
                    fontSize: 12,
                    letterSpacing: 1),
              ),
              const Spacer(),
              // Current status chip
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isPro
                      ? Colors.green.withOpacity(0.15)
                      : Colors.grey.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isPro
                          ? Icons.workspace_premium_rounded
                          : Icons.person_outline_rounded,
                      size: 12,
                      color: isPro ? Colors.green : Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isPro ? 'Pro Active' : 'Free User',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isPro ? Colors.green : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Simulate different account states. Remove before publishing.',
            style: TextStyle(fontSize: 11),
          ),
          const SizedBox(height: 10),
          // Toggle buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isPro
                      ? () async {
                          await SubscriptionService.instance.devLock();
                          ref.invalidate(subscriptionProvider);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('🔒 Switched to Free user view'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        }
                      : null,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey,
                    side: BorderSide(
                        color: isPro ? Colors.grey : Colors.grey.withOpacity(0.3)),
                  ),
                  icon: const Icon(Icons.lock_rounded, size: 16),
                  label: const Text('Free',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: !isPro
                      ? () async {
                          await SubscriptionService.instance.devUnlock();
                          ref.invalidate(subscriptionProvider);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('⭐ Switched to Pro user view'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        }
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    disabledBackgroundColor: Colors.amber.withOpacity(0.3),
                  ),
                  icon: const Icon(Icons.workspace_premium_rounded, size: 16),
                  label: const Text('Pro',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Benefit Tile ────────────────────────────────────────────────────────────

class _BenefitTile extends StatelessWidget {
  final IconData icon;
  final String text;
  const _BenefitTile({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppTheme.analyticsColor.withOpacity(0.1),
            child: Icon(icon, size: 18, color: AppTheme.analyticsColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}