# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Platform Target

- Primary: Flutter Web
- Future (not confirmed): Android / iOS
- Not planned: Desktop (Linux, Windows, macOS)

## Commands

```bash
# Run app (choose a target)
flutter run -d chrome          # web
flutter run -d linux           # Linux desktop
flutter run                    # connected device / emulator

# Analyze & lint
flutter analyze

# Test
flutter test                    # all tests
flutter test test/widget_test.dart  # single file

# Code generation (required when adding/modifying @riverpod annotations)
dart run build_runner build --delete-conflicting-outputs
dart run build_runner watch --delete-conflicting-outputs
```

## Current Status (2026-05-24)

### Entry Point (main.dart)
- `FlutterError.onError` 전역 핸들러 등록 — `exceptionAsString()` + stack trace 최대 20줄 `debugPrint`
- `usePathUrlStrategy()` — Path URL 전략 활성화
- `WebSocketService.instance.connect()` — **앱 시작 시 1회 직접 호출** (WebSocket 생명주기를 main이 전담; provider에서 별도 connect/disconnect 호출 없음)
- `ProviderScope` → `ApsApp`(ConsumerWidget) → `MaterialApp.router`

### Network Layer
- `dio: ^5.8.0+1` 추가; `web_socket_channel: ^3.0.0` 추가
- `ApiClient` at `core/network/api_client.dart`
  — Dio 싱글톤 (`ApiClient.instance.dio`); `baseUrl: http://localhost:8000`
  — `connectTimeout: 5s`, `receiveTimeout: 10s`
  — `_AuthInterceptor`: 요청 시 `TokenStorage.get()`으로 Bearer 토큰 헤더 자동 추가; 401 응답 시 토큰 삭제 + TODO: GoRouter 연결 후 `/login` 리다이렉트
  — `_LogInterceptor`: 요청 URL·응답 상태코드·에러 응답 `debugPrint`
- `TokenStorage` at `core/network/token_storage.dart`
  — 메모리 기반; `save()` / `get()` / `clear()` static 메서드
- `ApiException` at `core/network/api_exception.dart`
  — `statusCode`, `message` 필드; `ApiException.fromDioException(e)` 팩토리로 DioExceptionType별 한국어 메시지 변환
- `WebSocketService` at `core/network/websocket_service.dart`
  — 싱글톤 (`WebSocketService.instance`); `connect()` / `disconnect()`
  — `ws://localhost:8000/ws` 연결; `stream: Stream<Map<String, dynamic>>` — 수신 JSON 파싱 노출
  — 재연결: `_shouldReconnect` 플래그 + `_onDisconnected()` → 3초 후 `_doConnect()` 재시도
  — `StreamController.broadcast()` 유지 — 재연결 시에도 동일 스트림 사용

### Auth (API 연동 완료)
- `User` model at `auth/domain/models/user.dart`
  — fields: `id(int)`, `email(String)`; `fromJson()` 포함
- `AuthRepository` at `auth/data/auth_repository.dart`
  — `login(email, password)`: `POST /auth/login` → `access_token(String)` 반환
  — `register(email, password)`: `POST /auth/register` → `User` 반환
  — 모든 메서드: `DioException → ApiException.fromDioException(e)`
- `AuthNotifier` at `auth/presentation/providers/auth_provider.dart`
  — `Notifier<bool>`; `build()`: `TokenStorage.get() != null`
  — `login(email, password)`: `AuthRepository().login()` → `TokenStorage.save(token)` → `state = true`; 실패 시 `ApiException` rethrow
  — `logout()`: `TokenStorage.clear()` → `state = false`
- `LoginScreen` at `auth/presentation/screens/login_screen.dart`
  — `ConsumerStatefulWidget`; email + password `TextFormField` with required validation
  — `_isLoading` 상태로 버튼/필드 비활성화; 실패 시 `SnackBar` 에러 표시
  — 성공 시 `GoRouter.of(context).go('/dashboard')`

### Dashboard (API 연동 완료)
- `DashboardKpi` model at `dashboard/domain/models/dashboard_kpi.dart`
  — fields: `totalOrders(int)`, `inProgress(int)`, `delayed(int)`, `equipmentUtilization(double)`
  — `fromJson()`: snake_case 키 (`total_orders`, `in_progress`, `delayed`, `equipment_utilization`)
