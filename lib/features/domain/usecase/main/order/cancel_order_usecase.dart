import 'package:dartz/dartz.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/features/domain/entities/main/wallet_transaction_entity.dart';
import 'package:rizqmart/features/domain/repositories/main/order_repository.dart';
import 'package:rizqmart/features/domain/repositories/main/wallet_repository.dart';
import 'package:rizqmart/features/domain/utils/order/order_progress.dart';

/// Cancels an eligible order, then refunds a completed prepaid payment to the
/// wallet. The order is cancelled first so a repeated or rejected request can
/// never credit the wallet twice.
class CancelOrderUsecase {
  final OrderRepository repository;
  final WalletRepository walletRepository;

  CancelOrderUsecase(this.repository, this.walletRepository);

  Future<Either<Failure, void>> call(String orderId) async {
    final orderResult = await repository.getOrderById(orderId);

    return orderResult.fold(
      (failure) async => Left(failure),
      (order) async {
        if (!OrderProgress.of(order.status).canCancel) {
          return const Left(
              ServerFailure('This order can no longer be cancelled.'));
        }

        final cancelResult = await repository.cancelOrder(orderId);
        if (cancelResult.isLeft() || !refundsToWallet(order)) {
          return cancelResult;
        }

        final creditResult = await walletRepository.creditWallet(
          userId: order.userId,
          amount: order.totalCost,
          description: 'Refund for Order #${order.orderId}',
          referenceId: orderId,
          type: TransactionType.refund,
        );
        return creditResult.fold(
          (_) => Left(ServerFailure(
              'Order cancelled, but the wallet refund could not be added. '
              'Contact support with order #${shortOrderId(orderId)}.')),
          (_) => const Right(null),
        );
      },
    );
  }
}
