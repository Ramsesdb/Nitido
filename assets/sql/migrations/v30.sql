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

-- A tag could be linked more than once to the same transaction, and it was
-- counted several times in the stats.
DELETE FROM transactionTags
 WHERE rowid NOT IN (
   SELECT MIN(rowid) FROM transactionTags GROUP BY transactionID, tagID
 );

CREATE UNIQUE INDEX IF NOT EXISTS idx_transaction_tags_unique
  ON transactionTags(transactionID, tagID);
CREATE INDEX IF NOT EXISTS idx_transaction_tags_tag ON transactionTags(tagID);

-- Every screen filters the transactions by some of these columns. Without the
-- indexes, deleting an account or a category also had to read all of them.
CREATE INDEX IF NOT EXISTS idx_transactions_date ON transactions(date);
CREATE INDEX IF NOT EXISTS idx_transactions_account
  ON transactions(accountID, date);
CREATE INDEX IF NOT EXISTS idx_transactions_receiving_account
  ON transactions(receivingAccountID, date);
CREATE INDEX IF NOT EXISTS idx_transactions_category
  ON transactions(categoryID, date);
CREATE INDEX IF NOT EXISTS idx_transactions_debt ON transactions(debtId);
CREATE INDEX IF NOT EXISTS idx_exchange_rates_currency
  ON exchangeRates(currencyCode, date);

-- The databases created by the first versions, or by Monekin, do not have it
INSERT OR IGNORE INTO currencies
  (code, symbol, name, decimalPlaces, isDefault, type)
VALUES ('VES', 'Bs.S', 'Bolívar', 2, 1, 0);

-- The name of a currency mode was saved as if it was a currency
UPDATE userSettings SET settingValue = 'USD'
 WHERE settingKey = 'preferredCurrency' AND settingValue = 'DUAL';

-- ------------------------------ Exchange rates ------------------------------
--
-- Now they always say how many US dollars their currency is worth. Until now,
-- it depended on the currency that the user preferred when they were saved:
--
--  * The dollar: the same as now. But when the rate of the bolivar could not be
--    downloaded, the euro was saved in bolivars.
--  * The bolivar: how many bolivars they are worth. The rates saved before
--    choosing it were not converted, so they are still in dollars.
--  * Other one: in that currency, except for the ones of the Venezuelan markets,
--    that are in dollars.
--
-- The ones that can not be converted yet, because there is no rate of the
-- currency that they are in, are not deleted: exchangeRateCurrency says which.
-- AppDB adds that column before running this file.

DELETE FROM exchangeRates WHERE exchangeRate <= 0;

-- With the bolivar preferred, some are already in dollars: the ones of the
-- internet in other currencies (it never quoted in bolivars), and the typed ones
-- of the days when the rates were saved for another preferred currency (the
-- nearest rate of the bolivar is a 'VES' row, not a 'USD' one). They are marked
-- with 'USD' until the end of this part.
UPDATE exchangeRates
   SET exchangeRateCurrency = 'USD'
 WHERE currencyCode NOT IN ('USD', 'VES')
   AND (SELECT settingValue FROM userSettings
         WHERE settingKey = 'preferredCurrency') = 'VES'
   AND (source = 'auto_frankfurter'
     OR (currencyCode <> 'EUR'
         AND EXISTS (
           SELECT 1 FROM exchangeRates bolivar
            WHERE bolivar.currencyCode = 'VES'
              AND bolivar.source IS NOT 'auto_frankfurter'
              -- No rate of the dollar is as near
              AND NOT EXISTS (
                SELECT 1 FROM exchangeRates dollar
                 WHERE dollar.currencyCode = 'USD'
                   AND dollar.source IS NOT 'auto_frankfurter'
                   AND CAST(ABS(JULIANDAY(dollar.date) - JULIANDAY(exchangeRates.date)) AS INTEGER)
                    <= CAST(ABS(JULIANDAY(bolivar.date) - JULIANDAY(exchangeRates.date)) AS INTEGER)))));

-- Bolivar: from "1 USD = 500 VES" to "1 VES = 0.002 USD"
UPDATE exchangeRates
   SET currencyCode = 'VES', exchangeRate = 1.0 / exchangeRate
 WHERE currencyCode = 'USD'
   AND source IS NOT 'auto_frankfurter'
   AND (SELECT settingValue FROM userSettings
         WHERE settingKey = 'preferredCurrency') = 'VES';

