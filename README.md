# reading_app（Flutter 端）

英语阅读学习 App 的移动端。

**回顶层**：[`D:\Flutter\project\README.md`](../README.md)

## 技术栈详解

| 依赖 | 版本 | 作用 | 选型理由 |
|---|---|---|---|
| **flutter** | 3.24+ | UI 框架 | 单一代码库跨 Android/iOS；Material 3 设计语言 |
| **bloc / flutter_bloc** | 8.1.6 | 状态管理 | 显式 state/event；bloc 8 用新事件 API，stream listener 必须 `add(internalEvent)` 而**不能**直接 emit |
| **drift / drift_flutter** | 2.20+ / 0.2.7 | 本地数据库 | SQLite ORM；编译期 SQL 类型检查；BLoC 完美搭档 |
| **dio** | 5.7 | HTTP 客户端 | interceptor 链；Custom 401 refresh 拦截器 |
| **go_router** | 14.8 | 路由 | 嵌套路由（StatefulShellRoute 4 tab）+ 全局 redirect 鉴权 |
| **flutter_secure_storage** | 9.2 | Token 存储 | Keychain/Keystore 加密 |
| **connectivity_plus** | 6.1 | 网络监听 | 触发 SyncEngine.syncNow() |
| **freezed / json_serializable** | 2.5 / 6.9 | 数据模型 | 不可变 model + 自动 fromJson/toJson |
| **flutter_markdown** | 0.7.7 | 文章渲染 | Markdown 文本 + 图片（picsum 占位） |
| **equatable** | 2.0 | 值对象 | Bloc/Cubit state 必须 ==  |
| **intl** | 0.19 | 日期格式化 | i18n 准备 |

### 主动**没**用
- **retrofit_generator**：因 build_runner 与 freezed 2.x 版本冲突，改用纯 dio 手写 API
- **get_it**：AppDependencies 手动注入已够用，不引第三方 DI 容器
- **freezed 3.x**：还在 beta，引入了 breaking change
- **riverpod / provider**：题目允许但 BLoC 更接近参考项目 panzhang 的风格
- **build_runner 全套生成**：仅 drift + freezed + json_serializable；不引 retrofit_generator

---

## 目录结构

```
reading_app/
├── lib/
│   ├── main.dart                      # 入口
│   ├── bootstrap.dart                 # 初始化 AppDependencies
│   │
│   ├── app/                           # 应用根 + 全局配置
│   │   ├── view/app.dart              # MaterialApp.router
│   │   ├── di/app_dependencies.dart   # DI 容器（所有 Repository / Service）
│   │   ├── bloc/app_bloc.dart         # 全局登录态 + 路由 redirect
│   │   └── routes/
│   │       ├── app_router.dart        # go_router 配置
│   │       └── app_routes.dart        # 路由常量
│   │
│   ├── core/                          # 跨业务可复用
│   │   ├── database/                  # Drift 本地数据库
│   │   │   ├── app_database.dart      # @DriftDatabase + 7 张表 + 6 DAO
│   │   │   ├── tables.dart            # 表 schema 定义
│   │   │   └── daos/                 # 6 个 DAO（user/article/vocab/favorite/progress/sync）
│   │   ├── network/                   # dio + JWT 拦截器
│   │   │   ├── api_service.dart       # 9 个端点封装
│   │   │   ├── dio_client.dart        # 单例 Dio
│   │   │   ├── auth_interceptor.dart  # 401 自动 refresh
│   │   │   ├── api_config.dart        # baseUrl（10.0.2.2 / 局域网 IP / localhost）
│   │   │   └── token_store.dart       # SecureStorage 抽象接口
│   │   ├── storage/
│   │   │   └── secure_token_store.dart # 实现
│   │   ├── sync/
│   │   │   └── sync_engine.dart        # last-write-wins 同步引擎
│   │   ├── constants/
│   │   │   └── app_constants.dart     # 同步表名/操作类型/状态枚举
│   │   └── theme/
│   │       └── app_theme.dart         # Material 3 + 难度色板
│   │
│   ├── models/                        # 自由数据模型（freezed）
│   │   ├── article.dart / favorite.dart / reading_progress.dart
│   │   ├── user.dart / stats_summary.dart / vocabulary_item.dart
│   │   └── models.dart                # barrel
│   │
│   ├── repositories/                  # 业务仓储（连接 bloc ↔ dao/api）
│   │   ├── auth_repository.dart
│   │   ├── article_repository.dart    # fetchAndCacheArticles + watchArticlesAsArticles
│   │   ├── reading_progress_repository.dart
│   │   ├── vocabulary_repository.dart
│   │   ├── favorite_repository.dart
│   │   └── stats_repository.dart      # 远端 + 本地 fallback
│   │
│   ├── features/                      # 业务模块（按屏分）
│   │   ├── splash/                   # 启动页（全屏 flash.png）
│   │   ├── auth/
│   │   │   ├── cubit/auth_cubit.dart
│   │   │   └── view/{login,register}_page.dart
│   │   ├── home/view/home_page.dart    # 4 tab 底部导航
│   │   ├── articles/
│   │   │   ├── bloc/articles_bloc.dart
│   │   │   ├── bloc/reading_progress_cubit.dart  # 30s tick + flush
│   │   │   ├── view/articles_page.dart
│   │   │   ├── view/article_detail_page.dart      # Markdown + ➕生词+完成FAB
│   │   │   └── widgets/{article_card,article_filter_bar}.dart
│   │   ├── vocabulary/
│   │   │   ├── cubit/vocabulary_cubit.dart
│   │   │   └── view/vocabulary_page.dart
│   │   ├── favorites/
│   │   │   ├── cubit/favorites_cubit.dart
│   │   │   └── view/favorites_page.dart
│   │   └── stats/
│   │       ├── cubit/stats_cubit.dart
│   │       └── view/stats_page.dart
│   │
│   └── widgets/                       # 跨业务 widget（脚手架生成的 VocabXxxCard 在这里）
│
├── android/                          # Android 平台
│   └── app/src/main/
│       ├── AndroidManifest.xml       # 加了 usesCleartextTraffic="true"
│       ├── res/drawable/launch_image.png  # 启动页用 flash.png
│       └── res/mipmap-*/ic_launcher.png  # 5 个密度都用 reading.png
│
├── assets/
│   ├── reading.png                    # app icon 源图
│   └── flash.png                      # 启动页源图
│
├── tools/
│   ├── scaffold.py                    # CLI 脚手架
│   ├── README.md                      # 脚手架使用文档
│   └── templates/                     # 4 类模板
│
└── pubspec.yaml                      # 依赖
```

