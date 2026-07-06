import '../../../domain/entities/module_progress_entity.dart';
import 'lesson_section_content.dart';
import 'module1_content.dart';
import 'module2_content.dart';
import 'module3_content.dart';
import 'module4_content.dart';

/// Lookup konten lesson statis per [ModuleId].
const Map<ModuleId, ModuleLessonContent> lessonContentRegistry = {
  ModuleId.whatIsEarthquake: module1Content,
  ModuleId.beforeEarthquake: module2Content,
  ModuleId.duringEarthquake: module3Content,
  ModuleId.afterEarthquake: module4Content,
};
