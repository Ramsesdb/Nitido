-- v34: balance corrections, the balances that the user has checked. Only the new
-- table: no balance changes until the user writes one.

CREATE TABLE IF NOT EXISTS balanceCorrections (
  id TEXT NOT NULL PRIMARY KEY,
  accountID TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE ON UPDATE CASCADE,
  date DATETIME NOT NULL,
  balance REAL NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_balance_corrections_account
  ON balanceCorrections(accountID, date);

CREATE TRIGGER IF NOT EXISTS sync_balanceCorrections_insert
AFTER INSERT ON balanceCorrections
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'balanceCorrections' AND docId = NEW.id;
  INSERT INTO syncPending (collection, docId) VALUES ('balanceCorrections', NEW.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_balanceCorrections_update
AFTER UPDATE ON balanceCorrections
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'balanceCorrections' AND docId = NEW.id;
  INSERT INTO syncPending (collection, docId) VALUES ('balanceCorrections', NEW.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_balanceCorrections_delete
AFTER DELETE ON balanceCorrections
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'balanceCorrections' AND docId = OLD.id;
  INSERT INTO syncPending (collection, docId) VALUES ('balanceCorrections', OLD.id);
END;
