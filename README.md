# aps_service

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

---

# APS Frontend — Flutter 학습 커리큘럼 완주 기록

## 1주차 — Flutter Web 기초 + 프로젝트 구조

- Feature 기반 clean architecture 설계 (data / domain / presentation)
- `ProviderScope`, `ConsumerWidget` 개념
- `GoRouter` + `StatefulShellRoute.indexedStack`
  - Hash mode → Path mode 전환 (`base href="/"`)
  - `/login` Shell 밖 배치
  - `navigationShell.goBranch()` vs `go()` 차이
- `IndexedStack` — 탭 전환 시 위젯 상태 유지 원리
- `CLAUDE.md` 활용 — 세션 간 컨텍스트 복원

## 2주차 — Riverpod 상태관리

- `@riverpod` 어노테이션 + `build_runner` 코드 생성
- `.g.dart` 파일 구조 이해 (`$NotifierProvider`, `$FunctionalProvider`)
- `AsyncValue` — loading / data / error 3상태 처리 (`.when()`)
- `Notifier` — 동기 상태 변경 (`setFilter()`)
- `AsyncNotifier` — 비동기 상태 변경 (`refresh()` + `AsyncValue.guard`)
- 파생 provider (derived provider) — `ref.watch` 조합
- `ref.watch` vs `ref.read` 선택 기준
- `.notifier` / `.future` 수식어 사용 기준
- Riverpod 2.x → 3.x 마이그레이션 (`fooNotifierProvider` → `fooProvider`)

## 3주차 — 비동기 + 실시간 데이터

- `Future` vs `Stream` 차이
- `async*` / `yield` 문법
- `StreamProvider` + `AsyncValue.when()`
- 실시간 시계 (`clockProvider` — 1초마다 `DateTime.now()`)
- 실시간 설비 현황 (`equipmentStatusProvider` — 3초마다 랜덤 상태)
- `ref.onDispose` — 리소스 정리 등록
- `AutoDispose` 폐기 조건 — 구독자 0명일 때
- `IndexedStack`과 `onDispose` 미발동 관계 (Widget Inspector로 확인)
- Flutter DevTools — Logging 탭, Widget Inspector 활용
- `print` / `log` / `debugPrint` 차이 및 릴리즈 빌드 동작

## 4주차 — 웹 빌드 + 푸시 알림

- `flutter build web --release` (canvaskit 렌더러)
- `--pwa-strategy` deprecated 확인
- FCM 웹 푸시 구조 설계
  - `FcmService` — 권한 요청, 토큰 획득, foreground 핸들러
  - `web/firebase-messaging-sw.js` — 백그라운드 핸들러
  - `NotificationNotifier` — 알림 상태 관리
- Firebase 연동은 TODO로 보류 (실제 프로젝트 생성 시 활성화)

