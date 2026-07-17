import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:go_router/go_router.dart';

import '../../../app/di/app_dependencies.dart';
import '../../../models/article.dart';
import '../bloc/reading_progress_cubit.dart';

/// 文章详情页：Markdown 渲染 + 阅读进度跟踪 + 长按单词收藏。
class ArticleDetailPage extends StatelessWidget {
  const ArticleDetailPage({required this.articleId, super.key});

  final int articleId;

  @override
  Widget build(BuildContext context) {
    final deps = context.read<AppDependencies>();
    final authUser = deps.authRepository.currentUser;
    final userId = authUser?.id ?? 0;

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ReadingProgressCubit(
            repo: deps.readingProgressRepository,
            userId: userId,
            articleId: articleId,
            maxScrollExtent: 5000, // 初次占位，启动时根据布局刷新
          ),
        ),
      ],
      child: _DetailBody(
        articleId: articleId,
        articleStream: deps.articleRepository.watchArticleAsArticle(articleId),
        progressStream:
            deps.readingProgressRepository.watchOne(userId, articleId),
        favoriteStream:
            deps.favoriteRepository.watchIsFavorite(userId, articleId),
        // 把依赖传进去，避免 dispose 中异步使用 context
        deps: deps,
      ),
    );
  }
}

class _DetailBody extends StatefulWidget {
  const _DetailBody({
    required this.articleId,
    required this.articleStream,
    required this.progressStream,
    required this.favoriteStream,
    required this.deps,
  });

  final int articleId;
  final Stream<Article?> articleStream;
  final Stream<dynamic> progressStream;
  final Stream<bool> favoriteStream;
  final AppDependencies deps;

  @override
  State<_DetailBody> createState() => _DetailBodyState();
}

