import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../data/database/app_database.dart';
import '../../data/repositories/managed_catalog_repository.dart';
import '../../data/repositories/sqlite_bookmark_repository.dart';
import '../../data/repositories/sqlite_product_store.dart';
import '../../data/services/local_image_storage.dart';
import '../../domain/repositories/bookmark_repository.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../../features/calculation/providers/calculation_provider.dart';
import '../../features/exhibition/providers/exhibition_provider.dart';
import '../../features/management/providers/management_provider.dart';
import 'bookmark_provider.dart';
import 'catalog_provider.dart';

class AppProviders extends StatefulWidget {
  const AppProviders({
    required this.catalogRepository,
    required this.bookmarkRepository,
    required this.child,
    super.key,
  });

  factory AppProviders.forApplication({required Widget child}) {
    final database = AppDatabase.forApplication();
    final catalogRepository = ManagedCatalogRepository(
      productStore: SqliteProductStore(database),
      imageStorage: LocalImageStorage(),
    );
    return AppProviders(
      catalogRepository: catalogRepository,
      bookmarkRepository: SqliteBookmarkRepository(database),
      child: child,
    );
  }

  final CatalogRepository catalogRepository;
  final BookmarkRepository bookmarkRepository;
  final Widget child;

  @override
  State<AppProviders> createState() => _AppProvidersState();
}

class _AppProvidersState extends State<AppProviders> {
  late final CatalogProvider _catalogProvider;
  late final BookmarkProvider _bookmarkProvider;

  @override
  void initState() {
    super.initState();
    _bookmarkProvider = BookmarkProvider(widget.bookmarkRepository);
    _catalogProvider = CatalogProvider(
      widget.catalogRepository,
      onProductsChanged: _bookmarkProvider.retainProductIds,
    );
    unawaited(_catalogProvider.load());
    unawaited(_bookmarkProvider.load());
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _catalogProvider),
        ChangeNotifierProvider.value(value: _bookmarkProvider),
        ChangeNotifierProvider(create: (_) => ExhibitionProvider()),
        ChangeNotifierProvider(create: (_) => ManagementProvider()),
        ChangeNotifierProvider(create: (_) => CalculationProvider()),
      ],
      child: widget.child,
    );
  }

  @override
  void dispose() {
    _catalogProvider.dispose();
    _bookmarkProvider.dispose();
    super.dispose();
  }
}
