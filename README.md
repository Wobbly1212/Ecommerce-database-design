# E-Commerce Database Design

A complete **relational database design** for an e-commerce platform — covering requirement analysis, ER modeling, normalization to 3NF, and a **runnable SQL implementation** (DDL, sample data, and analytical queries).

> The design diagrams and report live in `docs/`; the executable schema lives in `sql/`. The schema targets **PostgreSQL** and also loads on **SQLite 3** (verified — see [Running the SQL](#running-the-sql)).

## Project Objective

Model an e-commerce system capable of managing:
- Physical and digital products
- Services (subscriptions and training programs)
- Customers (individuals and companies)
- Orders, deliveries, reviews, inventory
- Supplier management and framework contracts

## Design Process

| Phase | Description |
|-------|-------------|
| **1. Requirement Analysis** | Extracted static (entities, attributes) and dynamic (operations) specifications |
| **2. Conceptual ER Design** | Entity-Relationship Diagram with cardinalities, roles, and generalizations |
| **3. ER Restructuring** | Eliminated generalizations and multivalued attributes for relational compatibility |
| **4. Logical Schema** | Mapped ER to tables with primary/foreign keys following relational design standards |
| **5. Normalization** | Verified all relations up to Third Normal Form (3NF) |
| **6. SQL Implementation** | Logical schema realized as runnable DDL (`sql/schema.sql`), sample data (`sql/seed.sql`), and 8 analytical queries (`sql/queries.sql`). |

## The SQL

| File | Contents |
|------|----------|
| [`sql/schema.sql`](sql/schema.sql) | `CREATE TABLE` DDL for all 18 relations, 3NF, with primary/foreign keys, `CHECK` constraints, and FK indexes. The `customer → {individual, company}` and `item → {product, subscription, training_program}` generalizations are mapped as subclass tables sharing the superclass key. |
| [`sql/seed.sql`](sql/seed.sql) | A small, internally-consistent dataset (customers, catalogue, orders, reviews, suppliers). |
| [`sql/queries.sql`](sql/queries.sql) | 8 example queries: order totals, top sellers, average ratings, lifetime spend, inventory health, supplier sourcing, the service catalogue, and active contracts. |

A few attributes are typed more strictly than the diagram (phone/tracking numbers as `VARCHAR`, restock/contract fields as `DATE`, money as `NUMERIC`, ratings with a `1..5 CHECK`); these deviations are flagged inline in `schema.sql`.

## Running the SQL

```bash
# PostgreSQL
createdb ecommerce
psql ecommerce -f sql/schema.sql -f sql/seed.sql
psql ecommerce -f sql/queries.sql

# SQLite (quick, no server)
sqlite3 ecommerce.db < sql/schema.sql
sqlite3 ecommerce.db < sql/seed.sql
sqlite3 -header -column ecommerce.db < sql/queries.sql
```

## Diagrams

| Diagram | Preview |
|---------|---------|
| Entity-Relationship Diagram | [ERD.png](docs/ERD.png) |
| Restructured ER | [Restructured_ER.png](docs/Restructured_ER.png) |
| Relational Model | [Relational_Model.png](docs/Relational_Model.png) |

## Project Structure

```
Ecommerce-database-design/
├── docs/
│   ├── ERD.png                      # Entity-Relationship Diagram
│   ├── Restructured_ER.png          # Restructured ER Diagram
│   ├── Relational_Model.png         # Relational Model
│   └── The E-commerce Platform.pdf  # Full documentation
├── sql/
│   ├── schema.sql                   # CREATE TABLE DDL (3NF)
│   ├── seed.sql                     # sample data
│   └── queries.sql                  # example analytical queries
├── LICENSE
└── README.md
```

## Use Cases

- Academic and course submissions
- Database design portfolio
- System architecture documentation
- Prototyping backend schema for e-commerce apps

## Author

**Diako Darabi**
*Information Systems and Databases — Course Project*
Supervisor: Prof. Mauro Iacono

## License

This project is licensed under the [MIT License](LICENSE).
