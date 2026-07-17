import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../../models/reading_progress.dart';
import '../../../repositories/reading_progress_repository.dart';

/// 阅读进度跟踪：
/// - start() 启动 30s 定时器，自动把累计时长入账
/// - updatePosition() 滚动时实时记录 last_position / completion_rate
/// - 退出 / 页面 dispose 时 flush() 最后一次保存
class ReadingProgressCubit extends Cubit<void> {
  ReadingProgressCubit({
    required ReadingProgressRepository repo,
    required this.userId,
    required this.articleId,
    required this.maxScrollExtent,
    this.flushInterval = const Duration(seconds: 30),
  })  : _repo = repo,
        super(null);

  final ReadingProgressRepository _repo;
  final int userId;
  final int articleId;
  final int maxScrollExtent; // 文章可视总高度，像素

  final Duration flushInterval;

  int _lastPosition = 0;
  double _completionRate = 0;
  int _cumulativeReadSeconds = 0;
  // 已持久化到数据库的累计值（用于下次 flush 计算真正的 delta）
  int _lastPersistedSeconds = 0;
  bool _isCompleted = false;
  Timer? _timer;
  DateTime? _lastTick;
  StreamSubscription<ReadingProgressEntity?>? _sub;

  /// 启动定时器与远端历史进度恢复
  void start(ReadingProgressEntity? existing) async {
    if (existing != null) {
      _lastPosition = existing.lastPosition;
      _completionRate = existing.completionRate;
      _cumulativeReadSeconds = existing.totalReadTime;
      _lastPersistedSeconds = existing.totalReadTime;
      _isCompleted = existing.isCompleted;
    }
    _lastTick = DateTime.now();
    _timer = Timer.periodic(flushInterval, (_) => _flush(nowTick: true));
  }

  /// UI 滚动时调用：`position` 是 ScrollController position.pixels
  void updatePosition(double position) {
    _lastPosition = position.round();
    if (maxScrollExtent > 0) {
      _completionRate = (position / maxScrollExtent).clamp(0.0, 1.0) * 100.0;
      if (_completionRate >= 95) {
        _isCompleted = true;
      }
    }
  }

  /// 用户主动点「标记完成」按钮：立即把 is_completed=true 写库并触发同步
  void markCompleted() {
    _isCompleted = true;
    _completionRate = 100.0;
    _lastPosition = maxScrollExtent.round();
    // 异步 flush（不 await，让 UI 立即响应）
    _flush(nowTick: false);
  }

  /// 页面退出 / dispose 前：做最后一次强制保存（++30s tick 内的 diff）
  Future<void> flush() async {
    await _flush(nowTick: false);
    _timer?.cancel();
    await _sub?.cancel();
  }

  Future<void> _flush({required bool nowTick}) async {
    if (_lastTick != null) {
      // 累加实际经过的秒数（与 tick 无关）
      final diff = DateTime.now().difference(_lastTick!).inSeconds;
      _cumulativeReadSeconds += diff;
      _lastTick = DateTime.now();
    }
    // 计算本次相对上次持久化的真实 delta（修复之前的指数累加 bug）
    final delta = _cumulativeReadSeconds - _lastPersistedSeconds;
    if (delta < 0) {
      // 异常保护：累计比上次小（理论不会），不写入
      _lastPersistedSeconds = _cumulativeReadSeconds;
      return;
    }
    if (_lastPosition == 0 &&
        _completionRate == 0 &&
        delta == 0) {
      return;
    }
    await _repo.saveProgress(
      userId: userId,
      articleId: articleId,
      lastPosition: _lastPosition,
      completionRate: _completionRate,
      // 传真正的增量 delta，DAO 里再 +_lastPersistedSeconds
      addedReadTime: delta,
      isCompleted: _isCompleted,
    );
    _lastPersistedSeconds = _cumulativeReadSeconds;
  }
}
