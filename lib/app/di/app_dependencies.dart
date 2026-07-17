import '../../core/database/app_database.dart';
import '../../core/network/api_service.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/token_store.dart';
import '../../core/storage/secure_token_store.dart';
import '../../core/sync/sync_engine.dart';
import '../../repositories/article_repository.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/favorite_repository.dart';
import '../../repositories/reading_progress_repository.dart';
import '../../repositories/stats_repository.dart';
import '../../repositories/vocabulary_repository.dart';

/// 应用依赖容器：在 bootstrap 中一次性构建，向下传递给 UI 层。
///
/// 后续块（文章/生词/同步）新增的 Repository 会挂到这里。
class AppDependencies {
  AppDependencies._({
    required this.database,
    required this.tokenStore,
    required this.dioClient,
    required this.authRepository,
    required this.articleRepository,
    required this.readingProgressRepository,
    required this.vocabularyRepository,
    required this.favoriteRepository,
    required this.statsRepository,
    required this.syncEngine,
  });

  final AppDatabase database;
  final TokenStore tokenStore;
  final DioClient dioClient;
  final AuthRepository authRepository;
  final ArticleRepository articleRepository;
  final ReadingProgressRepository readingProgressRepository;
  final VocabularyRepository vocabularyRepository;
  final FavoriteRepository favoriteRepository;
  final StatsRepository statsRepository;
  final SyncEngine syncEngine;

  ApiService get api => dioClient.api;

  /// 工厂：组装所有单例依赖。
  factory AppDependencies.create() {
    final database = AppDatabase();
    final tokenStore = SecureTokenStore();
    final dioClient = DioClient(tokenStore);

    final authRepository = AuthRepository(
      api: dioClient.api,
      userDao: database.userDao,
      tokenStore: tokenStore,
    );
    final articleRepository = ArticleRepository(
      api: dioClient.api,
      dao: database.articleDao,
    );
    final readingProgressRepository = ReadingProgressRepository(
      dao: database.readingProgressDao,
    );
    final vocabularyRepository = VocabularyRepository(
      dao: database.vocabularyDao,
    );
    final favoriteRepository = FavoriteRepository(
      dao: database.favoriteDao,
    );
    final statsRepository = StatsRepository(
      api: dioClient.api,
      db: database,
    );
    final syncEngine = SyncEngine(
      db: database,
      api: dioClient.api,
    );
    // 注意：startConnectivityWatcher() 不在 AppDependencies.create() 启动，
    // 改为登录后再启（见 AuthCubit._afterAuthSuccess），避免启动时 dio 风暴
    // 影响输入流畅度。

    return AppDependencies._(
      database: database,
      tokenStore: tokenStore,
      dioClient: dioClient,
      authRepository: authRepository,
      articleRepository: articleRepository,
      readingProgressRepository: readingProgressRepository,
      vocabularyRepository: vocabularyRepository,
      favoriteRepository: favoriteRepository,
      statsRepository: statsRepository,
      syncEngine: syncEngine,
    );
  }
}
