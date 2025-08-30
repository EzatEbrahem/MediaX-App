import 'package:dartz/dartz.dart';
import 'package:social_app/features/Search/domain/entities/tag_search_entities.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';
import '../repository/base_search_repository.dart';

class RemoveFromRecentTagSearchUseCase extends BaseUseCase<void,TagSearchEntities,NoParameters>{
  final BaseSearchRepository baseSearchRepository;
  RemoveFromRecentTagSearchUseCase(this.baseSearchRepository);
  @override
  Future<Either<Failure, void>> call(TagSearchEntities tag,NoParameters noParameter) async {
  
   return await baseSearchRepository.removeTagsSearch(tag);

  }

}