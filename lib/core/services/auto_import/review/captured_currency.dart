/// The currency that a captured movement is saved in: there are no accounts in
/// USDT, its movements are saved as dollars.
String capturedCurrency(String currencyId) =>
    currencyId == 'USDT' ? 'USD' : currencyId;
