import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../services/api.dart';
import 'transaction_tile.dart';

class ActivityTab extends StatelessWidget {
  const ActivityTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Activity', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: Api.instance.transactionsStream(),
              builder: (context, snap) {
                if (snap.hasError) return Center(child: Text('Could not load activity.', style: Theme.of(context).textTheme.bodySmall));
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snap.data!.docs;
                if (docs.isEmpty) {
                  return Center(child: Text('Your transactions will show here.', style: Theme.of(context).textTheme.bodySmall));
                }
                return ListView(children: [for (final d in docs) TransactionTile(data: d.data())]);
              },
            ),
          ),
        ],
      ),
    );
  }
}
