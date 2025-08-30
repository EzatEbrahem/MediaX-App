import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';
import '../entities/tag.dart';

abstract class BaseTagRepository {
  Future<Either<Failure,List<Tag>>> getAllTags();
  Future<Either<Failure,void>>addTagToPost(String postId, List<String> tags);
  Future<Either<Failure,List<Tag>>> getTagsByPost(String postId);
}