-- v29: defense-in-depth against the auto-import dedupe race.
--
-- In production we observed a single BDV bank notification producing TWO
-- pending_imports rows with the same bankRef and accountId, inserted within
-- the same millisecond. Root cause: the orchestrator dispatched the event
-- to its pipeline twice (multiple listeners on the merged stream) and the
-- DedupeChecker.check() / insertPendingImport sequence is NOT atomic, so
-- both racing invocations passed the duplicate check before either insert
-- materialized.
--
-- This migration adds a partial UNIQUE index over (bankRef, accountId)
-- restricted to rows where bankRef IS NOT NULL. Effects:
--   - Future racing inserts hit a UNIQUE-violation that the service layer
--     catches and treats as a no-op.
--   - NULL bankRef rows (SMS without a reference, manual additions) are
--     excluded by the WHERE clause and never collide.
--
-- BEFORE creating the index we collapse any pre-existing duplicate rows, or
-- the CREATE would fail and leave the app unable to open its database. We
-- DELETE the `pending` rows that have another row, reviewed or older, with
-- the same (bankRef, accountId). Confirmed/rejected rows reflect user
-- decisions and must survive: if there are several of them, only the oldest
-- keeps its bankRef.
--
-- Idempotent: re-running this migration is a no-op once the index exists.

-- (1) Collapse legacy duplicates.
DELETE FROM pendingImports
 WHERE status = 'pending'
   AND EXISTS (
     SELECT 1 FROM pendingImports other
      WHERE other.bankRef = pendingImports.bankRef
        AND other.accountId = pendingImports.accountId
        AND (other.status <> 'pending' OR other.rowid < pendingImports.rowid)
   );

UPDATE pendingImports SET bankRef = NULL
 WHERE bankRef IS NOT NULL
   AND accountId IS NOT NULL
   AND rowid NOT IN (
     SELECT MIN(rowid)
       FROM pendingImports
      WHERE bankRef IS NOT NULL AND accountId IS NOT NULL
      GROUP BY bankRef, accountId
   );

-- (2) Create the partial UNIQUE index. SQLite supports partial indexes
--     since 3.8.0; Drift's bundled SQLite is well above that on every
--     supported platform.
CREATE UNIQUE INDEX IF NOT EXISTS idx_pending_imports_bankref_account_unique
  ON pendingImports(bankRef, accountId)
  WHERE bankRef IS NOT NULL;
