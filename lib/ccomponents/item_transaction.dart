import 'package:fin_tracker/ccomponents/my_gradient.dart';
import 'package:fin_tracker/models/model_transaction.dart';
import 'package:flutter/material.dart';

class ItemTransaction extends StatelessWidget {
  final Model_Trancaction transaction;

  const ItemTransaction({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == 'income';
    final formattedDate =
        '${transaction.date.day.toString().padLeft(2, '0')}.'
        '${transaction.date.month.toString().padLeft(2, '0')}.'
        '${transaction.date.year} '
        '${transaction.date.hour.toString().padLeft(2, '0')}:'
        '${transaction.date.minute.toString().padLeft(2, '0')}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: appSurfaceColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE9DCCA)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isIncome ? appAccentSoftColor : appDangerSoftColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              isIncome ? Icons.south_west_rounded : Icons.north_east_rounded,
              color: isIncome ? appAccentColor : const Color(0xFFC65D45),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        transaction.category,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: appTextColor,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isIncome
                            ? appAccentSoftColor
                            : appDangerSoftColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        isIncome ? 'Income' : 'Outcome',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isIncome
                              ? appAccentColor
                              : const Color(0xFFC65D45),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  formattedDate,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.brown.shade400,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (transaction.comment.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    transaction.comment,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.brown.shade700,
                      height: 1.25,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isIncome ? '+' : '-'}${transaction.amount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isIncome ? appAccentColor : const Color(0xFFC65D45),
                ),
              ),
              Text(
                'KGS',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.brown.shade400,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '\$${transaction.dollarSum.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.brown.shade500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
