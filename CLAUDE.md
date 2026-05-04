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

## Current Status (2026-05-04)

### Network Layer
- `dio: ^5.9.2` 추가 (`dio_web_adapter` 포함)
- `ApiClient` at `core/network/api_client.dart`
  — Dio 싱글톤 (`ApiClient.instance.dio`); `baseUrl: http://localhost:8000`
  — `connectTimeout: 5s`, `receiveTimeout: 10s`
  — `_AuthInterceptor`: 요청 시 `TokenStorage.get()`으로 Bearer 토큰 헤더 자동 추가; 401 응답 시 토큰 삭제
  — `_LogInterceptor`: 요청 URL, 응답 상태코드 `debugPrint`
- `TokenStorage` at `core/network/token_storage.dart`
  — 메모리 기반; `save()` / `get()` / `clear()` static 메서드
- `ApiException` at `core/network/api_exception.dart`
  — `statusCode`, `message` 필드; `ApiException.fromDioException(e)` 팩토리로 DioExceptionType별 한국어 메시지 변환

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
- `_OrdersTable`: `ConsumerWidget`, watches `orderListProvider`; 최근 5건 표시
- `_EquipmentStatusCard`: `ConsumerWidget`, watches `equipmentListProvider`
- `clockProvider`: `StreamProvider`, yields `DateTime.now()` every 1 s → shown in `_SectionHeader`
- `KpiCard` at `presentation/widgets/kpi_card.dart`
- 삭제됨: `equipmentStatusProvider` (mock StreamProvider), 내부 `_orders`/`_equipments` 하드코딩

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
  — `OrderStatusJson` extension: `fromString()` / `toJson()` (enum `.name` 그대로 사용)
  — `Order.fromJson()`: JSON 키 `item_name` (snake_case) → `itemName`
  — `Order.toJson()`: `item_name`, `quantity`, `status` 필드 포함
- `OrderRepository` at `orders/data/order_repository.dart`
  — `getAll({String? status})`: `GET /orders?status={status}` (쿼리파라미터 선택적)
  — `getById(String id)`: `GET /orders/{id}`
  — `create(Order o)`: `POST /orders`
  — `update(Order o)`: `PUT /orders/{id}`
  — `delete(String id)`: `DELETE /orders/{id}`
  — 모든 메서드: `DioException → ApiException.fromDioException(e)`
- `orderListProvider`: `AsyncNotifier` — `build()` → `_repo.getAll()`; `refresh()` → `ref.invalidateSelf() + await future`
- `OrderFilterNotifier`: initial state `OrderFilter.all`; `setFilter()` method
- `filteredOrdersProvider`: `ref.watch(orderListProvider.future)`로 파생 — 클라이언트 사이드 필터링
- `OrdersScreen`: filter buttons + `DataTable` + refresh `IconButton`; `_OrderTable`이 `filteredOrdersProvider.when()` 처리

### Resources (Equipment Management — API 연동 완료)
- `Equipment` + `EquipmentStatus` enum at `resources/domain/models/equipment.dart`
  — fields: `id(String)`, `name`, `category(String)`, `status`; includes `copyWith()`
  — `EquipmentStatusJson` extension: `fromString()` / `toJson()` (enum `.name` 그대로 사용)
  — `Equipment.fromJson()` / `Equipment.toJson()`: JSON 키 camelCase (`id`, `name`, `category`, `status`)
- `EquipmentRepository` at `resources/data/equipment_repository.dart`
  — `getAll()`: `GET /equipment`
  — `getById(String id)`: `GET /equipment/{id}`
  — `create(Equipment e)`: `POST /equipment`
  — `update(Equipment e)`: `PUT /equipment/{id}`
  — `delete(String id)`: `DELETE /equipment/{id}`
  — 모든 메서드: `DioException → ApiException.fromDioException(e)`
- `EquipmentListNotifier` at `presentation/providers/equipment_list_provider.dart`
  — `AsyncNotifier<List<Equipment>>`; `build()` → `_repo.getAll()`
  — `addEquipment` / `updateEquipment` / `deleteEquipment`: repository 호출 후 `ref.invalidateSelf() + await future`
- `ResourcesScreen`: `AsyncValue.when(loading/error/data)` 처리; 에러 시 한국어 메시지 표시
- `EquipmentDialog` at `presentation/widgets/equipment_dialog.dart`
  — `equipment: null` → add mode, `equipment: e` → edit mode (pre-fills existing values)
  — `existingEquipments` 파라미터: `ref.read(equipmentListProvider).asData?.value ?? []`
  — id generation: max existing number + 1, `eq-XXX` 3-digit padding
  — save validates required fields (name, category); returns via `Navigator.pop(context, result)`
