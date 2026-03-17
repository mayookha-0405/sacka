enum TransactionState { Requested, Active, Returned }
class Transaction
{
  final String id;
  final String userId;
  final String itemId;
  TransactionState state;
  DateTime timestamp;

  Transaction({
    required this.id,
    required this.userId,
    required this.itemId,
    required this.state,
    required this.timestamp,
  });
}