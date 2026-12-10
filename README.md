# Schema Mapper

<!-- contentsweep-proven-capability:begin -->
> Turn reviewed vendor field decisions into a transform the next delivery can reuse.

An approved mapping, a reusable transform, exact-value transformed rows and a drift decision. The transform uses the matching runtime.

Flat schemas and documented primitive casts, explicit reviewed business meanings and fingerprint-bound approval. Python 3.12+ and matching 2.0.0b2 runtime; hosted source limit 1 MiB. Local CLI/SDK/MCP and hosted preview/validation are free. Optional hosted approved artifact download is $9 once; no subscription.

The local MCP demo stops unresolved approval, preserves identifier 000401 and decimal 123456789012.123456789, generates a reusable transform, accepts compatible input, and stops structural drift.

[Set up the handoff](https://schema.contentsweep.ai/integrate#workflow-handoff) · [Runnable workflow](https://schema.contentsweep.ai/demos/vendor-mapping) · [Recorded output](https://schema.contentsweep.ai/demos/vendor-mapping/expected.json)
<!-- contentsweep-proven-capability:end -->


<!-- agent-current-status:start -->
## Current status — November 20, 2026

Current free runtime download: 2.0.0b2, Python 3.12+. Local CLI/SDK/stdio MCP need no hosted key. Optional hosted preview and validation are free; one approved artifact download is $9 once. Generated wrappers require the matching runtime. The hosted download is a one-time purchase. The local stdio server is available in the [official MCP Registry record](https://registry.modelcontextprotocol.io/v0.1/servers/ai.contentsweep%2Fschema-mapper/versions/1.0.0). For an MCPB-compatible client, [download the 1.0.0 MCP bundle](https://github.com/founder-sweep/contentsweep-schema-mapper/releases/download/mcpb-v1.0.0/contentsweep-schema-mapper-1.0.0.mcpb). The bundle contains Schema Mapper 2.0.0b2 and requires Python 3.12 on Apple Silicon macOS or x86-64 Linux.

[Agent setup](https://schema.contentsweep.ai/integrate) · [Product skill](https://schema.contentsweep.ai/SKILL.md) · [Task-to-tool reference](https://schema.contentsweep.ai/agent-assets/TOOL_REFERENCE.md). Skills support Codex and Claude Code and grant no upload, business-meaning approval, spending or destination-write permission. Historical test notes below retain their original scope; synthetic/internal qualification is not paid adoption.
<!-- agent-current-status:end -->

Turn a vendor CSV into a reviewed mapping and reusable Python transform.

**[Try the free hosted example](https://schema.contentsweep.ai/?campaign=github-launch)** · **[See the sample artifact](https://schema.contentsweep.ai/sample)** · **[Working guides](https://schema.contentsweep.ai/guides)**

The Apache-2.0 local CLI, Python SDK and stdio MCP server are free. The optional hosted workflow offers free preview and full-record validation, then a **one-time $9 approved artifact download**. Saved-artifact reuse is free. The hosted source limit is 1 MiB. No subscription and no model calls.

## What it does

Infer a bounded flat CSV/JSON/JSONL schema, propose correspondences to an explicit target contract, show evidence and ambiguity, require a named review, validate all actual records, and generate a versioned mapping plus Python runtime wrapper. Leading-zero identifiers remain text. Decimal values remain exact. Structural or format changes require review.

Names and types do not establish business meaning. Review every correspondence and cast with the vendor. Scores rank candidates; they are not probabilities.

## One-command synthetic handoff

From the example repository, run this with Python 3.12 or later:

```bash
bash demo/quickstart.sh
```

The script verifies the wheel and sample files, installs the free runtime in a new demo directory, and approves the supplied synthetic decisions. The same `handoff.json` produces two transformed deliveries and a receipt for each. Both keep customer ID `000401` and the exact decimal `123456789012.123456789`. Review `drift.json` for the changed header and `transform.py` for the reusable transform.

## Install

Python **3.12+** is required. From this source checkout:

```bash
python -m venv .venv
.venv/bin/python -m pip install .
.venv/bin/python -m mcp_products.schema_mapper --help
```

Alternatively download the matching wheel from https://schema.contentsweep.ai/runtime/download and install the saved file with `python -m pip install PATH_TO_WHEEL`. No PyPI publication is claimed.

## Review and transform a synthetic example

```bash
schema-map map examples/schema-mapper/vendor.csv --target examples/schema-mapper/customer.schema.json --out proposal.json
schema-map review proposal.json
schema-map resolve proposal.json --decisions examples/schema-mapper/decisions.json --out resolved.json
schema-map review resolved.json
```

For this synthetic example, the reviewed choices are account_code → customer_id, givenName → first_name, enabled → active. Copy mapping_fingerprint from the resolved review and substitute it below:

```bash
schema-map approve resolved.json --expect REVIEWED_FINGERPRINT --reviewer "Your reviewer name" --user local-user --vendor demo-vendor --domain customer-imports --out approved.json
schema-map transform approved.json examples/schema-mapper/vendor.csv --user local-user --vendor demo-vendor --domain customer-imports --out output.jsonl --receipt receipt.json
schema-map generate approved.json --out transform.py
```

The generated Python imports the matching free runtime; it is not self-contained. The hosted ZIP contains mapping.approved.json, transform.py, validation-receipt.json and README.txt. It does not contain transformed source records. The free sample's README contains a complete reproducible source recipe.

## Local MCP quickstart

```bash
python -m pip install '.[mcp]'
python -m mcp_products.schema_mapper.mcp
```

Configure a trusted local MCP client with your absolute Python path and arguments `-m mcp_products.schema_mapper.mcp`. The process uses its launching user's local filesystem permissions. Its nine tools cover inference, proposals, review, resolution, approval, drift, validation and transformation. It is a stdio server; the hosted purchase site is an ordinary web application.

## Supported bounds and tests

See SUPPORT.md. Core files are at most 4 MiB, with 50,000 rows, 128 primitive fields, strict UTF-8 and a documented flat JSON Schema subset. Hosted sources have a smaller 1 MiB cap. Nested values, locale/date conversions and arbitrary scripts are unsupported.

```bash
python -m pip install '.[mcp,service]' pytest
python -m pytest -q tests
```

The examples are synthetic. Test coverage is not customer validation, measured time savings, a security certification or a claim of commercial superiority. The hosted workflow processes uploaded sources on its server; read its [privacy and retention statement](https://schema.contentsweep.ai/privacy).

Content Sweep LLC · https://schema.contentsweep.ai · founder@contentsweep.ai

<!-- contentsweep-skill-distribution:begin -->
## Install the agent skill

Install this skill in the intended project, then choose the coding agents you use:

```sh
npx skills add founder-sweep/contentsweep-schema-mapper --skill review-schema-mapping
```

For Claude Code, add the ContentSweep marketplace and install this product:

```sh
claude plugin marketplace add founder-sweep/contentsweep-supplier-feed-examples
claude plugin install contentsweep-schema-mapper@contentsweep
```

The marketplace contains Supplier Feeds, Data Quality Gate, Inspector, Schema Mapper, DAG Doctor and Deployment Fixer. Each plugin loads its existing product skill and companion references. Installation grants no upload, spending, business-rule approval or destination-write permission. MCP connections and runtime dependencies are configured separately using the bundled [agent setup](skills/contentsweep-schema-mapper/AGENT_SETUP.md). Review the supported scope, privacy, free/local options and current hosted pricing before use.
<!-- contentsweep-skill-distribution:end -->

<!-- contentsweep-client-distribution:begin -->
## Gemini, Kilo, Cline and Cursor

Proven reviewed vendor mapping with exact identifiers and decimals, reusable transforms and drift stops. Includes a repeatable local MCP demo.

Follow [client installation and recovery](CLIENTS.md). Native configuration examples, required settings, the existing skill and supported scope are included. Catalog submission and acceptance are recorded separately.
<!-- contentsweep-client-distribution:end -->

<!-- contentsweep-product-demo:begin -->
## Reproduce the product demo

Review a vendor mapping without losing identifiers or decimals.

[Public walkthrough](https://schema.contentsweep.ai/demos/vendor-mapping) · [Runnable package](demo/README.md) · [Native agent evidence](demo/agent-evidence.json)

Owned synthetic input, actual recorded output, expected stop cases, checksums, installation and pricing. The page reports native agent verification separately from deterministic MCP checks. Live hosted execution uses your own private credentials and explicit evaluation allowance.
<!-- contentsweep-product-demo:end -->

## Vendor CSV guide

[Map a vendor CSV without losing leading zeros or exact decimals](docs/map-vendor-csv-exact-values.md) shows how to review field meanings and preserve both kinds of values through a transform.