- Delete: confirmation `AlertDialog` → `deleteEquipment(id)`
- `ScheduleScreen`: `equipmentListProvider.asData?.value ?? []` 로 장비 목록 참조 (로딩 중 빈 Gantt)

### Schedule (API 연동 완료)
- `ScheduleEntry` model at `schedule/domain/models/schedule_entry.dart`
  — fields: `id`, `orderId`, `equipmentId`, `startTime(DateTime)`, `endTime(DateTime)`, `itemName`
  — `fromJson()`: snake_case 키 (`order_id`, `equipment_id`, `start_time`, `end_time`, `item_name`); `DateTime.parse()`
  — `toJson()`: 동일 snake_case 키, `DateTime.toIso8601String()`
- `ScheduleRepository` at `schedule/data/schedule_repository.dart`
  — `getAll({String? equipmentId})`: `GET /schedule?equipment_id={id}`
  — `getById(String id)`: `GET /schedule/{id}`
  — `create(ScheduleEntry e)`: `POST /schedule`
  — `update(ScheduleEntry e)`: `PUT /schedule/{id}`
  — `delete(String id)`: `DELETE /schedule/{id}`
  — 모든 메서드: `DioException → ApiException.fromDioException(e)`
- `ScheduleNotifier` at `presentation/providers/schedule_provider.dart`
  — `AsyncNotifier<List<ScheduleEntry>>`; `build()` → `_repo.getAll()`
  — `refresh()` / `addEntry()` / `updateEntry()` / `deleteEntry()`: repository 호출 후 `ref.invalidateSelf() + await future`
- `ScheduleScreen`: `scheduleAsync.when(loading/error/data)` 처리; 우상단 새로고침 버튼 추가
- `GanttPainter` at `presentation/widgets/gantt_painter.dart`
  — `CustomPainter`; constants: `kHourWidth=60`, `kRowHeight=56`, `kTimeAxisHeight=40`
  — draws time axis (00:00–23:00), row dividers, and colour-coded order blocks
  — block colour: `orderId.hashCode % 5` → blue/green/orange/purple/teal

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
  `equipmentListProvider`, `scheduleProvider`, `reportsSummaryProvider`

## Architecture

```
lib/
  main.dart              # ProviderScope → ApsApp (ConsumerWidget)
  core/
    constants/           # AppConstants
    router/              # GoRouter → routerProvider; StatefulShellRoute.indexedStack; _AuthRouterNotifier; redirect guard
    services/            # FcmService (FCM stub)
    theme/               # AppTheme.light / .dark (Material 3, seed #1565C0)
    network/             # ApiClient (Dio singleton), TokenStorage, ApiException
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
        providers/       # dashboardKpisProvider (FutureProvider<DashboardKpi>), clockProvider
        screens/         # DashboardScreen (orders/equipment API 연동)
        widgets/         # KpiCard
    orders/              # API 연동 완료
      data/              # OrderRepository (CRUD, getAll?status=)
      domain/models/     # Order (fromJson/toJson, item_name snake_case), OrderStatus
      presentation/
        providers/       # orderListProvider (AsyncNotifier), orderFilterProvider, filteredOrdersProvider
        screens/         # OrdersScreen
    reports/             # API 연동 완료
      data/              # ReportsRepository (getSummary → GET /reports/summary)
      domain/models/     # ReportsSummary, EquipmentUtilization, DailyOrders (fromJson, snake_case)
      presentation/
        providers/       # reportsSummaryProvider (FutureProvider<ReportsSummary>)
        screens/         # ReportsScreen (ConsumerStatefulWidget, expand/collapse)
        widgets/         # OrderStatusChart, EquipmentUtilizationChart, DailyOrdersChart (ConsumerWidget)
    resources/           # API 연동 완료
      data/              # EquipmentRepository (CRUD)
      domain/models/     # Equipment (fromJson/toJson), EquipmentStatus (id·category·copyWith)
      presentation/
        providers/       # equipmentListProvider (AsyncNotifier, CRUD)
        screens/         # ResourcesScreen (AsyncValue.when)
        widgets/         # EquipmentDialog (add / edit mode)
    schedule/            # API 연동 완료
      data/              # ScheduleRepository (CRUD, getAll?equipment_id=)
      domain/models/     # ScheduleEntry (fromJson/toJson, snake_case)
      presentation/
        providers/       # scheduleProvider (AsyncNotifier, CRUD)
        screens/         # ScheduleScreen (AsyncValue.when, refresh button)
        widgets/         # GanttPainter (CustomPainter)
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
