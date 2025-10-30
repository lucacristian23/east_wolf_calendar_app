import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import 'package:east_wolf_calendar_app/app/config/environment.dart';
import 'package:east_wolf_calendar_app/domain/repositories/appwrite_client.dart';

// AppWrite Repository Class which interacts with the AppWrite API to perform CRUD operations

class AppWriteRepository {
  final Databases database = AppWriteClient.database;
  final Account account = AppWriteClient.account;
  final Storage storage = AppWriteClient.storage;

  Future<DocumentList> getData({
    required String collectionId,
    List<String>? queries,
  }) async {
    return database.listDocuments(
      databaseId: Environment.databaseId,
      collectionId: collectionId,
      queries: queries,
    );
  }

  Future<Document> createData({
    required Map<dynamic, dynamic> data,
    required String collectionId,
  }) async {
    return database.createDocument(
      databaseId: Environment.databaseId,
      collectionId: collectionId,
      documentId: ID.unique(),
      data: data,
    );
  }

  Future<Document> updateData({
    required Map<dynamic, dynamic>? data,
    required String documentId,
    required String collectionId,
  }) async {
    return database.updateDocument(
      databaseId: Environment.databaseId,
      collectionId: collectionId,
      documentId: documentId,
      data: data,
    );
  }

  Future<void> deleteData({
    required String documentId,
    required String collectionId,
  }) async {
    await database.deleteDocument(
      databaseId: Environment.databaseId,
      collectionId: collectionId,
      documentId: documentId,
    );
  }
}
