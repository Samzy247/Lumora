import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final credit = data['type'] == 'credit';
    final ts = (data['createdAt'] as Timestamp?)?.toDate();
    final when = ts == null ? '' : DateFormat('d MMM, h:mm a').format(ts.toLocal());
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: LumoraColors.mint.withOpacity(0.7), borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: LumoraColors.mintStrong,
            child: Icon(credit ? Icons.arrow_downward : Icons.arrow_upward, color: LumoraColors.brand, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['narration'] ?? 'Transaction',
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(when, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Text('${credit ? '+' : '-'}${formatKobo(data['amountKobo'] ?? 0)}',
              style: TextStyle(fontWeight: FontWeight.w700, color: credit ? LumoraColors.primary : LumoraColors.text)),
        ],
      ),
    );
  }
}
