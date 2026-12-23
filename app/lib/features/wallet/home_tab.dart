import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../services/api.dart';
import 'fund_wallet_screen.dart';
import 'transaction_tile.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key, required this.onSeeAll});
  final VoidCallback onSeeAll;
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  bool _hidden = false;

  String get _greeting {
    final h = DateTime.now().hour;
    return h < 12 ? 'Good morning' : (h < 17 ? 'Good afternoon' : 'Good evening');
  }

  void _soon(String what) => showMessage(context, '$what is coming in the next release.');

  @override
  Widget build(BuildContext context) {
    final api = Api.instance;
    return RefreshIndicator(
      onRefresh: () async => setState(() {}),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Row(
            children: [
              const LumoraLogo(height: 40),
              const Spacer(),
              _roundIcon(Icons.notifications_none, () => _soon('Notifications')),
              const SizedBox(width: 10),
              _roundIcon(Icons.person_outline, () {}),
            ],
          ),
          const SizedBox(height: 24),
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: api.userStream(),
            builder: (context, snap) {
              final name = ((snap.data?.data()?['fullName'] as String?) ?? '').split(' ').first;
              return Text('$_greeting${name.isEmpty ? '' : ', $name'}',
                  style: Theme.of(context).textTheme.headlineMedium);
            },
          ),
          Text('Your balance is ready', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: api.walletStream(),
            builder: (context, snap) {
              final wallet = snap.data?.data();
              final kobo = (wallet?['balanceKobo'] ?? 0) as num;
              final hasAccount = wallet?['account'] != null;
              return Column(
                children: [
                  _balanceCard(kobo),
                  const SizedBox(height: 16),
                  if (!hasAccount && snap.hasData) _setupBanner(),
                ],
              );
            },
          ),
          Row(
            children: [
              _action(Icons.add_card, 'Fund', () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FundWalletScreen()))),
              _action(Icons.north_east, 'Send', () => _soon('Transfers')),
              _action(Icons.phone_android, 'Airtime', () => _soon('Airtime and data')),
              _action(Icons.receipt_long, 'Bills', () => _soon('Bill payments')),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Text('Recent activity', style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              TextButton(
                onPressed: widget.onSeeAll,
                child: const Text('See all', style: TextStyle(color: LumoraColors.primary)),
              ),
            ],
          ),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: api.transactionsStream(limit: 5),
            builder: (context, snap) {
              if (snap.hasError) {
                return Text('Could not load activity.', style: Theme.of(context).textTheme.bodySmall);
              }
              final docs = snap.data?.docs ?? [];
              if (docs.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text('No transactions yet. Fund your wallet to get started.',
                      textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                );
              }
              return Column(children: [for (final d in docs) TransactionTile(data: d.data())]);
            },
          ),
        ],
      ),
    );
  }

  Widget _roundIcon(IconData icon, VoidCallback onTap) => InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          height: 44, width: 44,
          decoration: BoxDecoration(color: context.c.mintStrong, shape: BoxShape.circle),
          child: Icon(icon, color: LumoraColors.primary),
        ),
      );

  Widget _balanceCard(num kobo) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [context.c.surface, context.c.mintStrong],
          ),
          boxShadow: [BoxShadow(color: LumoraColors.primary.withOpacity(0.18), blurRadius: 24, offset: const Offset(0, 10))],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total balance', style: TextStyle(color: context.c.muted)),
                  const SizedBox(height: 6),
                  Text(_hidden ? '₦ ••••••' : formatKobo(kobo),
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: context.c.text)),
                ],
              ),
            ),
            IconButton(
              onPressed: () => setState(() => _hidden = !_hidden),
              icon: Icon(_hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: context.c.muted),
            ),
          ],
        ),
      );

  Widget _setupBanner() => InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FundWalletScreen())),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(color: context.c.mint, borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.c.mintStrong)),
          child: Row(
            children: [
              Icon(Icons.account_balance, color: context.c.brand),
              SizedBox(width: 12),
              Expanded(child: Text('Get your account number to start receiving money', style: TextStyle(fontWeight: FontWeight.w600))),
              Icon(Icons.chevron_right, color: context.c.brand),
            ],
          ),
        ),
      );

  Widget _action(IconData icon, String label, VoidCallback onTap) => Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: context.c.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: context.c.mintStrong),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: context.c.mintStrong,
                  child: Icon(icon, color: LumoraColors.primary),
                ),
                const SizedBox(height: 8),
                Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ),
      );
}