- `DashboardRepository` at `dashboard/data/dashboard_repository.dart`
  — `getKpi()`: `GET /dashboard/kpi` → `DashboardKpi`
- `dashboardKpisProvider`: `FutureProvider<DashboardKpi>` — `DashboardRepository().getKpi()`
- `_KpiRow`: `ConsumerWidget`, watches `dashboardKpisProvider`; 4개 필드를 KpiCard에 직접 매핑
- `_OrdersTable`: `ConsumerWidget`, watches `orderListProvider`; 최근 5건 표시; **`Table` 위젯 사용** (`DataTable` 아님) — `FlexColumnWidth`로 컬럼 비율 제어
- `_EquipmentStatusCard`: `ConsumerWidget`, watches `equipmentStatusProvider` (WebSocket 실시간)
- `clockProvider`: `StreamProvider`, yields `DateTime.now()` every 1 s → shown in `_SectionHeader`
- `KpiCard` at `presentation/widgets/kpi_card.dart`
- `equipmentStatusProvider` at `dashboard/presentation/providers/equipment_status_provider.dart`
  — `@riverpod Stream<List<Equipment>>`; WebSocket 연결/해제는 **main.dart가 전담** (provider 내 connect/disconnect 없음)
  — 초기값: `await ref.read(equipmentListProvider.future)` (REST API 완료 후 목록)
  — `type == "equipment_updated"` 수신 시 해당 id 설비 상태 교체 후 yield

### Routing (인증 가드 추가)
- `StatefulShellRoute.indexedStack`: `AppShell` + 5 branches (IndexedStack keeps all tabs alive)
- Path mode enabled (`base href="/"`)
- `/login` outside Shell; `NavigationRail` driven by `navigationShell.currentIndex`
- `_AuthRouterNotifier(ChangeNotifier)`: `ref.listen(authProvider, ...)` → `notifyListeners()`
- `GoRouter.refreshListenable`: `_AuthRouterNotifier` 인스턴스
- `redirect`: 미로그인 + `/login` 외 경로 → `/login`; 로그인 + `/login` → `/dashboard`
- `initialLocation`: `/login`

### Orders (API 연동 완료)
- `Order` + `OrderStatus` enum (`scheduled / inProgress / completed / delayed`)
  — `OrderStatusJson` extension: `toJson()` (enum `.name` 그대로 사용); `fromString()`은 제거됨 — `OrderStatus.values.byName()` 직접 사용
  — `Order.fromJson()`: JSON 키 `item_name` (snake_case) → `itemName`
  — `Order.toJson()`: `item_name`, `quantity`, `status` 필드 포함
  — `Order.copyWith()`: `id`, `itemName`, `quantity`, `status` 선택적 오버라이드
- `OrderRepository` at `orders/data/order_repository.dart`
  — `getAll({String? status})`: `GET /orders?status={status}` (쿼리파라미터 선택적)
  — `getById(String id)`: `GET /orders/{id}`
  — `create(Order o)`: `POST /orders`
  — `update(Order o)`: `PUT /orders/{id}`
  — `delete(String id)`: `DELETE /orders/{id}`
  — 모든 메서드: `DioException → ApiException.fromDioException(e)`
- `orderListProvider`: `AsyncNotifier` — `build()` → `_setSubscriptionWebSocket()` + `_repo.getAll()`; `refresh()` → `ref.invalidateSelf() + await future`
  — WebSocket 구독이 별도 provider 없이 `build()` 내 `_setSubscriptionWebSocket()`으로 통합됨 (`order_socket_listener_provider.dart` 삭제됨)
  — `type == "order_updated"` WebSocket 수신 시 해당 id 주문 인플레이스 교체 → `AsyncData` 갱신
