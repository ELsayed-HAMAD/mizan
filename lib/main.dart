import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/db.dart';
import 'data/repository.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = await openAppDatabase();
  final repository = SqliteLedgerRepository(database);
  await repository.seedDefaults();
  final state = AppState(repository);
  unawaited(state.load());
  runApp(MizanApp(state: state));
}
