import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../providers/auth_providers.dart';
import '../../../services/supabase_config.dart';
import '../../../services/sync_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/glass_route.dart';
import '../../../widgets/liquid_glass_container.dart';
import '../../auth/auth_landing_screen.dart';

/// Liquid-Glass Cloud Backup & Account card rendered in Hub and Profile.
class AccountSyncCard extends ConsumerWidget {
  const AccountSyncCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    // Ensure SyncService is mounted and listening whenever Hub/Profile renders.
    ref.watch(syncServiceProvider);
    final user = ref.watch(authUserProvider).valueOrNull;
    final syncState = ref.watch(syncStateProvider);

    if (user == null) {
      return LiquidGlassContainer(
        borderRadius: 24,
        blurSigma: 14,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: c.accentBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.accentBorder),
              ),
              child: Icon(
                Icons.cloud_outlined,
                color: c.accentInk,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cloud Backup',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: c.inkPrimary,
                    ),
                  ),
                  Text(
                    'Not signed in',
                    style: TextStyle(
                      fontSize: 12,
                      color: c.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            FilledButton.tonal(
              onPressed: () {
                Navigator.of(context).push(
                  glassRoute(const AuthLandingScreen(isModal: true)),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: c.accentBg,
                foregroundColor: c.accentInk,
                side: BorderSide(color: c.accentBorder),
                minimumSize: const Size(84, 38),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              child: const Text(
                'Sign In',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
              ),
            ),
          ],
        ),
      );
    }

    final email = user.email ?? 'Signed in';
    final initials = email.isNotEmpty ? email[0].toUpperCase() : 'U';
    final (statusDot, statusText) = switch (syncState.phase) {
      SyncPhase.syncing => (c.accentInk, 'Syncing…'),
      SyncPhase.synced => (c.successFg, 'Synced'),
      SyncPhase.pendingOffline => (
          c.warningFg,
          'Offline · Pending sync',
        ),
      SyncPhase.error => (c.dangerFg, 'Sync paused'),
      SyncPhase.idle => (c.successFg, 'Connected'),
    };

    return LiquidGlassContainer(
      borderRadius: 24,
      blurSigma: 14,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.accentBg,
                  border: Border.all(color: c.accentBorder),
                ),
                child: Text(
                  initials,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: c.accentInk,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: c.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: statusDot,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          statusText,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: statusDot,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              OutlinedButton(
                onPressed: syncState.phase == SyncPhase.syncing
                    ? null
                    : () async {
                        final messenger = ScaffoldMessenger.maybeOf(context);
                        final ok =
                            await ref.read(syncServiceProvider).syncNow();
                        if (ok) {
                          messenger?.showSnackBar(
                            const SnackBar(
                              content: Text('Cloud backup synced.'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 34),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  foregroundColor: c.inkPrimary,
                  side: BorderSide(color: c.cardBorder),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Sync now',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: c.divider),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () => showChangePasswordSheet(context),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Change Password',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.inkSecondary,
                  ),
                ),
              ),
              Row(
                children: [
                  TextButton(
                    onPressed: () => _handleSignOut(context, ref),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Sign Out',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.warningFg,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  TextButton(
                    onPressed: () => _handleDeleteAccount(context, ref, email),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Delete Account',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.dangerFg,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _handleSignOut(BuildContext context, WidgetRef ref) async {
    final syncService = ref.read(syncServiceProvider);
    final synced = await syncService.syncNow();
    if (!synced && await syncService.hasPendingLocalChanges()) {
      if (!context.mounted) return;
      final force = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Unsynced Changes'),
          content: const Text(
            'You appear to be offline with unsynced workouts on this device. '
            'Signing out now will clear local account data before it finishes uploading.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Stay Signed In'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Sign Out Anyway'),
            ),
          ],
        ),
      );
      if (force != true) return;
    }

    await syncService.clearLocalUserDataOnSignOut();
    await ref.read(continueOfflineProvider.notifier).setContinueOffline(false);
    await SupabaseConfig.clientOrNull?.auth.signOut();
    if (context.mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  Future<void> _handleDeleteAccount(
    BuildContext context,
    WidgetRef ref,
    String email,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account Permanently?'),
        content: Text(
          'This will permanently delete "$email" and all cloud-synced workouts, '
          'programs, and records. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete Account'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.maybeOf(context);
    final client = SupabaseConfig.clientOrNull;
    if (client == null) return;

    try {
      await client.rpc('delete_my_account');
      await ref.read(syncServiceProvider).clearLocalUserDataOnSignOut();
      await ref
          .read(continueOfflineProvider.notifier)
          .setContinueOffline(false);
      await client.auth.signOut(scope: SignOutScope.local);
      messenger?.showSnackBar(
        const SnackBar(content: Text('Account deleted.')),
      );
      if (context.mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).popUntil((r) => r.isFirst);
      }
    } catch (e) {
      messenger?.showSnackBar(
        SnackBar(content: Text('Could not delete account: $e')),
      );
    }
  }
}
