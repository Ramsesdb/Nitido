-- v35: recurrent incomes and expenses agreed in another currency than the one of
-- the account. No amount changes until the user chooses it.

ALTER TABLE transactions ADD COLUMN fixedValue REAL;
ALTER TABLE transactions ADD COLUMN fixedCurrency TEXT;
ALTER TABLE transactions ADD COLUMN fixedRateSource TEXT;
