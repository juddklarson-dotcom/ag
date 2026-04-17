# Recommendation: Better Storage for AI-Usable Garden Robot Knowledge

## Short answer

A giant Markdown file is a **good human document** but a **poor canonical machine store**.

For future AI tools, the best default is usually:

1. **A structured relational store as the source of truth**
2. **JSON-based exports with a schema for portability**
3. **Optional derived indexes** for full-text, vector search, or graph traversal

For your use case, I would **not** make a graph database the primary store by default.

I would recommend one of these two foundations:

- **Best local / single-user default:** `SQLite + normalized tables + FTS5 + JSON fields`
- **Best multi-user / server default:** `PostgreSQL + normalized tables + JSONB + full-text + optional pgvector`

If later you find that your main queries are genuinely relationship-heavy, then add:

- **Neo4j or another graph database as a secondary graph view**, not as the canonical source

## Why the Markdown file is weak for AI tools

The problem is not that Markdown is unreadable. Modern models can read Markdown just fine.

The problem is that a single large `.md` file is weak at:

- precise field-level updates
- validation
- deduplication
- stable IDs
- structured citations
- partial retrieval
- multi-hop queries like "show all rejected mobility options that were ruled out because of soil disturbance"
- automatic export into different retrieval systems

Microsoft's current GraphRAG docs are a useful signal here: their indexing pipeline is designed to extract structured data from unstructured text, and the pipeline stores outputs as **Parquet tables by default**, while embeddings go to a vector store, rather than treating one raw document blob as the final system of record [R1]. GraphRAG also accepts structured **JSON** and **CSV** input, not just plain text [R2].

That strongly suggests a better pattern:

- keep prose documents for humans
- keep structured records for machines

## Token efficiency as a first-class criterion

If the goal is "future AI tools should use this efficiently," token efficiency should be treated as a primary requirement, not just a side benefit.

### What token efficiency actually means here

For a knowledge store, token efficiency is mainly about whether a tool can retrieve:

- only the relevant rows
- only the relevant fields
- with stable IDs instead of repeated prose
- with citations attached once instead of copied repeatedly

The biggest token savings usually do **not** come from choosing the most sophisticated database. They usually come from choosing a storage model that makes it easy to avoid sending irrelevant text to the model.

### How the options compare on token efficiency

| Option | Token efficiency for LLM use | Why |
|---|---|---|
| One large Markdown file | Poor | Retrieval usually drags in long prose blocks, duplicated rationale, and extra sections that are irrelevant to a narrow question. |
| Raw JSON files | Moderate | Better than Markdown if the tool can pick exact objects, but still awkward if knowledge is split across many related files. |
| SQLite relational store | Very good | SQL can return narrow field sets and only the rows needed for the prompt, which minimizes serialization overhead. |
| PostgreSQL relational store | Very good | Same core token advantages as SQLite, with better support for multi-user systems and derived indexes. |
| Graph database | Variable | Can be excellent for relationship-heavy questions, but often expands into verbose node-edge payloads for ordinary field/value queries. |
| Parquet | Good for batch extraction, weak for interactive editing | Efficient for pipelines, but not the nicest direct authoring surface. |

### Why relational storage wins on token efficiency

Relational storage is efficient for models because it encourages compact retrieval shapes like:

- `parameter_id`, `name`, `recommended_low`, `recommended_high`, `unit`
- `option_id`, `status`, `brief_reason`
- `source_id`, `title`, `url`

That means an AI tool can build prompts from compact records instead of paragraphs.

For example, a future tool can ask:

`SELECT name, recommended_low_numeric, recommended_high_numeric, unit FROM parameters WHERE subsystem_id = 'power';`

instead of loading an entire prose section on batteries.

### Why graph databases are not automatically token-efficient

Graph databases help token efficiency only when the question is naturally graph-shaped, such as:

- "which rejected mobility options share the same failure reason?"
- "which parameters are supported by the same evidence cluster?"

For simpler questions, graph output is often less compact than relational output because the tool still has to serialize:

- nodes
- edges
- labels
- properties

That can increase prompt size instead of reducing it.

### Token-efficiency verdict

If token efficiency is weighted heavily, the recommendation becomes even stronger:

1. **SQLite** is the best local-first default
2. **PostgreSQL** is the best shared-system default
3. **Graph databases** should be added only when graph traversal is a dominant query pattern

## The main storage options

### Option 1: SQLite as the canonical store

**What it is**

- one `.sqlite` database file
- relational tables for parameters, options, evidence, sources, claims, and decisions
- built-in JSON functions
- FTS5 full-text index for notes and explanations

**Why it is a strong fit**

- very easy for local tools and scripts to open
- one file is easy to back up, move, and version
- supports SQL, full-text search, and JSON in one place
- no server required

SQLite's JSON support is built in by default as of 3.38.0, and SQLite added on-disk JSONB in 3.45.0, though SQLite explicitly says its JSONB is an internal format and should be treated as an opaque BLOB [R3]. SQLite also includes FTS5 for full-text search [R4]. If you want patch-like sync or undo, SQLite's session extension can record changesets and patchsets for tables [R5].

