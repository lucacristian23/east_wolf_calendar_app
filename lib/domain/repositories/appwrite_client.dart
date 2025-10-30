import 'package:appwrite/appwrite.dart';
import 'package:east_wolf_calendar_app/app/config/environment.dart';

// AppWrite Client Singleton Class
// Connects to the AppWrite API

class AppWriteClient {
  factory AppWriteClient() => _instance;
  AppWriteClient._internal();
  Client get _client {
    final client = Client();

    client
        .setEndpoint(Environment.appwritePublicEndpoint)
        .setProject(Environment.appwriteProjectId)
        .setSelfSigned(); // For self signed certificates, only use for development

    return client;
  }

  static Account get account => Account(_instance._client);
  static Databases get database => Databases(_instance._client);
  static Storage get storage => Storage(_instance._client);

  static final AppWriteClient _instance = AppWriteClient._internal();
}
