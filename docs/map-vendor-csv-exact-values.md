# Map a vendor CSV without losing leading zeros or exact decimals

An account code and a credit limit can both look numeric in a CSV. They need different types at the destination. An identifier such as 000401 is text, and a credit limit such as 123456789012.123456789 needs a decimal-aware path.

This synthetic CSV makes the distinction visible:

```csv
account_code,credit_limit
000401,123456789012.123456789
```

The field mapping sends account_code to customer_id and keeps it as a string. Review that mapping with the operator who knows what both fields mean. Declare the amount as a number in the flat destination contract and parse it with decimal precision before validation.

```python
from decimal import Decimal

source = {"account_code": "000401", "credit_limit": "123456789012.123456789"}
assert source["account_code"] == "000401"
assert str(Decimal(source["credit_limit"])) == "123456789012.123456789"
```

The reviewed transform produces this output:

```json
{"customer_id":"000401","credit_limit":123456789012.123456789}
```

A JSON number can still lose precision in the downstream reader. In Python, use json.loads(payload, parse_float=Decimal) if you control that reader. For a later file, compare the incoming shape against the approved mapping before reuse. A renamed field needs review even when its sample values look familiar.

I build Schema Mapper. The example files and the saved decisions are available in the [vendor mapping walkthrough](https://schema.contentsweep.ai/guides/vendor-csv-to-app-contract).

AI assistance was used to draft this article. The outputs above come from synthetic examples.