- `OrderFilterNotifier`: initial state `OrderFilter.all`; `setFilter()` method
- `filteredOrdersProvider`: `ref.watch(orderListProvider.future)`로 파생 — 클라이언트 사이드 필터링
- `OrdersScreen`: filter buttons + `DataTable` + refresh `IconButton`; `_OrderTable`이 `filteredOrdersProvider.when()` 처리
  — `_StatusBadge`: `StatelessWidget`; `PopupMenuButton<OrderStatus>` 드롭다운으로 상태 선택; 선택 시 `OrderRepository().update()` 직접 호출; UI 자동 갱신은 WebSocket `order_updated` 이벤트 의존
  — 낙관적 업데이트(즉시 로컬 반영 → API 호출 → 실패 시 롤백) TODO 주석으로 보존

### Resources (Equipment Management — API 연동 완료)
- `Equipment` + `EquipmentStatus` enum at `resources/domain/models/equipment.dart`
  — fields: `id(String)`, `name`, `category(String)`, `status`; `copyWith()` / `toString()` 포함
  — `EquipmentStatusJson` extension 제거됨 — `status.name` / `EquipmentStatus.values.byName()` 직접 사용
  — `Equipment.fromJson()` / `Equipment.toJson()`: JSON 키 camelCase; `toJson()`에서 `id` 제외(서버 생성)
  — `EquipmentCreate` DTO 클래스 분리: `name`, `category`, `status` 필드; `toJson()` 포함; 생성 요청 시 사용
- `EquipmentRepository` at `resources/data/equipment_repository.dart`
  — `getAll()`: `GET /equipment`
  — `getById(String id)`: `GET /equipment/{id}`
  — `create(EquipmentCreate c)`: `POST /equipment` (기존 `Equipment` → `EquipmentCreate` DTO로 변경)
  — `update(Equipment e)`: `PUT /equipment/{id}`
  — `delete(String id)`: `DELETE /equipment/{id}`
  — 모든 메서드: `DioException → ApiException.fromDioException(e)`
- `EquipmentListNotifier` at `presentation/providers/equipment_list_provider.dart`
  — `AsyncNotifier<List<Equipment>>`; `build()` → `_setSubscriptionSocket()` + `_repo.getAll()`
  — WebSocket 구독 (`_setSubscriptionSocket()`): `equipment_created` → 목록 추가; `equipment_updated` → id 교체; `equipment_deleted` → id 제거; `ref.onDispose`로 구독 해제
  — `addEquipment(EquipmentCreate c)` / `updateEquipment(Equipment e)` / `deleteEquipment(String id)`: repository 호출 후 `ref.invalidateSelf() + await future`
- `ResourcesScreen`: `_Header` + `_EquipmentTable` + `_StatusBadge` 위젯으로 분리
  — `_Header`: 설비 추가 버튼 → `showDialog<EquipmentCreate>` → `addEquipment(result)`
  — `_EquipmentTable`: DataTable; 수정 버튼 → `showDialog<Equipment>` → `updateEquipment(result)`; 삭제 버튼 → `_confirmDelete()` → `deleteEquipment(id)`
  — `_StatusBadge(status)`: 가동중(green)/정지(red)/점검(orange) Container + border 뱃지
- `EquipmentDialog` at `presentation/widgets/equipment_dialog.dart`
  — `equipment: null` → add 모드 (`EquipmentCreate` 반환), `equipment: e` → edit 모드 (`Equipment.copyWith` 반환)
  — 필드: 설비명, 종류(TextFormField), 상태(DropdownButtonFormField<EquipmentStatus>)
  — id generation 로직 제거됨 (서버가 id 생성); 필수 필드 검증; `Navigator.pop(context, result)`
  — `existingEquipments` 파라미터 유지 (향후 중복 검사 용도)
- `ScheduleScreen`: `equipmentListProvider.asData?.value ?? []` 로 장비 목록 참조 (로딩 중 빈 Gantt)

### Schedule (API 연동 완료)
- `ScheduleEntry` model at `schedule/domain/models/schedule_entry.dart`
  — fields: `id`, `orderId`, `equipmentId`, `startTime(DateTime)`, `endTime(DateTime)`, `itemName`
  — `fromJson()`: snake_case 키 (`order_id`, `equipment_id`, `start_time`, `end_time`, `item_name`); `DateTime.parse()`
  — `toJson()`: 동일 snake_case 키; `id` 제외(서버 생성)
  — `copyWith()`: 모든 6개 필드 선택적 오버라이드
  — `ScheduleEntryCreate` DTO 클래스 분리: `id` 없는 생성용; `toJson()` 포함
