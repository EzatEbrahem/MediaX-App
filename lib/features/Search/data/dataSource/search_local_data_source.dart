import 'package:hive/hive.dart';
import 'package:social_app/core/error/exceptions.dart';
import 'package:social_app/features/Search/data/models/tag_search_model.dart';
import '../../../../core/error/error_message_model.dart';
import '../models/account_model.dart';

abstract class BaseSearchLocalDataSource {
  Future<void> saveSearch(AccountModel account);
  Future<List<AccountModel>> getSearches();
  Future<void> clearSearches();
  Future<void> deleteSearch(AccountModel account);
  Future<void> saveTagsSearch(TagSearchModel tag);
  Future<List<TagSearchModel>> getTagsSearches();
  Future<void> clearTagsSearches();
  Future<void> deleteTagsSearch(TagSearchModel tag);
}

class SearchLocalDataSource extends BaseSearchLocalDataSource {
  static const String _boxName = 'recent_accounts_searches';
  static const String _boxTagName = 'recent_tags_searches';

  @override
  Future<void> saveSearch(AccountModel account) async {
    final box = await Hive.openBox<AccountModel>(_boxName);
    try{
    final key = box.keys.firstWhere(
          (k) => box.get(k)!.userId == account.userId,
      orElse: () => null,
    );
    if (key != null) {
      await box.delete(key);
    }
    await box.add(account);
    await box.flush();
    }catch(e){
      throw LocalException(errorMessageModel:
      ErrorMessageModel(
        statusCode: 'UNEXPECTED_ERROR',
        statusMessage: 'Something went wrong. Please try again.',
      ),
      );
    }finally {
      await box.close();
    }
  }

  @override
  Future<List<AccountModel>> getSearches() async {
    final box = await Hive.openBox<AccountModel>(_boxName);
    try{await box.flush();
    return box.values.toList().reversed.toList();

    } catch(e){
  throw LocalException(errorMessageModel:
  ErrorMessageModel(
  statusCode: 'UNEXPECTED_ERROR',
  statusMessage: 'Something went wrong. Please try again.',
  ),);
  }finally {
      await box.close();
    }
  }

  @override
  Future<void> clearSearches() async {
      final box = await Hive.openBox<AccountModel>(_boxName);
    try {
      await box.clear();
      await box.flush();
    } catch(e){
  throw LocalException(errorMessageModel:
  ErrorMessageModel(
  statusCode: 'UNEXPECTED_ERROR',
  statusMessage: 'Something went wrong. Please try again.',
  ),);
  }finally {
      await box.close();
    }
  }

  @override
  Future<void> deleteSearch(AccountModel account) async {
    final box = await Hive.openBox<AccountModel>(_boxName);
    try{
    final key = box.keys.firstWhere(
          (k) => box.get(k)!.userId == account.userId,
      orElse: () => null,
    );
    if (key != null) {
      await box.delete(key);
    }
    await box.flush();
    }catch(e){
      throw LocalException(errorMessageModel:
      ErrorMessageModel(
        statusCode: 'UNEXPECTED_ERROR',
        statusMessage: 'Something went wrong. Please try again.',
      ),);
    }finally {
      await box.close();
    }
    }

  @override
  Future<void> clearTagsSearches()  async {
      final box = await Hive.openBox<TagSearchModel>(_boxTagName);
    try {
      await box.clear();
      await box.flush();
    } catch(e){
      throw LocalException(errorMessageModel:
      ErrorMessageModel(
        statusCode: 'UNEXPECTED_ERROR',
        statusMessage: 'Something went wrong. Please try again.',
      ),);
    }finally {
      await box.close();
    }
  }

  @override
  Future<void> deleteTagsSearch(TagSearchModel tag) async {
      final box = await Hive.openBox<TagSearchModel>(_boxTagName);
    try{
      final key = box.keys.firstWhere(
            (k) => box.get(k)!.id == tag.id,
        orElse: () => null,
      );
      if (key != null) {
        await box.delete(key);
      }
      await box.flush();
    }catch(e){
      throw LocalException(errorMessageModel:
      ErrorMessageModel(
        statusCode: 'UNEXPECTED_ERROR',
        statusMessage: 'Something went wrong. Please try again.',
      ),);
    }finally {
      await box.close();
    }
  }

  @override
  Future<List<TagSearchModel>> getTagsSearches() async {
      final box = await Hive.openBox<TagSearchModel>(_boxTagName);
    try{
      return box.values.toList().reversed.toList();
    } catch(e){
      throw LocalException(errorMessageModel:
      ErrorMessageModel(
        statusCode: 'UNEXPECTED_ERROR',
        statusMessage: 'Something went wrong. Please try again.',
      ),);
    } finally {
      await box.close();
    }
  }


  @override
  Future<void> saveTagsSearch(TagSearchModel tag) async {
    final box = await Hive.openBox<TagSearchModel>(_boxTagName);
    try{
      final key = box.keys.firstWhere(
            (k) => box.get(k)!.id == tag.id,
        orElse: () => null,
      );
      if (key != null) {
        await box.delete(key);
      }
      await box.add(tag);
      await box.flush();
    } catch (e) {
      throw LocalException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 'UNEXPECTED_ERROR',
          statusMessage: 'Something went wrong. Please try again.',
        ),
      );
    } finally {
      await box.close();
    }
  }


}
