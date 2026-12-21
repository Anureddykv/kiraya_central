import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/features/managed/data/repositories/managed_repository_impl.dart';
import 'package:kiraya_central/features/managed/presentation/widgets/property_papers.dart';
import 'package:kiraya_central/shared/widgets/app_app_bar.dart';
import 'package:kiraya_central/shared/widgets/loaded_view.dart';

/// Reports and documents on one of my own listings.
class PropertyPapersScreen extends StatelessWidget {
  const PropertyPapersScreen({super.key, required this.type, required this.id});

  final String type;
  final String id;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: const AppAppBar(title: 'Reports & documents'),
        body: LoadedView(
          load: () => ManagedRepositoryImpl().getPapers(type, id),
          builder: (context, papers) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            children: [PropertyPapers(reports: papers.$1, documents: papers.$2)],
          ),
        ),
      );
}