- `ScheduleRepository` at `schedule/data/schedule_repository.dart`
  — `getAll({String? equipmentId})`: `GET /schedule?equipment_id={id}`
  — `getById(String id)`: `GET /schedule/{id}`
  — `create(ScheduleEntryCreate c)`: `POST /schedule` (기존 `ScheduleEntry` → `ScheduleEntryCreate` DTO로 변경)
  — `update(ScheduleEntry e)`: `PUT /schedule/{id}`
  — `delete(String id)`: `DELETE /schedule/{id}`
  — 모든 메서드: `DioException → ApiException.fromDioException(e)`
- `ScheduleNotifier` at `presentation/providers/schedule_provider.dart`
  — `AsyncNotifier<List<ScheduleEntry>>`; `build()` async → `_setSubscriptionWebSocket()` + `_repo.getAll()`
  — WebSocket: `schedule_created` → 목록 추가; `schedule_updated` → id 교체; `schedule_deleted` → id 제거; `ref.onDispose`로 구독 해제
  — WebSocket 연결/해제는 **main.dart가 전담** (provider 내 connect/disconnect 없음)
  — `refresh()` / `addEntry(ScheduleEntryCreate)` / `updateEntry()` / `deleteEntry()`: repository 호출 후 `ref.invalidateSelf() + await future`
- `ScheduleDialog` at `presentation/widgets/schedule_dialog.dart` (신규)
  — `StatefulWidget`; `equipments`, `orders` 파라미터
  — 설비 드롭다운, 오더 드롭다운, 시작·종료 시간 `TextFormField` (`HH:mm` 형식)
  — 유효성 검사: 필수 필드, `HH:mm` 파싱, 종료 > 시작; `_save()` → `ScheduleRepository().create()` 직접 호출 + `Navigator.pop()`
- `ScheduleScreen`: `scheduleAsync.when(loading/error/data)` 처리; 헤더에 추가(+) / 새로고침 버튼
  — `ref.watch(orderListProvider)` + `ref.watch(equipmentListProvider)` 모두 구독
  — `GestureDetector(onTapUp)` → `_hitTestEntry()` 로 블록 역산: y→설비행, x→분단위(1px=1min)
  — `GestureDetector(onLongPress)`: `// TODO: 스케줄 수정`
  — 블록 클릭 시 `_showEntryDetail()` — `AlertDialog`로 오더번호·품목명·설비명·시작·종료시간 표시; 전체 클릭으로 닫기
  — `_showEntryDetail` actions: [삭제] TextButton(`colorScheme.error`) → 확인 AlertDialog → [취소](confirmContext.pop) / [삭제](`ScheduleRepository().delete(entry.id)` 직접 호출 → confirmContext.pop → dialogContext.pop)
  — ⚠️ 삭제 시 `scheduleProvider.notifier.deleteEntry()` 대신 Repository 직접 호출 — provider 상태는 WebSocket `schedule_deleted` 이벤트로 갱신 의존
- `GanttPainter` at `presentation/widgets/gantt_painter.dart`
  — `CustomPainter`; constants: `kHourWidth=60`, `kRowHeight=56`, `kTimeAxisHeight=40`
  — draws time axis (00:00–23:00), row dividers, and colour-coded order blocks
  — block colour: `orderId.hashCode % 5` → blue/green/orange/purple/teal
  — x축 좌표계: 1px = 1분 (startMin = hour×60 + minute 그대로 pixel 사용)

### Reports (API 연동 완료)
- `EquipmentUtilization` / `DailyOrders` / `ReportsSummary` models at `reports/domain/models/reports_summary.dart`
  — `EquipmentUtilization`: `name(String)`, `utilization(double)`
  — `DailyOrders`: `date(String)`, `count(int)`
  — `ReportsSummary`: `orderStatusDistribution(Map<String,int>)`, `equipmentUtilization(List<EquipmentUtilization>)`, `dailyOrders(List<DailyOrders>)`
  — `fromJson()`: snake_case 키 (`order_status_distribution`, `equipment_utilization`, `daily_orders`)