-- A bolivar has never been worth more than a dollar: they are upside down
UPDATE exchangeRates
   SET exchangeRate = 1.0 / exchangeRate
 WHERE currencyCode = 'VES'
   AND exchangeRate > 1
   AND (source IN ('bcv', 'paralelo')
     OR COALESCE((SELECT settingValue FROM userSettings
                   WHERE settingKey = 'preferredCurrency'), 'USD')
        IN ('USD', 'VES'));

-- The rates in bolivars: first the ones that can not be converted, and then the
-- rest, with the rate of the bolivar of the nearest day.
UPDATE exchangeRates
   SET exchangeRateCurrency = 'VES'
 WHERE ((currencyCode = 'EUR' AND exchangeRate > 20
         AND COALESCE((SELECT settingValue FROM userSettings
                        WHERE settingKey = 'preferredCurrency'), 'USD')
             IN ('USD', 'VES'))
     OR (currencyCode NOT IN ('USD', 'VES', 'EUR')
         AND (SELECT settingValue FROM userSettings
               WHERE settingKey = 'preferredCurrency') = 'VES'))
   AND exchangeRateCurrency IS NULL
   AND NOT EXISTS (SELECT 1 FROM exchangeRates WHERE currencyCode = 'VES');

UPDATE exchangeRates
   SET exchangeRate = exchangeRate * (
     SELECT value
       FROM (SELECT bolivar.exchangeRate AS value,
                    ABS(JULIANDAY(bolivar.date) - JULIANDAY(exchangeRates.date)) AS days,
                    bolivar.source IS NOT exchangeRates.source AS isOtherSource
               FROM exchangeRates bolivar
              WHERE bolivar.currencyCode = 'VES')
      ORDER BY CAST(days AS INTEGER), isOtherSource, days
      LIMIT 1
   )
 WHERE exchangeRateCurrency IS NULL
   AND ((currencyCode = 'EUR' AND exchangeRate > 20
         AND COALESCE((SELECT settingValue FROM userSettings
                        WHERE settingKey = 'preferredCurrency'), 'USD')
             IN ('USD', 'VES'))
     OR (currencyCode NOT IN ('USD', 'VES', 'EUR')
         AND (SELECT settingValue FROM userSettings
               WHERE settingKey = 'preferredCurrency') = 'VES'));

-- The rates in other currency are the same case, but now what the user typed is
-- how many of them a dollar is worth.
UPDATE exchangeRates
   SET exchangeRateCurrency = (SELECT settingValue FROM userSettings
                                WHERE settingKey = 'preferredCurrency')
 WHERE (SELECT settingValue FROM userSettings
         WHERE settingKey = 'preferredCurrency')
       NOT IN ('USD', 'VES', currencyCode)
   AND currencyCode <> 'USD'
   AND COALESCE(source, 'manual') NOT IN ('bcv', 'paralelo')
   AND NOT EXISTS (SELECT 1 FROM exchangeRates WHERE currencyCode = 'USD');

UPDATE exchangeRates
   SET exchangeRate = exchangeRate / (
     SELECT value
       FROM (SELECT dollar.exchangeRate AS value,
                    ABS(JULIANDAY(dollar.date) - JULIANDAY(exchangeRates.date)) AS days
               FROM exchangeRates dollar
              WHERE dollar.currencyCode = 'USD')
      ORDER BY days
      LIMIT 1
   )
 WHERE (SELECT settingValue FROM userSettings
         WHERE settingKey = 'preferredCurrency')
       NOT IN ('USD', 'VES', currencyCode)
   AND currencyCode <> 'USD'
   AND COALESCE(source, 'manual') NOT IN ('bcv', 'paralelo')
   AND exchangeRateCurrency IS NULL;

UPDATE exchangeRates
   SET currencyCode = (SELECT settingValue FROM userSettings
                        WHERE settingKey = 'preferredCurrency'),
       exchangeRate = 1.0 / exchangeRate
 WHERE currencyCode = 'USD'
   AND (SELECT settingValue FROM userSettings
         WHERE settingKey = 'preferredCurrency') NOT IN ('USD', 'VES');

-- What is left says that a dollar is worth something else than a dollar
DELETE FROM exchangeRates WHERE currencyCode = 'USD';

