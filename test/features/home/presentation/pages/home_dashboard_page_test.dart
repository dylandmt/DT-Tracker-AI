import 'package:dartz/dartz.dart';
import 'package:dt_tracker_ai/core/constants/route_constants.dart';
import 'package:dt_tracker_ai/core/errors/failures.dart';
import 'package:dt_tracker_ai/core/theme/app_theme.dart';
import 'package:dt_tracker_ai/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:dt_tracker_ai/features/home/presentation/pages/home_dashboard_page.dart';
import 'package:dt_tracker_ai/features/vehicles/domain/repositories/vehicle_repository.dart';
import 'package:dt_tracker_ai/features/vehicles/domain/entities/vehicle.dart';
import 'package:dt_tracker_ai/features/vehicles/domain/usecases/get_vehicles.dart';
import 'package:dt_tracker_ai/features/vehicles/presentation/cubit/selected_vehicle_cubit.dart';
import 'package:dt_tracker_ai/injection_container.dart';
import 'package:dt_tracker_ai/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthBloc extends Mock implements AuthBloc {}

class _MockVehicleRepository extends Mock implements VehicleRepository {}

class _MockSelectedVehicleCubit extends Mock implements SelectedVehicleCubit {}

void main() {
  late _MockAuthBloc authBloc;
  late _MockVehicleRepository vehicleRepository;
  late _MockSelectedVehicleCubit selectedVehicleCubit;

  setUp(() async {
    await sl.reset();
    authBloc = _MockAuthBloc();
    vehicleRepository = _MockVehicleRepository();
    selectedVehicleCubit = _MockSelectedVehicleCubit();
    when(() => selectedVehicleCubit.state).thenReturn(
      const SelectedVehicleState(status: SelectedVehicleStatus.ready),
    );
    when(
      () => selectedVehicleCubit.stream,
    ).thenAnswer((_) => const Stream<SelectedVehicleState>.empty());
    when(() => authBloc.state).thenReturn(AuthState.initial());
    when(
      () => authBloc.stream,
    ).thenAnswer((_) => Stream<AuthState>.value(AuthState.initial()));
    when(
      () => vehicleRepository.getVehicles(),
    ).thenAnswer((_) async => const Right<Failure, List<VehicleEntity>>([]));
    sl.registerLazySingleton<GetVehicles>(() => GetVehicles(vehicleRepository));
  });

  tearDown(() async => sl.reset());

  testWidgets('avatar opens profile without a photo and back returns home', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: RouteConstants.homeDashboard,
      routes: [
        GoRoute(
          path: RouteConstants.homeDashboard,
          builder: (_, _) => const HomeDashboardPage(),
        ),
        GoRoute(
          path: RouteConstants.profile,
          builder: (_, _) => const Scaffold(body: Text('Profile page')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<SelectedVehicleCubit>.value(value: selectedVehicleCubit),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Profile'), findsOneWidget);
    await tester.tap(find.byType(CircleAvatar));
    await tester.pumpAndSettle();
    expect(find.text('Profile page'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(HomeDashboardPage), findsOneWidget);
  });

  testWidgets('shows the approved empty vehicle state when no vehicles exist', (
    tester,
  ) async {
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<SelectedVehicleCubit>.value(value: selectedVehicleCubit),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeDashboardPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Add Vehicle'), findsOneWidget);
  });
}
