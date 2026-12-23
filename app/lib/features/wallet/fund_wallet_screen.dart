import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
      appBar: AppBar(title: const Text('Fund wallet')),
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: Api.instance.walletStream(),
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final account = snap.data!.data()?['account'] as Map<String, dynamic>?;
            return ListView(
              padding: const EdgeInsets.all(24),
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
          const SizedBox(height: 8),
          Text(
            'Nigerian banks require your BVN or NIN to open a funding account in your name. '
            'It is sent securely for verification and is not stored in the app.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 24),
          SegmentedButton<bool>(
            segments: const [ButtonSegment(value: true, label: Text('BVN')), ButtonSegment(value: false, label: Text('NIN'))],
            selected: {_useBvn},
            onSelectionChanged: (s) => setState(() {
              _useBvn = s.first;
              _idController.clear();
            }),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _idController,
            keyboardType: TextInputType.number,
            obscureText: true,
            maxLength: 11,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(labelText: _useBvn ? 'BVN (11 digits)' : 'NIN (11 digits)', counterText: ''),
          ),
          const SizedBox(height: 20),
          LoadingButton(label: 'Generate account number', loading: _loading, onPressed: _generate),
        ],
      );

  Widget _accountCard(BuildContext context, Map<String, dynamic> a) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [LumoraColors.mint, LumoraColors.mintStrong],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a['bankName'] ?? '', style: const TextStyle(color: LumoraColors.muted)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(a['accountNumber'] ?? '',
                        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: 2, color: LumoraColors.brand)),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.copy, color: LumoraColors.brand),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: a['accountNumber'] ?? ''));
                        showMessage(context, 'Account number copied.');
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(a['accountName'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Send money from any bank app to this account. Your wallet is credited automatically within seconds.',
              style: Theme.of(context).textTheme.bodySmall),
        ],
      );
}