- `ReportsRepository` at `reports/data/reports_repository.dart`
  — `getSummary()`: `GET /reports/summary` → `ReportsSummary`
  — `DioException → ApiException.fromDioException(e)`
- `reportsSummaryProvider`: `@riverpod Future<ReportsSummary>` — `ReportsRepository().getSummary()`
  — `Timer.periodic(30분)` → `ref.invalidateSelf()` 자동 갱신; `ref.onDispose(timer.cancel)`
- `ReportsScreen`: `ConsumerStatefulWidget`; `_isExpanded` bool toggles daily-orders chart
  — top row: `OrderStatusChart` (left, `Expanded`) + `EquipmentUtilizationChart` (right, `Expanded`)
  — "Show daily trend ▼" `TextButton` → `AnimatedSize` expands `DailyOrdersChart`
- `OrderStatusChart` at `presentation/widgets/order_status_chart.dart`
  — `ConsumerWidget`; `PieChart` donut; `orderStatusDistribution` 맵 기반 (scheduled/inProgress/completed/delayed)
- `EquipmentUtilizationChart` at `presentation/widgets/equipment_utilization_chart.dart`
  — `ConsumerWidget`; `BarChart`; `equipmentUtilization` 리스트 기반; bar colour: ≥ 80 % green, 60–79 % orange, < 60 % red
- `DailyOrdersChart` at `presentation/widgets/daily_orders_chart.dart`
  — `ConsumerWidget`; `LineChart`; `dailyOrders` 리스트 기반; x축 날짜 `MM/DD` 파싱
- 세 차트 모두 `reportsSummaryProvider` 공유 (API 호출 1회); `AsyncValue.when(loading/error/data)` 처리

### Notifications (FCM — structure only, Firebase not yet connected)
- `FcmService` at `core/services/fcm_service.dart` — `initialize()` stubbed with TODO comments
- `NotificationNotifier` at `shared/providers/notification_provider.dart`
  — state: `List<String>`; methods: `addNotification()`, `clearNotifications()`
- `web/firebase-messaging-sw.js` — background handler stub
- Firebase packages excluded from `pubspec.yaml` until project is created

### Build
- `flutter build web --release` confirmed (18.4 s, ~36 MB)
- Renderer: `canvaskit` (default, suitable for dashboard UI)
- `--pwa-strategy` deprecated — avoid; manage Service Worker manually if PWA needed

### Riverpod
- Version: `flutter_riverpod ^3.3.1`
- Key concepts: `AsyncValue`, `StreamProvider`, `Notifier`, `AsyncNotifier`,
  derived providers, `ref.watch` / `ref.read` / `.notifier` / `.future`, `ref.onDispose`,
  AutoDispose lifecycle
- Active providers: `routerProvider`, `authProvider`, `dashboardKpisProvider`, `clockProvider`,
  `orderListProvider`, `orderFilterProvider`, `filteredOrdersProvider`, `notificationProvider`,
  `equipmentListProvider`, `scheduleProvider`, `reportsSummaryProvider`, `equipmentStatusProvider`

## Architecture

