import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/quran/data/datasources/quran_local_datasource.dart';
import 'features/quran/data/datasources/quran_remote_datasource.dart';
import 'features/quran/data/repositories/quran_repository_impl.dart';
import 'features/quran/domain/usecases/get_quran_page.dart';
import 'features/quran/domain/usecases/get_surah_details.dart';
import 'features/quran/domain/usecases/get_surahs.dart';
import 'features/quran/domain/usecases/manage_favorites.dart';
import 'features/quran/domain/usecases/manage_last_read.dart';
import 'features/quran/presentation/cubit/quran_cubit.dart';
import 'features/quran/presentation/pages/main_navigation_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const QuranApp());
}

class QuranApp extends StatelessWidget {
  const QuranApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Dependency Injection setup
    final apiClient = ApiClient();
    final remoteDataSource = QuranRemoteDataSourceImpl(apiClient);
    final localDataSource = QuranLocalDataSourceImpl();
    final repository = QuranRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
    );

    final getSurahsUseCase = GetSurahs(repository);
    final getSurahDetailsUseCase = GetSurahDetails(repository);
    final getQuranPageUseCase = GetQuranPage(repository);
    final manageLastReadUseCase = ManageLastRead(repository);
    final manageFavoritesUseCase = ManageFavorites(repository);

    return BlocProvider(
      create: (context) => QuranCubit(
        getSurahsUseCase: getSurahsUseCase,
        getSurahDetailsUseCase: getSurahDetailsUseCase,
        getQuranPageUseCase: getQuranPageUseCase,
        manageLastReadUseCase: manageLastReadUseCase,
        manageFavoritesUseCase: manageFavoritesUseCase,
      ),
      child: MaterialApp(
        title: 'Quran App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const MainNavigationScreen(),
      ),
    );
  }
}
