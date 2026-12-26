package com.nitido.app

/**
 * Finds the passwords and one-time codes of the banks, so they are never saved.
 *
 * The same code as `secret_codes.dart`, that has the explanations.
 * A test of Dart checks that the patterns are equal.
 */
object SecretCodes {
    private const val WORD =
        """(?<![a-zà-ÿ])(?:claves?|otp|tokens?|contrase[ñn]as?|passwords?|passcodes?|pin|n[uú]mero secreto|verification code|(?:c[oó]digos?|codes?)(?!\s+(?:de |del )?(?:la |tu |su )?(?:(?:operaci[oó]n|transacci[oó]n|referencia|ref|aprobaci[oó]n|comercio|cliente|afiliad[oa]|agencia|terminal|producto|cuenta|movimiento|rastreo|barras|postal)(?![a-zà-ÿ])|(?:autorizaci[oó]n|banco)[\s:#]*\d)))(?![a-zà-ÿ])"""
    private const val CODE =
        """(?<![\d.,/]|[\dvjg]-)(?:\d{4,8}|\d{3}[ -]\d{3})(?![\d/]|[.,-]\d)"""
    private const val MONEY = """(?<![a-zà-ÿ])(?:bs\.?s?|usd|ves|\$)\.?\s*\d"""
    private const val OTHER_DATA =
        """(?<![a-zà-ÿ])(?:ref(?:erencia)?(?![a-zà-ÿ])|nro|n[uú]m(?:ero)?\.? de|rif|c[eé]dula|terminad[oa])|#|[.!?]\s"""
    private const val GAP =
        """(?:$MONEY[\d.,]*|(?<!\d)\d{1,3}(?!\d)|[-/]\d{4}(?!\d)|0\d{3}-\d{7}|\d{9,}|(?!$MONEY|$OTHER_DATA)[^\d]){0,80}?"""

    private val CODES = listOf(
        """($WORD$GAP)($CODE)()""",
        """()($CODE)(\s*(?:es|is|como|as)\s+(?:[^\s\d.]+\s+){0,3}?$WORD)""",
        """()($CODE)(\s+(?:para|to)\s+(?:autorizar|confirmar|verificar|completar|validar|authorize|confirm|verify|complete)(?![a-zà-ÿ]))""",
        """((?<![a-zà-ÿ])(?:usa|use|ingresa|introduce|utiliza)\s+(?:el |la )?)($CODE)(\s+(?:para|como|en (?:tu|su|la|el))(?![a-zà-ÿ]))""",
    ).map { Regex(it, RegexOption.IGNORE_CASE) }

    private val DONE_MOVEMENT = Regex(
        """(?:(?<![a-zà-ÿ])(?<!no )(?:recibiste|has recibido|te transfirieron|pagaste|enviaste|transferiste|retiraste|realizaste|hiciste|(?:recibid|realizad|abonad|acreditad|debitad|aprobad|procesad|efectuad|exitos)[oa]s?|se (?:acredit|abon|debit|cobr)[oó])|(?:^|\n)(?:compra|consumo|pago|retiro|transferencia) por)(?![a-zà-ÿ])""",
        RegexOption.IGNORE_CASE,
    )

    private val INVISIBLE = Regex("""[\u0300-\u036f\u200b-\u200f\u2060\ufeff]""")

    /** Null if the text is only to give a code. */
    fun remove(text: String): String? {
        val clean = text.replace(INVISIBLE, "")
        val result = CODES.fold(clean) { value, code -> value.replace(code, "$1****$3") }

        return when {
            result == clean -> text
            DONE_MOVEMENT.containsMatchIn(clean) -> result
            else -> null
        }
    }
}
