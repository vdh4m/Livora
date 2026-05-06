import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../core/services/supabase_storage_service.dart';

// ── Auth ──────────────────────────────────────────────────────────────────────
import '../features/auth/data/datasources/auth_local_data_source.dart';
import '../features/auth/data/datasources/auth_remote_data_source.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/domain/usecases/get_cached_user_usecase.dart';
import '../features/auth/domain/usecases/login_usecase.dart';
import '../features/auth/domain/usecases/sign_in_with_google_usecase.dart';
import '../features/auth/presentation/bloc/login_bloc.dart';

// ── Register ──────────────────────────────────────────────────────────────────
import '../features/register/data/repositories/register_repository_impl.dart';
import '../features/register/domain/usecases/register_usecase.dart';
import '../features/register/presentation/bloc/register_bloc.dart';

// ── AR Viewer ────────────────────────────────────────────────────────────────
import '../features/ar_viewer/data/repositories/ar_repository_impl.dart';
import '../features/ar_viewer/domain/repositories/ar_repository.dart';
import '../features/ar_viewer/domain/usecases/ar_usecases.dart';
import '../features/ar_viewer/presentation/bloc/ar_bloc.dart';

// ── AI Design ────────────────────────────────────────────────────────────────
import '../features/ai_design/data/datasources/ai_design_remote_datasource.dart';
import '../features/ai_design/data/repositories/ai_design_repository_impl.dart';
import '../features/ai_design/domain/repositories/ai_design_repository.dart';
import '../features/ai_design/domain/usecases/generate_design_usecase.dart';
import '../features/ai_design/presentation/bloc/design_generator_bloc.dart';

// ── Cart ──────────────────────────────────────────────────────────────────────
import 'package:shared_preferences/shared_preferences.dart';
import '../features/cart/data/datasources/cart_local_datasource.dart';
import '../features/cart/data/repositories/cart_repository_impl.dart';
import '../features/cart/domain/repositories/cart_repository.dart';
import '../features/cart/domain/usecases/cart_usecases.dart';
import '../features/cart/presentation/bloc/cart_bloc.dart';

// ── Home ──────────────────────────────────────────────────────────────────────
import '../features/home/data/datasources/home_remote_data_source.dart';
import '../features/home/data/repositories/home_repository_impl.dart';
import '../features/home/domain/repositories/home_repository.dart';
import '../features/home/domain/usecases/home_usecases.dart';
import '../features/home/presentation/bloc/home_bloc.dart';

