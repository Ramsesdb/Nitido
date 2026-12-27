import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/services/attachments/attachment_model.dart';
import 'package:nitido/core/utils/image_compression.dart';
import 'package:nitido/core/utils/uuid.dart';

class AttachmentsService {
  AttachmentsService._(this.db);

  final AppDB db;

  static final AttachmentsService instance = AttachmentsService._(
    AppDB.instance,
  );

  AttachmentsService.forTesting(this.db);

  Future<Attachment> attach({
    required AttachmentOwnerType ownerType,
    required String ownerId,
    required File sourceFile,
    String? role,
  }) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final ownerFolder = Directory(
      p.join(docsDir.path, 'attachments', ownerType.dbValue),
    );
    await ownerFolder.create(recursive: true);

    final attachmentId = generateUUID();
    final jpg = await compressImage(await sourceFile.readAsBytes());
    final sourceExtension = p.extension(sourceFile.path).toLowerCase();
    final extension = jpg != null
        ? '.jpg'
        : sourceExtension.isEmpty
        ? '.bin'
        : sourceExtension;
    final targetPath = p.join(ownerFolder.path, '$attachmentId$extension');

    // The files that are not images are copied as they are
    final persistedFile = jpg == null
        ? await sourceFile.copy(targetPath)
        : await File(targetPath).writeAsBytes(jpg, flush: true);

    final localPath = p.relative(persistedFile.path, from: docsDir.path);
    final mimeType = _guessMimeType(persistedFile.path);
    final sizeBytes = await persistedFile.length();
    final now = DateTime.now();

    await db
        .into(db.attachments)
        .insert(
          AttachmentsCompanion.insert(
            id: attachmentId,
            ownerType: ownerType.dbValue,
            ownerId: ownerId,
            localPath: localPath,
            mimeType: mimeType,
            sizeBytes: sizeBytes,
            role: Value(role),
            createdAt: Value(now),
          ),
        );