---

## 关键设计模式

### 1. Drift 表命名约定
所有表用 `@DataClassName('XxxRow')` 重命名（避免与 freezed 模型同名）：
```dart
@DataClassName('ArticleRow')
class Articles extends Table { ... }
// 生成 ArticleRow（不是 Article），与 models/article.dart 的 Article 不冲突
```

### 2. SyncEngine 增量同步
- 表名常量在 `app_constants.dart`
- pull 写入本地用 `INSERT OR REPLACE` (Drift `insertOnConflictUpdate`)
- 冲突解决：`max(existing, server)` —— 防止服务端 0 覆盖本地累计

### 3. BLoC stream emit 规则（重要）
**bloc 8 不允许 stream listener 内直接 emit**（会触发 `_isCompleted` 断言）。**派发内部 event**：
```dart
// BAD
.listen((items) => emit(state.copyWith(articles: items)));

// GOOD
.on<ArticlesSubscribed>(_onSubscribed);
on<_ArticlesLocalUpdated>(_onLocalUpdated);
listen((items) => add(_ArticlesLocalUpdated(items)));
```

### 4. Repository = Drift watch + dio API 双数据源
- UI **永远**只读 Drift watch（离线可用）
- fetchAndCacheArticles 拉远端 + upsert 本地
- 上拉增量 last-write-wins：`max(existing, server)` 字段
- `replaceAll` 参数：`fetchAndCacheArticles(page: 1, replaceAll: true)` vs `fetchAndCacheArticles(page: 2, replaceAll: false)`

### 5. AppDependencies DI 容器（不引 get_it）
```dart
class AppDependencies {
  final AppDatabase database;
  final ApiService api;
  final AuthRepository authRepository;
  final ArticleRepository articleRepository;
  // ... 9 个 Repository / Service
}

// 在 _AppState.build() 通过 MultiRepositoryProvider 注入
MultiRepositoryProvider(
  providers: [
    RepositoryProvider<AppDependencies>.value(value: deps),
    RepositoryProvider<ApiService>.value(value: deps.api),
    ...
  ],
  child: MaterialApp.router(...),
)
```

---

## 已知技术债

### 中优先级
1. **累计阅读时长 delta 算法**：`ReadingProgressCubit._flush` 用 `delta = cumulative - lastPersisted`（已修之前指数累加 bug）。但锁屏/挂起场景下 `lastTick` 跨度过大会算成「几小时」——可加 `min(delta, 60)` 限幅
2. **dio cleartext 流量**：Android 9+ 默认禁明文 HTTP。已在 `AndroidManifest.xml` 设 `usesCleartextTraffic="true"`（仅 debug）。生产应该用 HTTPS
3. **sync_queue 没 TTL**：客户端表无限增长。生产应加 7 天后清理 cron

### 低优先级
4. **长按选词**：「复制+粘贴」两步走。flutter_markdown 的 `Markdown` widget 不可定制选区菜单，要换 `Text.rich + SelectableRegion + contextMenuBuilder` 才能真正"长按添加"
5. **Markdown 图片 lazy loading**：同时加载 14 张 picsum 慢。加 `cached_network_image` + 视口内 lazy
6. **dio logger 默认关闭**（避免输入卡顿）。debug 用 `--dart-define=DIO_LOG=true`
7. **Pull 触发器不完整**：`connectivity_plus` 只在网络变化时触发，**不**在「应用恢复前台」时触发。生产应加 `WidgetsBindingObserver.didChangeAppLifecycleState` 钩子
8. **`favorites` pull 用 article_id 找已有行**（`serverId` 是 NULL），但 Flutter 端服务器返回的 favorites 缺 `id` 字段（mock_data 没设置），导致 fav pull 失效。生产需要 `SyncService.push` 时返回 fav 的服务端 `id`

### 极低优先级
9. **drift web 不支持**：用 `drift_flutter + sqlite3_flutter_libs` 走原生库，Chrome 上跑不动
10. **iOS 图标和启动页没改**：`ios/` 还是 Flutter 默认占位（`AppIcon.appiconset`、`LaunchImage.imageset`）

---

## 测试与质量

```bash
# 静态分析（0 错误 + 部分 warning 待清）
flutter analyze

# 单元测试（基础）
flutter test

# 集成测试（UI 流程，作业时间紧未写）
# driver/integration_test/
```

未来要加：
- bloc_test：mock repository 测 Cubit state 流转
- mocktail：mock dio + drift
- patrol：端到端 e2e（`patrol test`）