UPDATE exchangeRates SET exchangeRateCurrency = NULL
 WHERE exchangeRateCurrency = 'USD';

-- ------------------------------- Transactions -------------------------------

-- The transfers created by the assistant took money from the account that
-- should receive it, and the other way around.
UPDATE transactions SET value = -value WHERE type = 'T' AND value < 0;

-- The amount received was not always saved, and then the app took the one sent
-- even if the accounts had different currencies. Do not change those balances.
UPDATE transactions
   SET valueInDestiny = value
 WHERE type = 'T'
   AND valueInDestiny IS NULL
   AND (SELECT currencyId FROM accounts WHERE id = accountID) <>
       (SELECT currencyId FROM accounts WHERE id = receivingAccountID);

-- The rate of a transfer is the one between its accounts. There were also some
-- to the preferred currency, some upside down, and some of transfers that have
-- nothing to convert.
UPDATE transactions
   SET exchangeRateApplied = NULL, exchangeRateSource = NULL
 WHERE type = 'T'
   AND (SELECT currencyId FROM accounts WHERE id = accountID) =
       (SELECT currencyId FROM accounts WHERE id = receivingAccountID);

UPDATE transactions
   SET exchangeRateApplied = valueInDestiny / value
 WHERE type = 'T'
   AND value > 0
   AND valueInDestiny > 0
   AND (SELECT currencyId FROM accounts WHERE id = accountID) <>
       (SELECT currencyId FROM accounts WHERE id = receivingAccountID);

-- In the rest, it says how much of the preferred currency one unit of the
-- account was worth. It did not say which one that was, and the previous version
-- saved the price of the bolivar upside down for some accounts.

-- A bolivar is never worth more than a dollar or a euro
UPDATE transactions
   SET exchangeRateApplied = 1.0 / exchangeRateApplied
 WHERE type <> 'T'
   AND exchangeRateApplied > 1
   AND (SELECT currencyId FROM accounts WHERE id = accountID) = 'VES'
   AND COALESCE((SELECT settingValue FROM userSettings
                  WHERE settingKey = 'preferredCurrency'), 'USD')
       IN ('USD', 'EUR', 'VES');

-- And a dollar or a euro are worth many bolivars. The downloaded price was the
-- one of the dollar, or the one of the euro while it was the preferred one.
UPDATE transactions
   SET exchangeRateApplied = 1.0 / exchangeRateApplied
 WHERE type <> 'T'
   AND exchangeRateApplied > 0
   AND exchangeRateApplied < 1
   AND (exchangeRateApplied < 0.05
     OR (SELECT settingValue FROM userSettings
          WHERE settingKey = 'preferredCurrency') = 'VES')
   AND CASE (SELECT currencyId FROM accounts WHERE id = accountID)
         WHEN 'USD' THEN NOT (
           COALESCE(exchangeRateSource, '') IN ('bcv', 'paralelo')
           AND COALESCE((SELECT settingValue FROM userSettings
                          WHERE settingKey = 'preferredCurrency'), 'USD') = 'EUR')
         WHEN 'EUR' THEN exchangeRateSource = 'manual'
         ELSE 0
       END;

-- Say in which currency each one is, only when it is known. Without it, the app
-- converts with the rates of the day of the transaction.
UPDATE transactions
   SET exchangeRateCurrency = CASE (SELECT currencyId FROM accounts WHERE id = accountID)
         WHEN 'VES' THEN
           CASE COALESCE((SELECT settingValue FROM userSettings
                           WHERE settingKey = 'preferredCurrency'), 'USD')
             WHEN 'EUR' THEN 'EUR'
             WHEN 'VES' THEN 'USD'
             ELSE CASE WHEN exchangeRateSource IN ('bcv', 'paralelo') THEN 'USD'
                       ELSE COALESCE((SELECT settingValue FROM userSettings
                                       WHERE settingKey = 'preferredCurrency'), 'USD')
                  END
           END
         WHEN 'USD' THEN CASE WHEN exchangeRateApplied > 20 THEN 'VES' END
         WHEN 'EUR' THEN CASE WHEN exchangeRateApplied > 20
           AND COALESCE(exchangeRateSource, '') NOT IN ('bcv', 'paralelo')
           THEN 'VES' END
       END
 WHERE type <> 'T'
   AND exchangeRateApplied > 0;