// ── Pro (Designer Mode) ───────────────────────────────────────────────────────
import '../features/pro/data/datasources/pro_remote_datasource.dart';
import '../features/pro/data/repositories/pro_repository_impl.dart';
import '../features/pro/domain/repositories/pro_repository.dart';
import '../features/pro/domain/usecases/pro_usecases.dart';
import '../features/pro/presentation/bloc/pro_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ── SharedPreferences — init FIRST (Cart persistence depends on it) ────────
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);

  // ── BLoCs ─────────────────────────────────────────────────────────────────
  sl.registerFactory(
    () => LoginBloc(
      loginUseCase: sl(),
      signInWithGoogleUseCase: sl(),
      authDataSource: sl(),
    ),
  );
  sl.registerFactory(
    () => RegisterBloc(registerUseCase: sl()),
  );
  sl.registerLazySingleton(() => CartBloc(
    getCart: sl(),
    addToCart: sl(),
    removeFromCart: sl(),
    updateQty: sl(),
    clearCart: sl(),
    getWishlist: sl(),
    toggleWishlist: sl(),
  ));
  sl.registerFactory(() => ARBloc(
    getModel: sl(),
    downloadModel: sl(),
    saveScreenshot: sl(),
    getColors: sl(),
  ));
  sl.registerFactory(
    () => DesignGeneratorBloc(generateDesign: sl()),
  );
  sl.registerLazySingleton(
    () => HomeBloc(
      getProducts: sl(),
      getRooms: sl(),
      getCategories: sl(),
    ),
  );
  sl.registerLazySingleton(() => ProBloc(
    getProjects: sl(),
    createProject: sl(),
    updateProject: sl(),
    deleteProject: sl(),
  ));

  // ── Services ──────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => SupabaseStorageService());

  // ── Use Cases ─────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => SignInWithGoogleUseCase(sl()));
  sl.registerLazySingleton(() => GetCachedUserUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  // ── Cart use cases ────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => GetCartItemsUseCase(sl()));
  sl.registerLazySingleton(() => AddToCartUseCase(sl()));
  sl.registerLazySingleton(() => RemoveFromCartUseCase(sl()));
  sl.registerLazySingleton(() => UpdateQuantityUseCase(sl()));
  sl.registerLazySingleton(() => ClearCartUseCase(sl()));
  sl.registerLazySingleton(() => GetWishlistUseCase(sl()));
  sl.registerLazySingleton(() => ToggleWishlistUseCase(sl()));

  // Register ARRepository FIRST — use cases depend on it
  sl.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<CartLocalDataSource>(
    () => CartLocalDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<ARRepository>(
    () => ARRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GetARModelUseCase(sl()));
  sl.registerLazySingleton(() => DownloadARModelUseCase(sl()));
  sl.registerLazySingleton(() => SaveARScreenshotUseCase(sl()));
  sl.registerLazySingleton(() => GetColorOptionsUseCase(sl()));
  sl.registerLazySingleton(() => GenerateDesignUseCase(sl()));
  sl.registerLazySingleton(() => GetTrendingProductsUseCase(sl()));
  sl.registerLazySingleton(() => GetFeaturedRoomsUseCase(sl()));
  sl.registerLazySingleton(() => SearchProductsUseCase(sl()));
  sl.registerLazySingleton(() => GetCategoriesUseCase(sl()));
  // Pro use cases
  sl.registerLazySingleton(() => GetProjectsUseCase(sl()));
  sl.registerLazySingleton(() => CreateProjectUseCase(sl()));
  sl.registerLazySingleton(() => UpdateProjectUseCase(sl()));
  sl.registerLazySingleton(() => DeleteProjectUseCase(sl()));

  // ── Repositories ──────────────────────────────────────────────────────────
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );
  sl.registerLazySingleton<RegisterRepository>(
    () => RegisterRepositoryImpl(
      remote: sl(),
      local: sl(),
    ),
  );
  sl.registerLazySingleton<AIDesignRepository>(
    () => AIDesignRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(sl()),
  );
  // Pro repository
  sl.registerLazySingleton<ProRepository>(
    () => ProRepositoryImpl(sl()),
  );

  // ── Data Sources ──────────────────────────────────────────────────────────
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      auth: sl(),
      googleSignIn: sl(),
    ),
  );
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<RegisterRemoteDataSource>(
    () => RegisterRemoteDataSourceImpl(
      auth: sl(),
      firestore: sl(),
    ),
  );
  sl.registerLazySingleton<AIDesignRemoteDataSource>(
    () => AIDesignRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<HomeRemoteDataSource>(
    () => HomeRemoteDataSourceImpl(sl()),
  );
  // Pro datasource
  sl.registerLazySingleton<ProRemoteDataSource>(
    () => ProRemoteDataSourceImpl(sl()),
  );


  // ── Dio (for OpenAI calls) ───────────────────────────────────────────────
  sl.registerLazySingleton<Dio>(() {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 60),
        headers: {'Content-Type': 'application/json'},
      ),
    );
    dio.interceptors.add(
      PrettyDioLogger(requestHeader: false, requestBody: false, responseBody: false),
    );
    return dio;
  });

  // ── Firebase / External ───────────────────────────────────────────────────
  sl.registerLazySingleton<fb.FirebaseAuth>(
    () => fb.FirebaseAuth.instance,
  );
  sl.registerLazySingleton<FirebaseFirestore>(
    () => FirebaseFirestore.instance,
  );
  sl.registerLazySingleton<GoogleSignIn>(
    () => GoogleSignIn(
      scopes: ['email', 'profile'],
    ),
  );
  sl.registerLazySingleton(
    () => const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
    ),
  );
}