```
lib/
  main.dart              # FlutterError.onError 전역 핸들러; WebSocketService.connect() 1회 호출; ProviderScope → ApsApp (ConsumerWidget)
  core/
    constants/           # AppConstants
    router/              # GoRouter → routerProvider; StatefulShellRoute.indexedStack; _AuthRouterNotifier; redirect guard
    services/            # FcmService (FCM stub)
    theme/               # AppTheme.light / .dark (Material 3, seed #1565C0)
    network/             # ApiClient (Dio singleton), TokenStorage, ApiException, WebSocketService
    utils/               # (reserved)
    widgets/             # AppShell
  features/
    auth/                # API 연동 완료
      data/              # AuthRepository (login, register)
      domain/models/     # User (id, email, fromJson)
      presentation/
        providers/       # authProvider (AuthNotifier, bool state)
        screens/         # LoginScreen (ConsumerStatefulWidget, isLoading, SnackBar)
    dashboard/           # API 연동 완료
      data/              # DashboardRepository (getKpi)
      domain/models/     # DashboardKpi (fromJson, snake_case), KpiData (미사용)
      presentation/
        providers/       # dashboardKpisProvider (FutureProvider<DashboardKpi>), clockProvider, equipmentStatusProvider (StreamProvider, WebSocket)
        screens/         # DashboardScreen (orders/equipment API 연동, 설비현황 WebSocket 실시간)
        widgets/         # KpiCard
    orders/              # API 연동 완료
      data/              # OrderRepository (CRUD, getAll?status=)
      domain/models/     # Order (fromJson/toJson, item_name snake_case), OrderStatus
      presentation/
        providers/       # orderListProvider (AsyncNotifier, WebSocket 구독 통합), orderFilterProvider, filteredOrdersProvider
        screens/         # OrdersScreen (_StatusBadge StatelessWidget, PopupMenuButton 상태변경, 낙관적 업데이트 TODO)
    reports/             # API 연동 완료
      data/              # ReportsRepository (getSummary → GET /reports/summary)
      domain/models/     # ReportsSummary, EquipmentUtilization, DailyOrders (fromJson, snake_case)
      presentation/
        providers/       # reportsSummaryProvider (FutureProvider<ReportsSummary>)
        screens/         # ReportsScreen (ConsumerStatefulWidget, expand/collapse)
        widgets/         # OrderStatusChart, EquipmentUtilizationChart, DailyOrdersChart (ConsumerWidget)
    resources/           # API 연동 완료
      data/              # EquipmentRepository (CRUD; create는 EquipmentCreate DTO 사용)
      domain/models/     # Equipment (fromJson/toJson/copyWith/toString), EquipmentCreate DTO, EquipmentStatus
      presentation/
        providers/       # equipmentListProvider (AsyncNotifier, CRUD; addEquipment는 EquipmentCreate 파라미터)
        screens/         # ResourcesScreen (_Header/_EquipmentTable/_StatusBadge 분리, 수정/삭제 확인 다이얼로그)
        widgets/         # EquipmentDialog (add→EquipmentCreate 반환 / edit→Equipment.copyWith 반환, 상태 드롭다운)
    schedule/            # API 연동 완료
      data/              # ScheduleRepository (CRUD, getAll?equipment_id=; create는 ScheduleEntryCreate DTO 사용)
      domain/models/     # ScheduleEntry (fromJson/toJson/copyWith, snake_case), ScheduleEntryCreate DTO
      presentation/
        providers/       # scheduleProvider (AsyncNotifier, CRUD, WebSocket 실시간 갱신)
        screens/         # ScheduleScreen (onTapUp 블록 클릭 상세+삭제UI, onLongPress TODO, ScheduleDialog 추가)
        widgets/         # GanttPainter (CustomPainter), ScheduleDialog (설비·오더 드롭다운, 시간 입력)
  shared/
    models/              # (reserved)
    providers/           # NotificationNotifier
    widgets/             # (reserved)
web/
  index.html             # base href="/", Path mode
  firebase-messaging-sw.js  # FCM background stub
```

## Key Architectural Decisions

**Navigation**: `StatefulShellRoute.indexedStack` with `AppShell` — `NavigationRail` driven by `navigationShell.currentIndex`; tab switching via `navigationShell.goBranch()`. IndexedStack keeps all tab widgets alive (no dispose on tab switch). `/login` is outside the Shell. `_AuthRouterNotifier(ChangeNotifier)` + `refreshListenable`로 인증 상태 변경 시 라우터 자동 갱신.

**State management**: Riverpod 3.x. In Riverpod 3.x, `@riverpod class FooNotifier` generates `fooProvider` (Notifier suffix stripped). Run `build_runner` after any `@riverpod` change. Derived providers via `ref.watch` composition (e.g. `filteredOrdersProvider`).

**Theme**: Dark mode default (`ThemeMode.dark`). Material 3, seed `Color(0xFF1565C0)`.

**Charts**: `fl_chart ^0.70.0`. Use `SideTitleWidget(meta: meta, child: ...)` inside `getTitlesWidget`. Hide unused axes via `AxisTitles(sideTitles: SideTitles(showTitles: false))`.

**Lint**: `flutter analyze` only (`flutter_lints`). `custom_lint` / `riverpod_lint` removed due to analyzer version conflict.
