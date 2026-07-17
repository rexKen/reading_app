import 'package:flutter/material.dart';

/// 启动/会话恢复期间的加载页：
/// - 全屏显示 flash.png（应用启动画面）
/// - 1.5s 后路由到 login 或主界面（由 go_router redirect 决定）
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 全屏背景图（fill 模式铺满）
          Positioned.fill(
            child: Image.asset(
              'assets/flash.png',
              fit: BoxFit.contain,
            ),
          ),
          // 底部小进度条（表明 app 在工作，不是卡死）
          const Positioned(
            left: 0,
            right: 0,
            bottom: 48,
            child: Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.blueAccent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
