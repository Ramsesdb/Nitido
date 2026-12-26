-- v31: remembers what has to be uploaded to the cloud. See the comments in
-- tables.drift.

CREATE TABLE IF NOT EXISTS syncPending (
  -- Changes every time that the document does, and it is never reused
  seq INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,

  collection TEXT NOT NULL,
  docId TEXT NOT NULL,

  UNIQUE (collection, docId)
);

-- Categories and tags of the cloud that are other ones of this device, because
-- both have the same name.
CREATE TABLE IF NOT EXISTS syncAliases (
  collection TEXT NOT NULL,
  remoteId TEXT NOT NULL,
  localId TEXT NOT NULL,

  PRIMARY KEY (collection, remoteId)
);

-- Documents of the cloud that could not be saved here, or not completely, for
-- instance because the account is missing. They are tried again in every sync.
CREATE TABLE IF NOT EXISTS syncSkipped (
  collection TEXT NOT NULL,
  docId TEXT NOT NULL,

  -- The document, in JSON
  data TEXT NOT NULL,

  -- Microseconds since the epoch, in the clock of the server
  updatedAt INTEGER NOT NULL,

  -- Whether it was saved, but without something that it refers to
  isApplied BOOLEAN NOT NULL DEFAULT 0,

  PRIMARY KEY (collection, docId)
);

