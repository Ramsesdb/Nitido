-- v30: gives the databases that come from older versions and the ones created
-- by a fresh install the same schema. Each of them lacked something.

-- v25 created this table with a name that the app does not use, so importing
-- a bank statement failed after updating the app. It is always empty.
DROP TABLE IF EXISTS statement_import_batches;

CREATE TABLE IF NOT EXISTS statementImportBatches (
  id           TEXT NOT NULL PRIMARY KEY,
  accountId    TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  createdAt    DATETIME NOT NULL,
  mode         TEXT NOT NULL,
  transactionIds TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_sib_account ON statementImportBatches(accountId);
CREATE INDEX IF NOT EXISTS idx_sib_created ON statementImportBatches(createdAt);

-- The fresh installs did not have the unique index of v29. See the comments
-- there about how we get rid of the duplicates before creating it.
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

CREATE UNIQUE INDEX IF NOT EXISTS idx_pending_imports_bankref_account_unique
  ON pendingImports(bankRef, accountId)
  WHERE bankRef IS NOT NULL;
