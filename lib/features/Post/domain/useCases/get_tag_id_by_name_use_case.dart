import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/repository/base_post_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class GetTagIdByNameUseCase extends BaseUseCase<String,String,NoParameters> {
  final BasePostRepository basePostRepository;
  GetTagIdByNameUseCase(this.basePostRepository);
  @override
  Future<Either<Failure, String>> call(String tag ,NoParameters p2) {
    return basePostRepository.getTagIdByName(tag);
  }
}