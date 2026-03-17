// function to calculate trust score after a transaction
class TrustService {

  double calculateTrustScore(
      double currentScore,
      double transactionAmount,
      bool isSuccessful) {

    double scoreChange = transactionAmount * 0.01;

    if (isSuccessful) {
      return (currentScore + scoreChange).clamp(0.0, 100.0);
    } else {
      return (currentScore - scoreChange).clamp(0.0, 100.0);
    }
  }

}
