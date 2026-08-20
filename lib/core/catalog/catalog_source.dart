enum CatalogSource { local, remote }

extension CatalogSourceDbValue on CatalogSource {
  String get dbValue => name;
}

CatalogSource catalogSourceFromDb(Object? value) {
  return CatalogSource.values.byName(value as String);
}
