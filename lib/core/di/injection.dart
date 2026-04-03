import 'package:get_it/get_it.dart';

import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/courses/data/repositories/lessons_repository.dart';
import '../../features/courses/data/repositories/courses_repository_impl.dart';
import '../../features/courses/domain/repositories/courses_repository.dart';
import '../../features/courses/presentation/cubit/courses_cubit.dart';
import '../../features/dashboard/presentation/cubit/dashboard_cubit.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/presentation/cubit/profile_cubit.dart';
import '../../features/quiz/data/repositories/quiz_repository_impl.dart';
import '../../features/quiz/domain/repositories/quiz_repository.dart';
import '../../features/quiz/presentation/cubit/quiz_cubit.dart';
import '../../features/tasks/data/repositories/tasks_repository_impl.dart';
import '../../features/tasks/domain/repositories/tasks_repository.dart';
import '../../features/tasks/presentation/cubit/tasks_cubit.dart';

final getIt = GetIt.instance;

void setupDependencies() {
  // ── Repositories ──
  getIt.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl());
  getIt.registerLazySingleton<CoursesRepository>(() => CoursesRepositoryImpl());
  getIt.registerLazySingleton<QuizRepository>(() => QuizRepositoryImpl());
  getIt.registerLazySingleton<TasksRepository>(() => TasksRepositoryImpl());
  getIt.registerLazySingleton<ProfileRepository>(() => ProfileRepositoryImpl());
  getIt.registerLazySingleton<LessonsRepository>(() => LessonsRepository());

  // ── Cubits ──
  getIt.registerLazySingleton(() => AuthCubit(getIt<AuthRepository>()));
  getIt.registerFactory(() => CoursesCubit(getIt<CoursesRepository>()));
  getIt.registerFactory(() => QuizCubit(getIt<QuizRepository>()));
  getIt.registerFactory(() => TasksCubit(getIt<TasksRepository>(), getIt<AuthRepository>()));
  getIt.registerFactory(() => ProfileCubit(getIt<ProfileRepository>()));
  getIt.registerFactory(() => DashboardCubit(
        getIt<AuthRepository>(),
        getIt<CoursesRepository>(),
      ));
}
