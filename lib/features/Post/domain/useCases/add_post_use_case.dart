import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/repository/base_post_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class AddPostUseCase extends BaseUseCase<void,String,File?> {
  final BasePostRepository basePostRepository;
  AddPostUseCase(this.basePostRepository);
  @override
  Future<Either<Failure, void>> call(String content,File? postImage) {
    return basePostRepository.addPost(content,postImage);
  }
}