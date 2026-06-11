import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../entities/referral_send_invite_result.dart';
import '../repositories/referral_repository.dart';

class SendReferralInvite {
  const SendReferralInvite(this._repository);

  final ReferralRepository _repository;

  Future<Either<Failure, ReferralSendInviteResult>> call(
    SendReferralInviteParams params,
  ) {
    return _repository.sendReferralInvite(
      recipientUserIds: params.recipientUserIds,
      message: params.message,
    );
  }
}

class SendReferralInviteParams extends Equatable {
  const SendReferralInviteParams({
    required this.recipientUserIds,
    this.message,
  });

  final List<int> recipientUserIds;
  final String? message;

  @override
  List<Object?> get props => [recipientUserIds, message];
}
