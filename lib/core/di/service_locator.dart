import 'package:field_ops/core/network/dio_client.dart';
import 'package:get_it/get_it.dart';
import 'package:field_ops/core/database/app_database.dart';

final sl = GetIt.instance;

void setupServiceLocator(){

  sl.registerLazySingleton<AppDatabase>(
    () => AppDatabase(),
    dispose: (db) => db.close(),
  );

  sl.registerLazySingleton<DioClient>(
    () => DioClient(baseUrl: 'https://jsonplaceholder.typicode.com'),
  );
}