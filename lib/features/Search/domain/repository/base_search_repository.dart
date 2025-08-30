import 'package:dartz/dartz.dart';
import 'package:social_app/features/Search/domain/entities/accounts_entities.dart';
import 'package:social_app/features/Search/domain/entities/post_search_entities.dart';
import 'package:social_app/features/Search/domain/entities/tag_search_entities.dart';
import '../../../../core/error/failure.dart';

abstract class BaseSearchRepository{
 Future<Either<Failure,List<AccountsEntities>>> getAccounts(String accountName);
 Future<Either<Failure,List<PostSearchEntities>>> getPosts(String content);
 Future<Either<Failure,List<TagSearchEntities>>> getTags(String tag);
 Future<Either<Failure, void>> saveSearch(AccountsEntities account);
 Future<Either<Failure, List<AccountsEntities>>> getSearches();
 Future<Either<Failure, void>> clearSearches();
 Future<Either<Failure, void>> removeSearch(AccountsEntities account);
 Future<Either<Failure, void>> saveTagsSearch(TagSearchEntities tag);
 Future<Either<Failure, List<TagSearchEntities>>> getTagsSearches();
 Future<Either<Failure, void>> clearTagsSearches();
 Future<Either<Failure, void>> removeTagsSearch(TagSearchEntities tag);
 Future<Either<Failure,List<PostSearchEntities>>> getPostsFromTagId(String tagId);
}
