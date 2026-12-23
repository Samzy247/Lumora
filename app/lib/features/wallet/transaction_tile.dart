import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/soft.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final p = context.c;
    final credit = data['type'] == 'credit';
    final ts = (data['createdAt'] as Timestamp?)?.toDate();
    final when = ts == null ? '' : DateFormat('d MMM, h:mm a').format(ts.toLocal());
    return SoftBox(
      radius: 20,
      depth: 5,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          SoftBox(
            circle: true,
            inset: true,
            padding: const EdgeInsets.all(11),
            child: Icon(credit ? Icons.south_west : Icons.north_east,
                color: credit ? LumoraColors.primary : p.brand, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['narration'] ?? 'Transaction',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w600, color: p.text, shadows: embossShadows(p, strength: 0.6))),
                const SizedBox(height: 3),
                Text(when, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Text('${credit ? '+' : '-'}${formatKobo(data['amountKobo'] ?? 0)}',
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: credit ? LumoraColors.primary : p.text)),
        ],
      ),
    );
  }
}
