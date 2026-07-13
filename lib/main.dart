import 'package:flutter/widgets.dart';

import 'app.dart';
import 'data/local/app_database.dart';
import 'data/local/drift_letter_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase.defaults();
  runApp(ToMyselfApp(repository: DriftLetterRepository(database)));
}
