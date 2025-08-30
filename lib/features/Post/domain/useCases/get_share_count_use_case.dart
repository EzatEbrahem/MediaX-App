import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/repository/base_share_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class GetShareCountUseCase extends BaseUseCase<List<String>,String,NoParameters> {
  final BaseShareRepository baseShareRepository;
  GetShareCountUseCase(this.baseShareRepository);
  @override
  Future<Either<Failure, List<String>>> call(String postId,NoParameters) {
    return baseShareRepository.getShareCount(postId);
  }
}