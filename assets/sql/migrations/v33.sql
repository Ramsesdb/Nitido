-- v33: pendingImports can also keep what is pasted from an AI, and what comes by
-- voice or from a receipt. SQLite can not change a CHECK, so the table is built
-- again with the same rows.

DROP TABLE IF EXISTS pendingImports_new;

CREATE TABLE pendingImports_new (
  id TEXT NOT NULL PRIMARY KEY,
  accountId TEXT REFERENCES accounts(id) ON DELETE SET NULL,
  amount REAL NOT NULL,
  currencyId TEXT NOT NULL,
  date DATETIME NOT NULL,
  type TEXT NOT NULL CHECK(type IN ('E', 'I', 'T')),
  counterpartyName TEXT,
  bankRef TEXT,
  rawText TEXT NOT NULL,
  channel TEXT NOT NULL CHECK(channel IN ('sms', 'notification', 'api', 'receiptImage', 'voice', 'ai')),
  sender TEXT,
  confidence REAL NOT NULL DEFAULT 0.0,
  proposedCategoryId TEXT REFERENCES categories(id) ON DELETE SET NULL,
  status TEXT NOT NULL DEFAULT 'pending' CHECK(status IN ('pending', 'confirmed', 'rejected', 'duplicate')),
  createdTransactionId TEXT REFERENCES transactions(id) ON DELETE SET NULL,
  createdAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  receivingAccountId TEXT REFERENCES accounts(id) ON DELETE SET NULL,
  valueInDestiny REAL
);

INSERT INTO pendingImports_new (
  id, accountId, amount, currencyId, date, type, counterpartyName, bankRef,
  rawText, channel, sender, confidence, proposedCategoryId, status,
  createdTransactionId, createdAt, receivingAccountId, valueInDestiny
)
SELECT
  id, accountId, amount, currencyId, date, type, counterpartyName, bankRef,
  rawText, channel, sender, confidence, proposedCategoryId, status,
  createdTransactionId, createdAt, receivingAccountId, valueInDestiny
FROM pendingImports;

DROP TABLE pendingImports;

ALTER TABLE pendingImports_new RENAME TO pendingImports;

CREATE UNIQUE INDEX IF NOT EXISTS idx_pending_imports_bankref_account_unique
  ON pendingImports(bankRef, accountId)
  WHERE bankRef IS NOT NULL;
