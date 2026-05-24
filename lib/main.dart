import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'core/network/websocket_service.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';

/// 사용하는 라이브러리:
/// - Riverpod: 상태관리
/// - GoRouter: 라우팅
/// main: 각 라이브러리의 진입점.
void main() {
  FlutterError.onError = (d) {
    debugPrint('[Flutter Error] ${d.exceptionAsString()}');
    var stack = d.stack.toString().split('\n').take(20).join('\n');
    debugPrint('[Error Stack] $stack');
  };
  // TODO: Firebase 연동 시 아래 주석 해제 및 main()을 async로 변경
  // WidgetsFlutterBinding.ensureInitialized();
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // await FcmService.initialize();
  usePathUrlStrategy();

  /// WebSocket 연결 (앱 실행 최초 1회)
  WebSocketService.instance.connect();

  runApp(
    /// ProviderScope:
    /// Riverpod가 provider 값을 저장하기 위해 ProviderContainer를 생성함.
    /// 앱의 최상단에 위치. (MaterialApp을 감쌈)
    const ProviderScope(
      /// Riverpod가 관리할 provider(데이터)의 공간.
      child: ApsApp(),
    ),
  );
}

/// ApsApp - 앱 최상단 위젯:
/// - ConsumerWidget을 상속받는 위젯.
/// - StatelessWidget과 기본 속성은 같음.
class ApsApp extends ConsumerWidget {
  const ApsApp({super.key});

  /// build 함수에 `WidgetRef` 파라미터가 추가됨.
  /// -> 이 파라미터는 routerProvider 값을 꺼내 읽기 위함임.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    /// `ref.watch`: 라우터 상태(`routerProvider`)를 저장소에서 꺼냄.
    final router = ref.watch(routerProvider);

    /// `MaterialApp.router`: GoRouter에게 라우팅 위임.
    /// (자세한 정보는 `core/router/app_router.dart` 에서 확인)
    return MaterialApp.router(
      title: AppConstants.appName,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,

      /// 라우터 설정
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
