import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class BaseShareRepository {
  Future<Either<Failure,void>> sharePost(String postId, String userId);
  Future<Either<Failure,List<String>>> getShareCount(String postId);
}