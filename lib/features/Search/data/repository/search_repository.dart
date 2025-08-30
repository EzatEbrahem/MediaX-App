import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Search/data/dataSource/remote_search_data_source.dart';
import 'package:social_app/features/Search/data/models/account_model.dart';
import 'package:social_app/features/Search/data/models/tag_search_model.dart';
import 'package:social_app/features/Search/domain/entities/accounts_entities.dart';
import 'package:social_app/features/Search/domain/entities/post_search_entities.dart';
import 'package:social_app/features/Search/domain/entities/tag_search_entities.dart';
import 'package:social_app/features/Search/domain/repository/base_search_repository.dart';

import '../../../../core/error/exceptions.dart';
import '../dataSource/search_local_data_source.dart';

class SearchRepository extends BaseSearchRepository{
  final BaseSearchRemoteDataSource baseSearchRemoteDataSource;
  final BaseSearchLocalDataSource baseSearchLocalDataSource;

  SearchRepository(this.baseSearchRemoteDataSource, this.baseSearchLocalDataSource);

  @override
  Future<Either<Failure, List<AccountsEntities>>> getAccounts(String accountName)async {
    try{
      final result=await baseSearchRemoteDataSource.getAccounts(accountName);
      final result2=result.map((e)=>e.toEntity()).toList();
      return Right(result2);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> clearSearches()async {
    try {
      await baseSearchLocalDataSource.clearSearches();
      return const Right(null);
    } on LocalException catch (e) {
      return Left(LocalFailure( e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, List<AccountsEntities>>> getSearches()async {
    try {
     final result = await baseSearchLocalDataSource.getSearches();
      return  Right(result);
    } on LocalException catch (e) {
      return Left(LocalFailure( e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> removeSearch(AccountsEntities account)async {
    try {
      await baseSearchLocalDataSource.deleteSearch(AccountModel.fromEntity(account));
      return const Right(null);
    } on LocalException catch (e) {
      return Left(LocalFailure( e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> saveSearch(AccountsEntities account)async {
    try {
      await baseSearchLocalDataSource.saveSearch(AccountModel.fromEntity(account));
      return const Right(null);
    } on LocalException catch (e) {
      return Left(LocalFailure( e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, List<PostSearchEntities>>> getPosts(String content)async {
    try{
      final result=await baseSearchRemoteDataSource.getPosts(content);
      final result2=result.map((e)=>e.toEntity()).toList();
      return Right(result2);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, List<TagSearchEntities>>> getTags(String tag) async {
    try{
      final result=await baseSearchRemoteDataSource.getTags(tag);
      final result2=result.map((e)=>e.toEntity()).toList();
      return Right(result2);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> clearTagsSearches() async {
    try {
      await baseSearchLocalDataSource.clearTagsSearches();
      return const Right(null);
    } on LocalException catch (e) {
      return Left(LocalFailure( e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, List<TagSearchEntities>>> getTagsSearches()async {
    try {
      final result = await baseSearchLocalDataSource.getTagsSearches();
      return  Right(result);
    } on LocalException catch (e) {
      return Left(LocalFailure( e.errorMessageModel.statusMessage));
    }
  }
  @override
  Future<Either<Failure, void>> removeTagsSearch(TagSearchEntities tag) async {
    try {
      await baseSearchLocalDataSource.deleteTagsSearch(TagSearchModel.fromEntity(tag));
      return const Right(null);
    } on LocalException catch (e) {
      return Left(LocalFailure( e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, void>> saveTagsSearch(TagSearchEntities tag)async {
    try {
      await baseSearchLocalDataSource.saveTagsSearch(TagSearchModel.fromEntity(tag));
      return const Right(null);
    } on LocalException catch (e) {
      return Left(LocalFailure( e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, List<PostSearchEntities>>> getPostsFromTagId(String tagId)async {
    try{
      final result=await baseSearchRemoteDataSource.getPostsByTagId(tagId);
      final result2=result.map((e)=>e.toEntity()).toList();
      return Right(result2);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

}