CREATE TRIGGER IF NOT EXISTS sync_accounts_insert
AFTER INSERT ON accounts
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'accounts' AND docId = NEW.id;
  INSERT INTO syncPending (collection, docId) VALUES ('accounts', NEW.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_accounts_update
AFTER UPDATE ON accounts
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'accounts' AND docId = NEW.id;
  INSERT INTO syncPending (collection, docId) VALUES ('accounts', NEW.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_accounts_delete
AFTER DELETE ON accounts
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'accounts' AND docId = OLD.id;
  INSERT INTO syncPending (collection, docId) VALUES ('accounts', OLD.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_categories_insert
AFTER INSERT ON categories
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'categories' AND docId = NEW.id;
  INSERT INTO syncPending (collection, docId) VALUES ('categories', NEW.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_categories_update
AFTER UPDATE ON categories
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'categories' AND docId = NEW.id;
  INSERT INTO syncPending (collection, docId) VALUES ('categories', NEW.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_categories_delete
AFTER DELETE ON categories
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'categories' AND docId = OLD.id;
  INSERT INTO syncPending (collection, docId) VALUES ('categories', OLD.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_tags_insert
AFTER INSERT ON tags
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'tags' AND docId = NEW.id;
  INSERT INTO syncPending (collection, docId) VALUES ('tags', NEW.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_tags_update
AFTER UPDATE ON tags
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'tags' AND docId = NEW.id;
  INSERT INTO syncPending (collection, docId) VALUES ('tags', NEW.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_tags_delete
AFTER DELETE ON tags
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'tags' AND docId = OLD.id;
  INSERT INTO syncPending (collection, docId) VALUES ('tags', OLD.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_debts_insert
AFTER INSERT ON debts
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'debts' AND docId = NEW.id;
  INSERT INTO syncPending (collection, docId) VALUES ('debts', NEW.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_debts_update
AFTER UPDATE ON debts
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'debts' AND docId = NEW.id;
  INSERT INTO syncPending (collection, docId) VALUES ('debts', NEW.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_debts_delete
AFTER DELETE ON debts
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'debts' AND docId = OLD.id;
  INSERT INTO syncPending (collection, docId) VALUES ('debts', OLD.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_transactions_insert
AFTER INSERT ON transactions
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'transactions' AND docId = NEW.id;
  INSERT INTO syncPending (collection, docId) VALUES ('transactions', NEW.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_transactions_update
AFTER UPDATE ON transactions
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'transactions' AND docId = NEW.id;
  INSERT INTO syncPending (collection, docId) VALUES ('transactions', NEW.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_transactions_delete
AFTER DELETE ON transactions
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'transactions' AND docId = OLD.id;
  INSERT INTO syncPending (collection, docId) VALUES ('transactions', OLD.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_transactionTags_insert
AFTER INSERT ON transactionTags
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'transactionTags' AND docId = NEW.transactionID || '_' || NEW.tagID;
  INSERT INTO syncPending (collection, docId) VALUES ('transactionTags', NEW.transactionID || '_' || NEW.tagID);
END;

CREATE TRIGGER IF NOT EXISTS sync_transactionTags_update
AFTER UPDATE ON transactionTags
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'transactionTags' AND docId = NEW.transactionID || '_' || NEW.tagID;
  INSERT INTO syncPending (collection, docId) VALUES ('transactionTags', NEW.transactionID || '_' || NEW.tagID);
END;

CREATE TRIGGER IF NOT EXISTS sync_transactionTags_delete
AFTER DELETE ON transactionTags
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'transactionTags' AND docId = OLD.transactionID || '_' || OLD.tagID;
  INSERT INTO syncPending (collection, docId) VALUES ('transactionTags', OLD.transactionID || '_' || OLD.tagID);
END;

CREATE TRIGGER IF NOT EXISTS sync_budgets_insert
AFTER INSERT ON budgets
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'budgets' AND docId = NEW.id;
  INSERT INTO syncPending (collection, docId) VALUES ('budgets', NEW.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_budgets_update
AFTER UPDATE ON budgets
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'budgets' AND docId = NEW.id;
  INSERT INTO syncPending (collection, docId) VALUES ('budgets', NEW.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_budgets_delete
AFTER DELETE ON budgets
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'budgets' AND docId = OLD.id;
  INSERT INTO syncPending (collection, docId) VALUES ('budgets', OLD.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_goals_insert
AFTER INSERT ON goals
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'goals' AND docId = NEW.id;
  INSERT INTO syncPending (collection, docId) VALUES ('goals', NEW.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_goals_update
AFTER UPDATE ON goals
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'goals' AND docId = NEW.id;
  INSERT INTO syncPending (collection, docId) VALUES ('goals', NEW.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_goals_delete
AFTER DELETE ON goals
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'goals' AND docId = OLD.id;
  INSERT INTO syncPending (collection, docId) VALUES ('goals', OLD.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_savedFilters_insert
AFTER INSERT ON savedFilters
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'savedFilters' AND docId = NEW.id;
  INSERT INTO syncPending (collection, docId) VALUES ('savedFilters', NEW.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_savedFilters_update
AFTER UPDATE ON savedFilters
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'savedFilters' AND docId = NEW.id;
  INSERT INTO syncPending (collection, docId) VALUES ('savedFilters', NEW.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_savedFilters_delete
AFTER DELETE ON savedFilters
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'savedFilters' AND docId = OLD.id;
  INSERT INTO syncPending (collection, docId) VALUES ('savedFilters', OLD.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_exchangeRates_insert
AFTER INSERT ON exchangeRates
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'exchangeRates' AND docId = NEW.id;
  INSERT INTO syncPending (collection, docId) VALUES ('exchangeRates', NEW.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_exchangeRates_update
AFTER UPDATE ON exchangeRates
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'exchangeRates' AND docId = NEW.id;
  INSERT INTO syncPending (collection, docId) VALUES ('exchangeRates', NEW.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_exchangeRates_delete
AFTER DELETE ON exchangeRates
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'exchangeRates' AND docId = OLD.id;
  INSERT INTO syncPending (collection, docId) VALUES ('exchangeRates', OLD.id);
END;

CREATE TRIGGER IF NOT EXISTS sync_currencies_insert
AFTER INSERT ON currencies
WHEN NEW.isDefault = 0
   AND NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'currencies' AND docId = NEW.code;
  INSERT INTO syncPending (collection, docId) VALUES ('currencies', NEW.code);
END;

CREATE TRIGGER IF NOT EXISTS sync_currencies_update
AFTER UPDATE ON currencies
WHEN NEW.isDefault = 0
   AND NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'currencies' AND docId = NEW.code;
  INSERT INTO syncPending (collection, docId) VALUES ('currencies', NEW.code);
END;

CREATE TRIGGER IF NOT EXISTS sync_currencies_delete
AFTER DELETE ON currencies
WHEN OLD.isDefault = 0
   AND NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'currencies' AND docId = OLD.code;
  INSERT INTO syncPending (collection, docId) VALUES ('currencies', OLD.code);
END;

CREATE TRIGGER IF NOT EXISTS sync_userSettings_insert
AFTER INSERT ON userSettings
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'userSettings' AND docId = NEW.settingKey;
  INSERT INTO syncPending (collection, docId) VALUES ('userSettings', NEW.settingKey);
END;

CREATE TRIGGER IF NOT EXISTS sync_userSettings_update
AFTER UPDATE ON userSettings
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'userSettings' AND docId = NEW.settingKey;
  INSERT INTO syncPending (collection, docId) VALUES ('userSettings', NEW.settingKey);
END;

CREATE TRIGGER IF NOT EXISTS sync_userSettings_delete
AFTER DELETE ON userSettings
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'userSettings' AND docId = OLD.settingKey;
  INSERT INTO syncPending (collection, docId) VALUES ('userSettings', OLD.settingKey);
END;

CREATE TRIGGER IF NOT EXISTS sync_attachments_insert
AFTER INSERT ON attachments
WHEN NEW.ownerType = 'userProfile'
   AND NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'profile' AND docId = 'avatar';
  INSERT INTO syncPending (collection, docId) VALUES ('profile', 'avatar');
END;

CREATE TRIGGER IF NOT EXISTS sync_attachments_update
AFTER UPDATE ON attachments
WHEN NEW.ownerType = 'userProfile'
   AND NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'profile' AND docId = 'avatar';
  INSERT INTO syncPending (collection, docId) VALUES ('profile', 'avatar');
END;

CREATE TRIGGER IF NOT EXISTS sync_attachments_delete
AFTER DELETE ON attachments
WHEN OLD.ownerType = 'userProfile'
   AND NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'profile' AND docId = 'avatar';
  INSERT INTO syncPending (collection, docId) VALUES ('profile', 'avatar');
END;

-- The filters are uploaded inside of what uses them
CREATE TRIGGER IF NOT EXISTS sync_transactionFilterSets_update
AFTER UPDATE ON transactionFilterSets
WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = 'syncApplying')
BEGIN
  DELETE FROM syncPending WHERE collection = 'budgets'
    AND docId IN (SELECT id FROM budgets WHERE filterID = NEW.id);
  INSERT INTO syncPending (collection, docId)
    SELECT 'budgets', id FROM budgets WHERE filterID = NEW.id;
  DELETE FROM syncPending WHERE collection = 'goals'
    AND docId IN (SELECT id FROM goals WHERE filterID = NEW.id);
  INSERT INTO syncPending (collection, docId)
    SELECT 'goals', id FROM goals WHERE filterID = NEW.id;
  DELETE FROM syncPending WHERE collection = 'savedFilters'
    AND docId IN (SELECT id FROM savedFilters WHERE filterID = NEW.id);
  INSERT INTO syncPending (collection, docId)
    SELECT 'savedFilters', id FROM savedFilters WHERE filterID = NEW.id;
END;

-- This device never downloaded anything, so what it has was written by the user
-- here, and nothing of the cloud can replace it.
INSERT OR IGNORE INTO syncPending (collection, docId)
SELECT 'accounts', accounts.id FROM accounts
 WHERE NOT EXISTS (SELECT 1 FROM appData
                    WHERE appDataKey = 'lastPullAt' AND appDataValue IS NOT NULL);

INSERT OR IGNORE INTO syncPending (collection, docId)
SELECT 'categories', categories.id FROM categories
 WHERE NOT EXISTS (SELECT 1 FROM appData
                    WHERE appDataKey = 'lastPullAt' AND appDataValue IS NOT NULL);

INSERT OR IGNORE INTO syncPending (collection, docId)
SELECT 'tags', tags.id FROM tags
 WHERE NOT EXISTS (SELECT 1 FROM appData
                    WHERE appDataKey = 'lastPullAt' AND appDataValue IS NOT NULL);

INSERT OR IGNORE INTO syncPending (collection, docId)
SELECT 'debts', debts.id FROM debts
 WHERE NOT EXISTS (SELECT 1 FROM appData
                    WHERE appDataKey = 'lastPullAt' AND appDataValue IS NOT NULL);

INSERT OR IGNORE INTO syncPending (collection, docId)
SELECT 'transactions', transactions.id FROM transactions
 WHERE NOT EXISTS (SELECT 1 FROM appData
                    WHERE appDataKey = 'lastPullAt' AND appDataValue IS NOT NULL);

INSERT OR IGNORE INTO syncPending (collection, docId)
SELECT 'transactionTags', transactionTags.transactionID || '_' || transactionTags.tagID FROM transactionTags
 WHERE NOT EXISTS (SELECT 1 FROM appData
                    WHERE appDataKey = 'lastPullAt' AND appDataValue IS NOT NULL);

INSERT OR IGNORE INTO syncPending (collection, docId)
SELECT 'budgets', budgets.id FROM budgets
 WHERE NOT EXISTS (SELECT 1 FROM appData
                    WHERE appDataKey = 'lastPullAt' AND appDataValue IS NOT NULL);

INSERT OR IGNORE INTO syncPending (collection, docId)
SELECT 'goals', goals.id FROM goals
 WHERE NOT EXISTS (SELECT 1 FROM appData
                    WHERE appDataKey = 'lastPullAt' AND appDataValue IS NOT NULL);

INSERT OR IGNORE INTO syncPending (collection, docId)
SELECT 'savedFilters', savedFilters.id FROM savedFilters
 WHERE NOT EXISTS (SELECT 1 FROM appData
                    WHERE appDataKey = 'lastPullAt' AND appDataValue IS NOT NULL);

INSERT OR IGNORE INTO syncPending (collection, docId)
SELECT 'exchangeRates', exchangeRates.id FROM exchangeRates
 WHERE NOT EXISTS (SELECT 1 FROM appData
                    WHERE appDataKey = 'lastPullAt' AND appDataValue IS NOT NULL);

INSERT OR IGNORE INTO syncPending (collection, docId)
SELECT 'currencies', currencies.code FROM currencies
 WHERE currencies.isDefault = 0
   AND NOT EXISTS (SELECT 1 FROM appData
                    WHERE appDataKey = 'lastPullAt' AND appDataValue IS NOT NULL);

INSERT OR IGNORE INTO syncPending (collection, docId)
SELECT 'userSettings', userSettings.settingKey FROM userSettings
 WHERE NOT EXISTS (SELECT 1 FROM appData
                    WHERE appDataKey = 'lastPullAt' AND appDataValue IS NOT NULL);

-- The previous versions did not know whose data this is. If there is a session
-- when the app starts, it is from its user.
INSERT OR IGNORE INTO appData (appDataKey, appDataValue) VALUES ('syncOwner', '?');
