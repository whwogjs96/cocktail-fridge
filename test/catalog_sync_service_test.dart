import 'dart:convert';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cocktail_fridge/features/recipes/providers/recipe_providers.dart';

import 'package:cocktail_fridge/core/catalog/catalog_source.dart';
import 'package:cocktail_fridge/core/database/app_database.dart';
import 'package:cocktail_fridge/core/database/seed_loader.dart';
import 'package:cocktail_fridge/core/sync/catalog_api.dart';
import 'package:cocktail_fridge/core/sync/catalog_sync_service.dart';
import 'package:cocktail_fridge/features/ingredients/data/sqlite_ingredient_repository.dart';
import 'package:cocktail_fridge/features/recipes/data/sqlite_recipe_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Minimal catalog payload with one recipe and its two ingredients.
Map<String, Object?> _catalog(int version, {String recipeId = 'gin_tonic'}) => {
  'version': version,
  'ingredients': [
    {
      'id': 'gin',
      'name': '진',
      'category': 'spirit',
      'isAlcoholic': true,
      'aliases': ['gin'],
      'purchasePriority': 8,
      'parentIngredientId': null,
      'substituteIngredientIds': ['london_dry_gin'],
    },
    {
      'id': 'tonic_water',
      'name': '토닉워터',
      'category': 'mixer',
      'isAlcoholic': false,
      'aliases': ['tonic'],
      'purchasePriority': 10,
      'parentIngredientId': null,
      'substituteIngredientIds': [],
    },
  ],
  'recipes': [
    {
      'id': recipeId,
      'name': '진 토닉',
      'description': '설명',
      'imageUrl': 'https://cdn.example.com/gin_tonic.jpg',
      'difficulty': 'easy',
      'alcoholByVolumeMin': 7.0,
      'alcoholByVolumeMax': 10.0,
      'baseIngredientId': 'gin',
      'glassType': 'highball',
      'method': 'build',
      'ingredients': [
        {'ingredientId': 'gin', 'amountText': '45ml', 'role': 'required'},
        {
          'ingredientId': 'tonic_water',
          'amountText': '120ml',
          'role': 'required',
        },
      ],
      'steps': ['얼음을 채워요.', '따라요.'],
      'tags': ['진'],
      'flavorTags': ['상큼함'],
      'occasionTags': ['혼술'],
    },
  ],
};

/// Builds a UTF-8 encoded JSON response, matching how the real server sends
/// bytes (MockClient's String constructor would latin1-encode and corrupt
/// non-ASCII, which the client decodes as UTF-8).
http.Response _json(Object obj) {
  return http.Response.bytes(utf8.encode(jsonEncode(obj)), 200);
}

/// A CatalogApi whose HTTP calls are served by [handler].
CatalogApi _api(Future<http.Response> Function(http.Request) handler) {
  return CatalogApi(client: MockClient(handler), baseUrl: 'http://test.local');
}

