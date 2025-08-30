import 'package:dartz/dartz.dart';
import 'package:social_app/features/Search/domain/entities/accounts_entities.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';
import '../repository/base_search_repository.dart';

class GetRecentSearchAccountsUseCase extends BaseUseCase<List<AccountsEntities>,NoParameters,NoParameters>{
  final BaseSearchRepository baseSearchRepository;
  GetRecentSearchAccountsUseCase(this.baseSearchRepository);
  @override
  Future<Either<Failure, List<AccountsEntities>>> call(NoParameters ,NoParameters noParameter) async {
  
   return await baseSearchRepository.getSearches();

  }

}