class _DetailBodyState extends State<_DetailBody> {
  final _scrollCtrl = ScrollController();
  Article? _article;
  bool _isFavorite = false;
  // 滚动到底部附近时显示「标记完成」按钮
  bool _showCompleteBtn = false;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    final cubit = context.read<ReadingProgressCubit>();
    cubit.updatePosition(_scrollCtrl.position.pixels);
    // 距离底部 < 200px 时显示「完成」按钮
    final max = _scrollCtrl.position.maxScrollExtent;
    final cur = _scrollCtrl.position.pixels;
    final shouldShow = max > 0 && max - cur < 200;
    if (shouldShow != _showCompleteBtn) {
      setState(() => _showCompleteBtn = shouldShow);
    }
  }

  /// 标记当前文章完成 → 入库 + 立即同步到服务端
  void _markComplete() {
    final cubit = context.read<ReadingProgressCubit>();
    final deps = widget.deps;
    cubit.markCompleted();
    // 立即触发同步（不等网络变化/下拉刷新/退出）
    // ignore: discarded_futures
    deps.syncEngine.syncNow();
    _snack('✅ 已标记为完成，已同步到云端');
  }

  @override
  void dispose() {
    // 退出页面前最后一次强制保存。注意：dispose 时 widget tree 已 deactive，
    // 不能再 context.read，要在 initState / didChangeDependencies 提前缓存依赖。
    final cubit = context.read<ReadingProgressCubit>();
    final syncEngine = widget.deps.syncEngine;
    unawaited(cubit.flush().then((_) {
      // ignore: discarded_futures
      syncEngine.syncNow();
    }));
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _back() async {
    // 退出时最后再触发一次 sync
    await context.read<ReadingProgressCubit>().flush();
    if (!mounted) return;
    // ignore: unawaited_futures
    context.read<AppDependencies>().syncEngine.syncNow();
    if (mounted) context.pop();
  }

  Future<void> _toggleFavorite() async {
    final deps = context.read<AppDependencies>();
    final userId = deps.authRepository.currentUser?.id ?? 0;
    await deps.favoriteRepository.toggle(userId, widget.articleId);
  }

  Future<void> _addVocabularyWord(String word) async {
    // 兼容旧路径：单词批量加，走 _addWordsBulk
    await _addWordsBulk(word);
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  /// AppBar ➕ 按钮：
  /// 1) 读系统剪贴板（用户在文章里长按选英文 → 复制 → 回到这）
  /// 2) 按空格分词 + 过滤出英文单词（去重、过滤标点、过滤中文/数字）
  /// 3) 弹 dialog 让用户确认要批量添加的词
  Future<void> _showAddWordDialog(BuildContext context) async {
    // 提供两种入口：① 读剪贴板 ② 手动输入
    // 先试读剪贴板
    final clip = await Clipboard.getData(Clipboard.kTextPlain);
    final clipText = clip?.text ?? '';

    if (!context.mounted) return;

    final ctrl = TextEditingController(text: clipText);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('添加生词（支持批量）'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (clipText.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '✓ 已从剪贴板读入（长按英文 → 拖选区 → 复制）',
                  style: TextStyle(color: Colors.green.shade700, fontSize: 12),
                ),
              ),
            TextField(
              controller: ctrl,
              autofocus: true,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: '英文单词，空格分隔',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '支持整段粘贴 → 自动按空格分词去重',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
            ),
            if (clipText.isEmpty) ...[
              const SizedBox(height: 6),
              Text(
                '操作步骤：\n'
                '1. 在文章里长按一个英文词\n'
                '2. 拖动选区到段尾\n'
                '3. 松手 → 菜单选「复制」\n'
                '4. 回到本 app 再点 ➕',
                style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 11),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () async {
              final text = ctrl.text.trim();
              Navigator.pop(ctx);
              if (text.isEmpty) return;
              await _addWordsBulk(text);
            },
            child: const Text('添加'),
          ),
        ],
      ),
    );
  }

  /// 批量加词：分词 → 过滤英文 → 去重 → 逐个 addWord → SnackBar 汇总
  Future<void> _addWordsBulk(String text) async {
    final deps = widget.deps;
    final userId = deps.authRepository.currentUser?.id ?? 0;
    if (userId == 0) {
      _snack('未登录');
      return;
    }
    // 分词 + 过滤
    // english word pattern
    final wordRe = RegExp(r"^[A-Za-z][A-Za-z'\-]*$");
    final tokens = text
        .split(RegExp(r'[\s,;.!?，。；、]+'))
        .map((w) => w.trim().toLowerCase())
        .where((w) => w.isNotEmpty)
        .where((w) => wordRe.hasMatch(w))
        .where((w) => w.length >= 2 && w.length <= 40)
        .toSet() // 去重
        .toList();
    if (tokens.isEmpty) {
      _snack('没有识别到英文单词');
      return;
    }

    int added = 0;
    int skipped = 0;
    for (final word in tokens) {
      final exists = await deps.vocabularyRepository.exists(userId, word);
      if (exists) {
        skipped += 1;
        continue;
      }
      await deps.vocabularyRepository.addWord(
        userId: userId,
        word: word,
        articleId: widget.articleId,
      );
      added += 1;
    }
    // 触发同步
    // ignore: discarded_futures
    deps.syncEngine.syncNow();
    // 清空剪贴板，避免下次进入时 dialog 仍显示旧文本
    await Clipboard.setData(const ClipboardData(text: ''));
    _snack('已添加 $added 个，跳过 $skipped 个已存在');
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Article?>(
      stream: widget.articleStream,
      builder: (ctx, snap) {
        final article = snap.data ?? _article;
        _article = article;
        if (article == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        // 恢复进度并启动 cubit 计时器
        return StreamBuilder<dynamic>(
          stream: widget.progressStream,
          builder: (_, progressSnap) {
            // 只在首次值时启动 cubit
            if (!_cubitStarted) {
              _cubitStarted = true;
              final p = progressSnap.data;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                context
                    .read<ReadingProgressCubit>()
                    .start(p); // p 可能为 null
              });
            }
            return Scaffold(
              appBar: AppBar(
                title: Text(
                  article.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: _back,
                ),
                actions: [
                  // 添加生词按钮（替代长按选词——flutter_markdown 不支持自定义选中菜单）
                  IconButton(
                    icon: const Icon(Icons.add_box_outlined),
                    tooltip: '添加生词',
                    onPressed: () => _showAddWordDialog(context),
                  ),
                  StreamBuilder<bool>(
                    stream: widget.favoriteStream,
                    initialData: _isFavorite,
                    builder: (_, fs) => IconButton(
                      icon: Icon(
                        fs.data == true ? Icons.favorite : Icons.favorite_border,
                        color: fs.data == true ? Colors.red : null,
                      ),
                      onPressed: _toggleFavorite,
                    ),
                  ),
                ],
              ),
              body: Markdown(
                controller: _scrollCtrl,
                padding: const EdgeInsets.all(16),
                selectable: true,
                data: article.content.isEmpty ? '# 正在加载内容…' : article.content,
                onTapLink: (text, href, title) {},
                // 渲染 markdown 内联图片：用 cached_network_image 占位
                imageBuilder: (uri, title, alt) {
                  // ignore: prefer_const_constructors
                  return Padding(
                    // ignore: prefer_const_constructors
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        uri.toString(),
                        fit: BoxFit.cover,
                        width: double.infinity,
                        // 高度让 Image 自己算
                        loadingBuilder: (_, child, progress) {
                          if (progress == null) return child;
                          return Container(
                            height: 160,
                            color: Colors.grey.shade200,
                            alignment: Alignment.center,
                            child: const CircularProgressIndicator(),
                          );
                        },
                        errorBuilder: (_, __, ___) => Container(
                          height: 160,
                          color: Colors.grey.shade200,
                          alignment: Alignment.center,
                          child: Text(
                            alt ?? '图片加载失败',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              // 滚动到底部附近时显示的「标记完成」浮动按钮
              floatingActionButton: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _showCompleteBtn ? 1.0 : 0.0,
                child: IgnorePointer(
                  ignoring: !_showCompleteBtn,
                  child: FloatingActionButton.extended(
                    onPressed: _markComplete,
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('标记完成'),
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // 标记 cubit 是否已启动
  bool _cubitStarted = false;
}