**Why it is not perfect**

- weaker than Postgres for concurrent multi-user writes
- fewer built-in enterprise features
- SQLite's JSONB is not the same as PostgreSQL JSONB, and SQLite explicitly does **not** claim O(1) lookup for it [R3]

**Best use case**

- one person or a small local workflow
- MCP tools, local scripts, desktop agents, notebooks

### Option 2: PostgreSQL as the canonical store

**What it is**

- server database
- relational tables as the core model
- `jsonb` for flexible fields
- built-in full-text search
- optional `pgvector` if you want embedding search in the same database

**Why it is a strong fit**

- strongest all-around choice if multiple services or users will read/write the data
- `jsonb` is fast, indexed, and mature
- relational tables handle structured facts cleanly
- full-text and vector search can live in the same system

PostgreSQL's docs explicitly say most applications should prefer `jsonb`, because it is stored in a decomposed binary format, is significantly faster to process than plain `json`, and supports indexing [R6]. PostgreSQL also has mature built-in full-text search [R7]. The official `pgvector` project lets Postgres store vectors and query nearest neighbors, including filtered searches and HNSW indexes [R8].

**Why it is not perfect**

- more operational overhead than SQLite
- more setup than you need for a personal knowledge base
- tempting to overbuild too early

**Best use case**

- team usage
- multiple agent services
- APIs and dashboards
- a system that may later grow into production

### Option 3: Graph database as the canonical store

**What it is**

- data stored as nodes, relationships, and properties
- queries focus on traversals, pathfinding, neighborhood expansion, and relationship patterns

**Why people recommend it**

- it is great when the relationships are the product
- it is strong for multi-hop exploration, lineage, entity resolution, and "what connects X to Y?" queries

Neo4j's own materials make the case clearly: graph databases store nodes, relationships, and properties, and are especially useful when you want to work with connected data and graph traversal [R9][R10].

**Why I would not choose it first here**

- your knowledge is not primarily a relationship network; it is primarily a **design spec with structured records**
- most updates are likely to be field edits, new options, new citations, revised parameter ranges, and status changes
- graph stores are excellent once you already know the entity and relationship model you need, but they are often a poor place to start for knowledge that still needs schema stabilization
- GraphRAG itself is expensive to build and maintain: Microsoft says graph extraction is roughly **75% of indexing cost** in standard GraphRAG [R11]

Neo4j's GraphRAG materials are also revealing for architecture: they describe GraphRAG as extracting entities and relationships from text, but Microsoft's GraphRAG docs store outputs as Parquet tables by default and treat graph extraction as an indexing pipeline, not a universal default source-of-truth format [R1][R11].

**Best use case**

- once you need questions like:
  - "which rejected options share the same failure reason?"
  - "which parameter recommendations depend on the same evidence cluster?"
  - "show all options two hops away from soil compaction concerns"

**My verdict on graph for your case**

- **good secondary layer**
- **not the best first storage layer**

### Option 4: Document database like MongoDB

**What it is**

- JSON-like documents with flexible schema

MongoDB emphasizes a flexible document model and recommends structuring data based on access patterns, especially when data that is accessed together should be stored together [R12].

**Why it is attractive**

- easy to store nested objects
- natural fit if your records are mostly self-contained documents

**Why I would not choose it here**

- weaker than relational storage for strongly structured cross-record integrity
- more awkward for citation joins, validation rules, and comparison queries across many related record types
- your data has clear relational structure: parameters, options, sources, claims, decisions, evidence links

**Best use case**

- if your knowledge base becomes mostly standalone design objects with only light cross-linking

### Option 5: Parquet / data-lake style tables

**What it is**

- columnar files, usually for analytics and batch pipelines

Apache Parquet is a column-oriented format designed for efficient storage and retrieval and is widely supported across languages and analytics tools [R13].

**Why it is attractive**

- efficient for analytics
- excellent for snapshots, pipelines, and derived tables
- already used as default GraphRAG output [R1]

**Why I would not choose it as the primary store**

- poor fit for frequent small edits
- awkward as an authoritative editing surface
- better for exports, snapshots, or warehouse-style reads than day-to-day knowledge maintenance

**Best use case**

- batch exports
- analytics
- archival snapshots
- derived artifacts for ML / RAG indexing

### Option 6: Raw JSON files with JSON Schema

**What it is**

- records stored directly as JSON files
- validated against JSON Schema

JSON Schema is specifically for annotating and validating the structure and constraints of JSON documents [R14].

**Why it is attractive**

- simple
- portable
- easy for AI tools to ingest
- easy to validate in CI

**Why it is not enough on its own**

- weak query ergonomics compared with SQL
- harder to manage updates, deduplication, and cross-record joins at scale
- full-text and semantic retrieval still need extra tooling

**Best use case**

- interchange format
- repo-friendly exports
- API contracts
- test fixtures

## What I recommend instead of one big Markdown file

