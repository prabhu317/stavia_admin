import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/alerts/screens/alerts_screen.dart';
import 'package:stavia_admin/auth/riverpod/auth_state.dart';
import 'package:stavia_admin/core/theme/app_colors.dart';
import 'package:stavia_admin/core/widgets/app_card.dart';
import 'package:stavia_admin/core/widgets/confirm_dialog.dart';
import 'package:stavia_admin/core/widgets/info_row.dart';
import 'package:stavia_admin/core/widgets/page_header.dart';
import 'package:stavia_admin/electricity/screens/electricity_screen.dart';
import 'package:stavia_admin/expenses/screens/expenses_screen.dart';
import 'package:stavia_admin/rooms/screens/rooms_screen.dart';
import 'package:stavia_admin/shell/sign_out.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final isConfirmed = await confirmAction(
      context,
      title: 'Log out?',
      message: 'You will need your email and password to log in again.',
      confirmLabel: 'Log out',
      isDestructive: true,
    );
    if (isConfirmed) {
      await signOut(ref);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        const PageHeader(
          title: 'More',
          subtitle: 'Rooms, electricity, expenses and alerts',
        ),
        const SizedBox(height: 16),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _SectionLink(
                icon: Icons.meeting_room_outlined,
                title: 'Rooms and tariffs',
                subtitle: 'Beds, occupancy and rent tariffs',
                screen: const RoomsScreen(),
              ),
              const Divider(height: 1),
              _SectionLink(
                icon: Icons.bolt_outlined,
                title: 'Electricity',
                subtitle: 'Room bills and resident shares',
                screen: const ElectricityScreen(),
              ),
              const Divider(height: 1),
              _SectionLink(
                icon: Icons.receipt_long_outlined,
                title: 'Expenses',
                subtitle: 'Spending and profit and loss',
                screen: const ExpensesScreen(),
              ),
              const Divider(height: 1),
              _SectionLink(
                icon: Icons.campaign_outlined,
                title: 'Alerts',
                subtitle: 'Send notices to residents',
                screen: const AlertsScreen(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        AppCard(
          child: Column(
            children: [
              InfoRow(label: 'Name', value: user?.name ?? ''),
              InfoRow(label: 'Email', value: user?.email ?? ''),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => _confirmSignOut(context, ref),
          icon: const Icon(Icons.logout, color: AppColors.red600),
          label: const Text(
            'Log out',
            style: TextStyle(color: AppColors.red600),
          ),
        ),
      ],
    );
  }
}

class _SectionLink extends StatelessWidget {
  const _SectionLink({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.screen,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget screen;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.forest100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 20, color: AppColors.forest700),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () =>
          Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => screen)),
    );
  }
}
