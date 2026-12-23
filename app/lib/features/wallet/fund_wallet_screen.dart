import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/soft.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../services/api.dart';

class FundWalletScreen extends StatefulWidget {
  const FundWalletScreen({super.key});
  @override
  State<FundWalletScreen> createState() => _FundWalletScreenState();
}

class _FundWalletScreenState extends State<FundWalletScreen> {
  final _idController = TextEditingController();
  bool _useBvn = true;
  bool _loading = false;

  Future<void> _generate() async {
    final id = _idController.text.trim();
    if (!RegExp(r'^\d{11}$').hasMatch(id)) {
      showMessage(context, 'Enter your 11-digit ${_useBvn ? 'BVN' : 'NIN'}.', error: true);
      return;
    }
    setState(() => _loading = true);
    try {
      await Api.instance.createReservedAccount(bvn: _useBvn ? id : null, nin: _useBvn ? null : id);
      if (mounted) showMessage(context, 'Your account number is ready.');
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Fund wallet', style: Theme.of(context).textTheme.titleMedium),
      ),
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: Api.instance.walletStream(),
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final account = snap.data!.data()?['account'] as Map<String, dynamic>?;
            return ListView(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
              children: [account == null ? _setupForm(context) : _accountCard(context, account)],
            );
          },
        ),
      ),
    );
  }

  Widget _setupForm(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Get your account number', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 10),
          Text(
            'Nigerian banks require your BVN or NIN to open a funding account in your name. '
            'It is sent securely for verification and is not stored in the app.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.45),
          ),
          const SizedBox(height: 26),
          SoftBox(
            radius: 24,
            depth: 7,
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: true, label: Text('BVN')),
                      ButtonSegment(value: false, label: Text('NIN')),
                    ],
                    selected: {_useBvn},
                    onSelectionChanged: (s) => setState(() {
                      _useBvn = s.first;
                      _idController.clear();
                    }),
                  ),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _idController,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  maxLength: 11,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: _useBvn ? 'BVN (11 digits)' : 'NIN (11 digits)',
                    counterText: '',
                    prefixIcon: const Icon(Icons.badge_outlined),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          LoadingButton(label: 'Generate account number', loading: _loading, onPressed: _generate),
        ],
      );

  Widget _accountCard(BuildContext context, Map<String, dynamic> a) {
    final p = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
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
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: Stack(
              children: [
                Positioned(
                  right: -40,
                  top: -50,
                  child: Container(
                    height: 170,
                    width: 170,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.10)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a['bankName'] ?? '',
                          style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(a['accountNumber'] ?? '',
                                  style: const TextStyle(
                                    fontSize: 34,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 3,
                                    color: Colors.white,
                                    shadows: [Shadow(color: Color(0x55000000), offset: Offset(0, 3), blurRadius: 6)],
                                  )),
                            ),
                          ),
                          InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () {
                              Clipboard.setData(ClipboardData(text: a['accountNumber'] ?? ''));
                              showMessage(context, 'Account number copied.');
                            },
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.2)),
                              child: const Icon(Icons.copy, color: Colors.white, size: 20),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text((a['accountName'] ?? '').toString().toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 26),
        SoftBox(
          inset: true,
          radius: 20,
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.bolt, color: LumoraColors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Send money from any bank app to this account. Your wallet is credited automatically within seconds.',
                  style: TextStyle(color: p.muted, height: 1.45),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