void main() {
  setUpAll(sqfliteFfiInit);

  Future<AppDatabase> emptyDb() async {
    final appDb = AppDatabase(
      factoryOverride: databaseFactoryFfi,
      pathOverride: inMemoryDatabasePath,
    );
    await appDb.database; // create schema, no seed
    return appDb;
  }

  test('empty DB + successful sync pulls and stores the catalog', () async {
    final appDb = await emptyDb();
    addTearDown(appDb.close);
    final db = await appDb.database;

    final service = CatalogSyncService(
      db: db,
      api: _api((req) async {
        if (req.url.path == '/version') {
          return _json({'version': 1});
        }
        return _json(_catalog(1));
      }),
    );

    final status = await service.sync();
    expect(status, CatalogSyncStatus.updated);
    expect(await service.localVersion(), 1);

    final recipes = await SqliteRecipeRepository(db).fetchRecipes();
    final gt = recipes.single;
    expect(gt.id, 'gin_tonic');
    expect(gt.imageAssetPath, 'https://cdn.example.com/gin_tonic.jpg');
    expect(gt.ingredients.length, 2);
    expect(gt.steps.length, 2);

    final ingredients = await SqliteIngredientRepository(db).fetchCatalog();
    final gin = ingredients.firstWhere((ingredient) => ingredient.id == 'gin');
    expect(gin.substituteIngredientIds, contains('london_dry_gin'));
  });

  test('same version is left untouched (upToDate)', () async {
    final appDb = await emptyDb();
    addTearDown(appDb.close);
    final db = await appDb.database;

    // First sync brings local to version 1.
    await CatalogSyncService(
      db: db,
      api: _api((req) async {
        if (req.url.path == '/version') {
          return _json({'version': 1});
        }
        return _json(_catalog(1));
      }),
    ).sync();

    // Second sync: server still at 1, /catalog should never be needed.
    var catalogCalled = false;
    final status = await CatalogSyncService(
      db: db,
      api: _api((req) async {
        if (req.url.path == '/version') {
          return _json({'version': 1});
        }
        catalogCalled = true;
        return _json(_catalog(1));
      }),
    ).sync();

    expect(status, CatalogSyncStatus.upToDate);
    expect(catalogCalled, isFalse);
  });

  test('higher server version replaces remote data', () async {
    final appDb = await emptyDb();
    addTearDown(appDb.close);
    final db = await appDb.database;

    await CatalogSyncService(
      db: db,
      api: _api((req) async {
        if (req.url.path == '/version') {
          return _json({'version': 1});
        }
        return _json(_catalog(1));
      }),
    ).sync();

    final status = await CatalogSyncService(
      db: db,
      api: _api((req) async {
        if (req.url.path == '/version') {
          return _json({'version': 2});
        }
        return _json(_catalog(2));
      }),
    ).sync();

    expect(status, CatalogSyncStatus.updated);
    expect(await CatalogSyncService(db: db).localVersion(), 2);
  });

  test('remote sync preserves app-local catalog data', () async {
    final appDb = await emptyDb();
    addTearDown(appDb.close);
    final db = await appDb.database;
    await seedIfNeeded(db);

    final status = await CatalogSyncService(
      db: db,
      api: _api((req) async {
        if (req.url.path == '/version') {
          return _json({'version': 1});
        }
        return _json(_catalog(1, recipeId: 'remote_gin_tonic'));
      }),
    ).sync();

    expect(status, CatalogSyncStatus.updated);

    final recipes = await SqliteRecipeRepository(db).fetchRecipes();
    final localHighball = recipes.firstWhere(
      (recipe) => recipe.id == 'whiskey_highball',
    );
    final remoteGinTonic = recipes.firstWhere(
      (recipe) => recipe.id == 'remote_gin_tonic',
    );
    expect(localHighball.source, CatalogSource.local);
    expect(remoteGinTonic.source, CatalogSource.remote);

    final ingredients = await SqliteIngredientRepository(db).fetchCatalog();
    final gin = ingredients.firstWhere((ingredient) => ingredient.id == 'gin');
    expect(gin.name, '진');
    expect(gin.source, CatalogSource.local);
  });

  test('network failure reports failed and leaves local data alone', () async {
    final appDb = await emptyDb();
    addTearDown(appDb.close);
    final db = await appDb.database;

    final status = await CatalogSyncService(
      db: db,
      api: _api((_) async => throw Exception('offline')),
    ).sync();

    expect(status, CatalogSyncStatus.failed);
  });

  test('a server behind the local version pulls nothing', () async {
    // The settings screen reports this as "already up to date"; the catalog
    // must not be replaced by older server data.
    final appDb = await emptyDb();
    addTearDown(appDb.close);
    final db = await appDb.database;

    await CatalogSyncService(
      db: db,
      api: _api((req) async {
        if (req.url.path == '/version') return _json({'version': 5});
        return _json(_catalog(5));
      }),
    ).sync();

    var catalogFetched = false;
    final status = await CatalogSyncService(
      db: db,
      api: _api((req) async {
        if (req.url.path == '/version') return _json({'version': 3});
        catalogFetched = true;
        return _json(_catalog(3));
      }),
    ).sync();

    expect(status, CatalogSyncStatus.upToDate);
    expect(catalogFetched, isFalse, reason: 'should not download older data');
  });

  test('startup version zero keeps local catalog and skips download', () async {
    final appDb = await emptyDb();
    addTearDown(appDb.close);
    final db = await appDb.database;
    await seedIfNeeded(db);
    final paths = <String>[];
    final api = _api((req) async {
      paths.add(req.url.path);
      return _json({'version': 0});
    });
    addTearDown(api.close);
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        catalogSyncServiceProvider.overrideWithValue(
          CatalogSyncService(db: db, api: api),
        ),
      ],
    );
    addTearDown(container.dispose);
    final before = await container.read(recipesProvider.future);
    expect(
      await container.read(startupCatalogSyncProvider.future),
      CatalogSyncStatus.upToDate,
    );
    expect(paths, ['/version']);
    expect(
      (await container.read(recipesProvider.future)).length,
      before.length,
    );
  });

  test(
    'startup renders local data while pending and refreshes after update',
    () async {
      final appDb = await emptyDb();
      addTearDown(appDb.close);
      final db = await appDb.database;
      await seedIfNeeded(db);
      final version = Completer<http.Response>();
      final api = _api(
        (req) async => req.url.path == '/version'
            ? version.future
            : _json(_catalog(1, recipeId: 'remote_new')),
      );
      addTearDown(api.close);
      final service = CatalogSyncService(db: db, api: api);
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          catalogSyncServiceProvider.overrideWithValue(service),
        ],
      );
      addTearDown(container.dispose);
      final before = await container.read(recipesProvider.future);
      await container.read(ingredientCatalogProvider.future);
      final startup = container.read(startupCatalogSyncProvider.future);
      expect(
        (await container.read(recipesProvider.future)).length,
        before.length,
      );
      // A manual request shares the pending startup sync.
      final manual = service.sync();
      version.complete(_json({'version': 1}));
      expect(await startup, CatalogSyncStatus.updated);
      expect(await manual, CatalogSyncStatus.updated);
      final after = await container.read(recipesProvider.future);
      expect(after.length, before.length + 1);
      expect(after.any((r) => r.id == 'remote_new'), isTrue);
    },
  );

  test('startup offline retains local recipes', () async {
    final appDb = await emptyDb();
    addTearDown(appDb.close);
    final db = await appDb.database;
    await seedIfNeeded(db);
    final api = _api((_) async => throw Exception('offline'));
    addTearDown(api.close);
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        catalogSyncServiceProvider.overrideWithValue(
          CatalogSyncService(db: db, api: api),
        ),
      ],
    );
    addTearDown(container.dispose);
    final before = await container.read(recipesProvider.future);
    expect(
      await container.read(startupCatalogSyncProvider.future),
      CatalogSyncStatus.failed,
    );
    expect(
      (await container.read(recipesProvider.future)).length,
      before.length,
    );
  });
}
