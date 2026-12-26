-- v32: adds exchangeRateCurrency to the exchange rates and the transactions.
-- AppDB does it before running this file: v30 also needs those columns, and the
-- development builds that had already run it do not have them.
SELECT 1;