### Recommended architecture

Use a **hybrid model**:

1. **Canonical storage**
   - SQLite if local-first
   - PostgreSQL if multi-user/service-first

2. **Structured schema**
   - normalized tables for core entities
   - JSON fields only where flexibility is genuinely useful

3. **Derived retrieval layers**
   - full-text index for explanations and notes
   - vector index only if you want semantic search
   - graph projection only if you later need relationship-heavy queries

4. **Human-facing docs**
   - generate Markdown or HTML reports from the structured store
   - do not treat the generated report as the canonical record

## My concrete recommendation

### If you want the simplest good system

Use:

- **SQLite**
- tables for `parameters`, `options`, `sources`, `citations`, `claims`, `decisions`, `subsystems`
- **FTS5** for long explanations
- **JSON Schema** for import/export payloads
- optional generated Markdown views

This is the best balance of:

- AI usability
- token efficiency
- simplicity
- portability
- low operational burden

### If you expect this to become a serious shared system

Use:

- **PostgreSQL**
- normalized relational schema
- `jsonb` for flexible fields
- built-in full-text search
- optional `pgvector`
- optional Neo4j graph projection later

### When a graph database becomes justified

Add a graph layer only when at least one of these becomes central:

- multi-hop reasoning over explicit relationships
- heavy entity resolution
- path queries are common
- you want to ask structural questions more often than field/value questions
- the graph itself becomes a maintained asset, not just an index

If those are not true yet, a graph database is likely premature.

## Suggested schema shape

Even if you do not implement it yet, this is the structure I would design for:

### Core tables

- `subsystems`
  - `id`
  - `name`
  - `description`

- `parameters`
  - `id`
  - `subsystem_id`
  - `name`
  - `unit`
  - `min_acceptable`
  - `recommended_low`
  - `recommended_high`
  - `max_practical`
  - `rationale_summary`
  - `status`

- `options`
  - `id`
  - `subsystem_id`
  - `name`
  - `category`
  - `status` (`chosen`, `alternate`, `rejected`)
  - `brief_reason`
  - `details`

- `claims`
  - `id`
  - `text`
  - `claim_type`
  - `confidence`

- `sources`
  - `id`
  - `title`
  - `url`
  - `publisher`
  - `source_type`
  - `accessed_at`

- `citations`
  - `id`
  - `claim_id`
  - `source_id`
  - `note`

- `decision_links`
  - `id`
  - `from_type`
  - `from_id`
  - `relation`
  - `to_type`
  - `to_id`

### Why this shape works

- easy for SQL tools
- easy for LLM tools
- easy to export as JSON
- graph can later be generated from `decision_links`

That last point is important: if you store clean IDs and explicit relations in a relational DB, you can always **project** it into a graph later. The reverse migration is usually more annoying.

## Best practical decision

If I were setting this up today, on **March 13, 2026**, I would choose:

- **SQLite as the canonical store**
- **JSON exports validated with JSON Schema**
- **FTS5 for search**
- **no graph database yet**

Then I would add one of these only if needed:

- **pgvector or a vector store** for semantic retrieval
- **Neo4j** for explicit graph traversal over mature relationship data
- **Parquet snapshots** for analytics or offline indexing

## Bottom line

The best storage format for future AI tools is usually **not** "the smartest database type."

It is usually:

- the most **structured**
- the most **queryable**
- the most **validatable**
- the most **token-efficient to retrieve from**
- the easiest to **update incrementally**
- and the easiest to **export into other forms**

For this garden robot knowledge base, that points to:

- **relational first**
- **JSON for interchange**
- **graph only when the relationships themselves become first-class**

## Sources

- [R1] Microsoft GraphRAG overview: <https://microsoft.github.io/graphrag/index/overview/>
- [R2] Microsoft GraphRAG inputs: <https://microsoft.github.io/graphrag/index/inputs/>
- [R3] SQLite JSON functions and JSONB: <https://www.sqlite.org/json1.html>
- [R4] SQLite FTS5: <https://www.sqlite.org/fts5.html>
- [R5] SQLite session extension: <https://www.sqlite.org/sessionintro.html>
- [R6] PostgreSQL JSON types / `jsonb`: <https://www.postgresql.org/docs/16/datatype-json.html>
- [R7] PostgreSQL full-text search: <https://www.postgresql.org/docs/18/textsearch.html>
- [R8] pgvector official project: <https://github.com/pgvector/pgvector>
- [R9] Neo4j graph database overview: <https://neo4j.com/docs/getting-started/graph-database/>
- [R10] Neo4j GraphRAG overview: <https://neo4j.com/labs/genai-ecosystem/graphrag/>
- [R11] Microsoft GraphRAG methods: <https://microsoft.github.io/graphrag/index/methods/>
- [R12] MongoDB data modeling: <https://www.mongodb.com/docs/manual/data-modeling/>
- [R13] Apache Parquet overview: <https://parquet.apache.org/docs/overview/>
- [R14] JSON Schema docs: <https://json-schema.org/docs>
