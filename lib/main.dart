import 'package:material_ui/material_ui.dart';
import 'app_database.dart';
import 'audio_service.dart';
import 'device.dart';
import 'pack_manager.dart';
import 'home_screen.dart';
import 'languages.dart';
import 'theme/kyedae_theme.dart';
import 'theme/theme_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final themeController = ThemeController();
  await themeController.load();
  await Languages.loadCached();
  await Device.applyFeedback();

  final db = AppDatabase();
  final packManager = PackManager(db);
  final audioService = AudioService(packManager);

  runApp(KyedaeApp(
    themeController: themeController,
    db: db,
    audioService: audioService,
  ));
}

class KyedaeApp extends StatelessWidget {
  final ThemeController themeController;
  final AppDatabase db;
  final AudioService audioService;

  const KyedaeApp({
    super.key,
    required this.themeController,
    required this.db,
    required this.audioService,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        return MaterialApp(
          title: 'Kyedae',
          debugShowCheckedModeBanner: false,
          themeMode: themeController.themeMode,
          theme: KyedaeTheme.build(
            seedColor: themeController.seedColor,
            brightness: Brightness.light,
            variant: themeController.schemeVariant,
          ),
          darkTheme: KyedaeTheme.build(
            seedColor: themeController.seedColor,
            brightness: Brightness.dark,
            variant: themeController.schemeVariant,
          ),
          home: Scaffold(
            body: HomeScreen(
                db: db,
                audioService: audioService,
                theme: themeController),
          ),
        );
      },
    );
  }
}