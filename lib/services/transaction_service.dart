// Service that manages borrowing transactions in the ShaCa app
// Handles creating transactions and updating states
// Valid states: Requested -> Active -> Returned
// Prevents invalid transitions between states

import '../models/transaction.dart';
import 'database_service.dart';

class TransactionService
{
  final DatabaseService _dbService = DatabaseService();

  Future<void> createTransaction(String userId, String itemId) async {
    final transaction = Transaction(
      id: _generateId(),
      userId: userId,
      itemId: itemId,
      state: TransactionState.Requested,
      timestamp: DateTime.now(),
    );
    await _dbService.saveTransaction(transaction);
  }

  Future<void> updateTransactionState(String transactionId, TransactionState newState) async {
    final transaction = await _dbService.getTransaction(transactionId);
    if (transaction == null) return;

    // Validate state transition
    if (_isValidTransition(transaction.state, newState)) {
      transaction.state = newState;
      await _dbService.updateTransaction(transaction);
    }
  }

  bool _isValidTransition(TransactionState current, TransactionState next) {
    if (current == TransactionState.Requested && next == TransactionState.Active) return true;
    if (current == TransactionState.Active && next == TransactionState.Returned) return true;
    return false; // Invalid transition
  }

  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}