    return Attachment(
      id: attachmentId,
      ownerType: ownerType,
      ownerId: ownerId,
      localPath: localPath,
      mimeType: mimeType,
      sizeBytes: sizeBytes,
      role: role,
      createdAt: now,
    );
  }

  Future<List<Attachment>> listByOwner({
    required AttachmentOwnerType ownerType,
    required String ownerId,
  }) async {
    final query = db.select(db.attachments)
      ..where(
        (tbl) =>
            tbl.ownerType.equals(ownerType.dbValue) &
            tbl.ownerId.equals(ownerId),
      )
      ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)]);

    final rows = await query.get();
    return rows.map(_toModel).toList(growable: false);
  }

  Future<Attachment?> firstByOwner({
    required AttachmentOwnerType ownerType,
    required String ownerId,
    String? role,
  }) async {
    final row = await _firstByOwnerQuery(
      ownerType,
      ownerId,
      role,
    ).getSingleOrNull();
    if (row == null) return null;
    return _toModel(row);
  }

  /// Same as [firstByOwner], with its changes.
  Stream<Attachment?> watchFirstByOwner({
    required AttachmentOwnerType ownerType,
    required String ownerId,
    String? role,
  }) => _firstByOwnerQuery(
    ownerType,
    ownerId,
    role,
  ).watchSingleOrNull().map((row) => row == null ? null : _toModel(row));

  SimpleSelectStatement<Attachments, AttachmentInDB> _firstByOwnerQuery(
    AttachmentOwnerType ownerType,
    String ownerId,
    String? role,
  ) {
    final query = db.select(db.attachments)
      ..where(
        (tbl) =>
            tbl.ownerType.equals(ownerType.dbValue) &
            tbl.ownerId.equals(ownerId),
      )
      ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)])
      ..limit(1);

    if (role != null) {
      query.where((tbl) => tbl.role.equals(role));
    }

    return query;
  }

  Future<void> deleteById(String id) async {
    final query = db.select(db.attachments)..where((tbl) => tbl.id.equals(id));
    final row = await query.getSingleOrNull();

    if (row == null) return;

    await _deleteFiles([_toModel(row)]);

    await (db.delete(db.attachments)..where((tbl) => tbl.id.equals(id))).go();
  }

  Future<void> deleteByOwner({
    required AttachmentOwnerType ownerType,
    required String ownerId,
  }) async {
    await _deleteFiles(
      await listByOwner(ownerType: ownerType, ownerId: ownerId),
    );

    await (db.delete(db.attachments)..where(
          (tbl) =>
              tbl.ownerType.equals(ownerType.dbValue) &
              tbl.ownerId.equals(ownerId),
        ))
        .go();
  }

  /// Deletes the files of [attachments], except the ones that undoing the last
  /// restore needs. `purgeOrphans` deletes them once it does not.
  Future<void> _deleteFiles(List<Attachment> attachments) async {
    if (attachments.isEmpty) return;

    final Set<String> previous;
    try {
      previous = await BackupDatabaseService().getPreviousAttachmentPaths();
    } catch (e) {
      debugPrint('AttachmentsService keeps the files: $e');
      return;
    }

    for (final attachment in attachments) {
      if (previous.contains(attachment.localPath)) continue;

      final file = await resolveFile(attachment);
      if (await file.exists()) await file.delete();
    }
  }

  /// Deletes the attachments whose transaction, account or budget no longer
  /// exists: when an account is deleted, the database deletes its transactions
  /// too, but it knows nothing about their files.
  ///
  /// The ones of the user profile do not have an owner in the database.
  Future<int> purgeDeletedOwners() async {
    final orphans = await db.customSelect('''
      SELECT id FROM attachments a
      WHERE (a.ownerType = 'transaction'
          AND NOT EXISTS (SELECT 1 FROM transactions t WHERE t.id = a.ownerId))
        OR (a.ownerType = 'account'
          AND NOT EXISTS (SELECT 1 FROM accounts c WHERE c.id = a.ownerId))
        OR (a.ownerType = 'budget'
          AND NOT EXISTS (SELECT 1 FROM budgets b WHERE b.id = a.ownerId))
      ''').get();

    for (final row in orphans) {
      await deleteById(row.read<String>('id'));
    }

    return orphans.length;
  }

  /// To be called after deleting something that can delete transactions with
  /// it. A file that can not be deleted now must not make that fail: it will be
  /// tried again the next time.
  Future<void> cleanUpDeletedOwners() async {
    try {
      await purgeDeletedOwners();
    } catch (e) {
      debugPrint('AttachmentsService.cleanUpDeletedOwners failed: $e');
    }
  }

  Future<int> purgeOrphans() async {
    var removedItems = await purgeDeletedOwners();

    final docsDir = await getApplicationDocumentsDirectory();
    final rootPath = p.join(docsDir.path, 'attachments');
    final rootDir = Directory(rootPath);

    final rows = await db.select(db.attachments).get();
    final expectedFiles = <String>{};

    for (final row in rows) {
      final absolutePath = p.normalize(p.join(docsDir.path, row.localPath));
      expectedFiles.add(absolutePath);

      final file = File(absolutePath);
      if (!await file.exists()) {
        await (db.delete(
          db.attachments,
        )..where((tbl) => tbl.id.equals(row.id))).go();
        removedItems++;
      }
    }

    // The copy to undo the last restore still needs its files. If it can not be
    // read, none is deleted
    try {
      final previous = await BackupDatabaseService()
          .getPreviousAttachmentPaths();
      for (final localPath in previous) {
        expectedFiles.add(p.normalize(p.join(docsDir.path, localPath)));
      }
    } catch (e) {
      debugPrint('AttachmentsService.purgeOrphans keeps the files: $e');
      return removedItems;
    }

    if (await rootDir.exists()) {
      await for (final entity in rootDir.list(
        recursive: true,
        followLinks: false,
      )) {
        if (entity is! File) continue;

        final candidate = p.normalize(entity.path);
        if (!expectedFiles.contains(candidate)) {
          await entity.delete();
          removedItems++;
        }
      }
    }

    return removedItems;
  }

  Future<File> resolveFile(Attachment attachment) async {
    final docsDir = await getApplicationDocumentsDirectory();
    return File(p.normalize(p.join(docsDir.path, attachment.localPath)));
  }

  Attachment _toModel(AttachmentInDB row) {
    return Attachment(
      id: row.id,
      ownerType: AttachmentOwnerType.fromDbValue(row.ownerType),
      ownerId: row.ownerId,
      localPath: row.localPath,
      mimeType: row.mimeType,
      sizeBytes: row.sizeBytes,
      role: row.role,
      createdAt: row.createdAt,
    );
  }

  String _guessMimeType(String filePath) {
    final ext = p.extension(filePath).toLowerCase();
    switch (ext) {
      case '.jpg':
      case '.jpeg':
        return 'image/jpeg';
      case '.png':
        return 'image/png';
      case '.webp':
        return 'image/webp';
      case '.gif':
        return 'image/gif';
      default:
        return 'application/octet-stream';
    }
  }
}
