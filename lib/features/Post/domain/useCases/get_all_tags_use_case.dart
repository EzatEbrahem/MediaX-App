import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/entities/tag.dart';
import 'package:social_app/features/Post/domain/repository/base_tag_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class GetAllTagsUseCase extends BaseUseCase<List<Tag>,NoParameters,NoParameters> {
  final BaseTagRepository baseTagRepository;
  GetAllTagsUseCase(this.baseTagRepository);
  @override
  Future<Either<Failure, List<Tag>>> call(NoParameters p1,NoParameters p2) {
    return baseTagRepository.getAllTags();
  }
}