import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/data/dataSource/tag_remote_data_source.dart';
import 'package:social_app/features/Post/domain/entities/tag.dart';
import 'package:social_app/features/Post/domain/repository/base_tag_repository.dart';

import '../../../../core/error/exceptions.dart';

class TagRepository extends BaseTagRepository{
  final BaseTagRemoteDataSource baseTagRemoteDataSource;
  TagRepository(this.baseTagRemoteDataSource);

  @override
  Future<Either<Failure, void>> addTagToPost(String postId, List<String> tags) async {
    try{
      final result=await baseTagRemoteDataSource.addTagToPost(postId, tags);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }

  @override
  Future<Either<Failure, List<Tag>>> getAllTags() async {
    try {
      final result = await baseTagRemoteDataSource.getAllTags();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
    }
  }
  @override
  Future<Either<Failure, List<Tag>>> getTagsByPost(String postId) async {
    try{
      final result=await baseTagRemoteDataSource.getTagsByPost(postId);
      return Right(result);
    }on ServerException catch(e){
      return Left(ServerFailure(e.errorMessageModel.statusMessage));
     }
    }

}