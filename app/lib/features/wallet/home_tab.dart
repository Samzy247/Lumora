import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/soft.dart';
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

  void _openFund() =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FundWalletScreen()));

  @override
  Widget build(BuildContext context) {
    final api = Api.instance;
    final p = context.c;
    return RefreshIndicator(
      onRefresh: () async => setState(() {}),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          Row(
            children: [
              const LumoraLogo(height: 40),
              const Spacer(),
              _roundButton(Icons.notifications_none, () => _soon('Notifications')),
              const SizedBox(width: 14),
              _roundButton(Icons.person_outline, () {}),
            ],
          ),
          const SizedBox(height: 26),
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: api.userStream(),
            builder: (context, snap) {
              final name = ((snap.data?.data()?['fullName'] as String?) ?? '').split(' ').first;
              return Text('$_greeting${name.isEmpty ? '' : ', $name'}',
                  style: Theme.of(context).textTheme.headlineMedium);
            },
          ),
          const SizedBox(height: 2),
          Text('Your balance is ready', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 20),
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: api.walletStream(),
            builder: (context, snap) {
              final wallet = snap.data?.data();
              final kobo = (wallet?['balanceKobo'] ?? 0) as num;
              final account = wallet?['account'] as Map<String, dynamic>?;
              return Column(
                children: [
                  _balanceCard(kobo, account),
                  if (account == null && snap.hasData) ...[
                    const SizedBox(height: 20),
                    _setupBanner(),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _action(Icons.add_card, 'Fund', _openFund),
              _action(Icons.north_east, 'Send', () => _soon('Transfers')),
              _action(Icons.phone_android, 'Airtime', () => _soon('Airtime and data')),
              _action(Icons.receipt_long, 'Bills', () => _soon('Bill payments')),
            ],
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              Text('Recent activity', style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              TextButton(
                onPressed: widget.onSeeAll,
                child: const Text('See all', style: TextStyle(color: LumoraColors.primary, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: api.transactionsStream(limit: 5),
            builder: (context, snap) {
              if (snap.hasError) {
                return Text('Could not load activity.', style: Theme.of(context).textTheme.bodySmall);
              }
              final docs = snap.data?.docs ?? [];
              if (docs.isEmpty) {
                return SoftBox(
                  inset: true,
                  padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
                  child: Center(
                    child: Text('No transactions yet.\nFund your wallet to get started.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: p.muted, height: 1.4)),
                  ),
                );
              }
              return Column(children: [for (final d in docs) TransactionTile(data: d.data())]);
            },
          ),
        ],
      ),
    );
  }

  Widget _roundButton(IconData icon, VoidCallback onTap) => SizedBox(
        height: 48,
        width: 48,
        child: SoftPressable(
          circle: true,
          depth: 5,
          onTap: onTap,
          child: Center(child: Icon(icon, color: context.c.brand, size: 22)),
        ),
      );

  Widget _orb(double size, double opacity) => Container(
        height: size,
        width: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(opacity)),
      );

  Widget _balanceCard(num kobo, Map<String, dynamic>? account) => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2BCBA0), Color(0xFF108060), Color(0xFF0A5C2E)],
            stops: [0, 0.6, 1],
          ),
          border: Border.all(color: Colors.white.withOpacity(0.22)),
          boxShadow: [
            BoxShadow(color: LumoraColors.primary.withOpacity(0.45), blurRadius: 32, offset: const Offset(0, 16)),
            BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 6, offset: const Offset(0, 3)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Stack(
            children: [
              Positioned(right: -46, top: -56, child: _orb(180, 0.10)),
              Positioned(left: -36, bottom: -70, child: _orb(160, 0.08)),
              Positioned(right: 60, bottom: 30, child: _orb(46, 0.07)),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('Total balance',
                            style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w500)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('NGN', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(_hidden ? '₦ ••••••' : formatKobo(kobo),
                                style: const TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  shadows: [Shadow(color: Color(0x55000000), offset: Offset(0, 3), blurRadius: 6)],
                                )),
                          ),
                        ),
                        IconButton(
                          onPressed: () => setState(() => _hidden = !_hidden),
                          icon: Icon(_hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              color: Colors.white70),
                        ),
                      ],
                    ),
                    if (account != null) ...[
                      const SizedBox(height: 16),
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: account['accountNumber'] ?? ''));
                          showMessage(context, 'Account number copied.');
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.16),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.account_balance, size: 16, color: Colors.white70),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text('${account['bankName'] ?? ''}  ·  ${account['accountNumber'] ?? ''}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                              ),
                              const Icon(Icons.copy, size: 16, color: Colors.white70),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  Widget _setupBanner() => SoftPressable(
        radius: 22,
        depth: 6,
        padding: const EdgeInsets.all(14),
        onTap: _openFund,
        child: Row(
          children: [
            SoftBox(
              circle: true,
              inset: true,
              padding: const EdgeInsets.all(11),
              child: const Icon(Icons.account_balance, color: LumoraColors.primary, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text('Get your account number to start receiving money',
                  style: TextStyle(fontWeight: FontWeight.w600, color: context.c.text)),
            ),
            Icon(Icons.chevron_right, color: context.c.brand),
          ],
        ),
      );

  Widget _action(IconData icon, String label, VoidCallback onTap) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: SoftPressable(
            radius: 22,
            depth: 6,
            padding: const EdgeInsets.symmetric(vertical: 14),
            onTap: onTap,
            child: Column(
              children: [
                SoftBox(
                  circle: true,
                  inset: true,
                  padding: const EdgeInsets.all(12),
                  child: Icon(icon, color: LumoraColors.primary, size: 22),
                ),
                const SizedBox(height: 10),
                Text(label,
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: context.c.text,
                        shadows: embossShadows(context.c, strength: 0.7))),
              ],
            ),
          ),
        ),
      );
}
