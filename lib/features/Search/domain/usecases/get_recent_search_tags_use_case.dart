import 'package:dartz/dartz.dart';
import 'package:social_app/features/Search/domain/entities/tag_search_entities.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';
import '../repository/base_search_repository.dart';

class GetRecentSearchTagsUseCase extends BaseUseCase<List<TagSearchEntities>,NoParameters,NoParameters>{
  final BaseSearchRepository baseSearchRepository;
  GetRecentSearchTagsUseCase(this.baseSearchRepository);
  @override
  Future<Either<Failure, List<TagSearchEntities>>> call(NoParameters ,NoParameters noParameter) async {
  
   return await baseSearchRepository.getTagsSearches();

  }

}