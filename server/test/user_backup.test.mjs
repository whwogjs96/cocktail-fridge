import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';

import {
  allowedPhoto,
  maxPhotoBytes,
  maxPhotoStorageBytes,
  photoObjectKey,
  validateBackupPayload,
} from '../src/user_backup.ts';

const validBackup = {
  schemaVersion: 1,
  createdAt: '2026-12-12T00:00:00.000Z',
  userIngredients: [
    {
      instanceId: 'bottle-1',
      ingredientId: 'gin',
      productName: 'Test Gin',
      abv: 40,
      addedAt: null,
      memo: null,
      hasPhoto: true,
    },
  ],
  favoriteRecipeIds: ['gin_tonic'],
};

test('validates a complete user backup', () => {
  const result = validateBackupPayload(validBackup);
  assert.equal(result.ok, true);
  assert.equal(result.value.userIngredients[0].hasPhoto, true);
});

test('rejects duplicate bottle ids and invalid alcohol values', () => {
  const duplicate = {
    ...validBackup,
    userIngredients: [validBackup.userIngredients[0], validBackup.userIngredients[0]],
  };
  assert.equal(validateBackupPayload(duplicate).ok, false);

  const invalidAbv = structuredClone(validBackup);
  invalidAbv.userIngredients[0].abv = 101;
  assert.equal(validateBackupPayload(invalidAbv).ok, false);
});

test('scopes photo keys to the authenticated user', () => {
  assert.equal(photoObjectKey('user-1', 'bottle-1'), 'users/user-1/bottle-1');
});

test('accepts supported photos only up to the per-file limit', () => {
  assert.equal(allowedPhoto('image/jpeg', maxPhotoBytes), true);
  assert.equal(allowedPhoto('image/jpeg', maxPhotoBytes + 1), false);
  assert.equal(allowedPhoto('image/svg+xml', 100), false);
});

test('keeps the D1 hard stop aligned with the server storage limit', () => {
  const migration = readFileSync(
    new URL('../user_migrations/0002_photo_storage_quota.sql', import.meta.url),
    'utf8',
  );
  assert.match(migration, new RegExp(`total_bytes <= ${maxPhotoStorageBytes}`));
});
