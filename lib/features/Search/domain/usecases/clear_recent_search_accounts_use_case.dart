import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';
import '../repository/base_search_repository.dart';

class ClearRecentSearchAccountsUseCase extends BaseUseCase<void,NoParameters,NoParameters>{
  final BaseSearchRepository baseSearchRepository;
  ClearRecentSearchAccountsUseCase(this.baseSearchRepository);
  @override
  Future<Either<Failure, void>> call(NoParameters ,NoParameters noParameter) async {
  
   return await baseSearchRepository.clearSearches();

  }

}