# No-Code AI Agent for WooCommerce using Flowise

**Tags:** `ai`, `woocommerce`, `nocode`, `flowise`

---

## Introduction

What if your WooCommerce store had an AI assistant you could simply ask:

> *"What are my top 5 selling products this month?"*
> *"Show me all pending orders from last week."*
> *"How much revenue did we make today?"*

No dashboards. No SQL. No code. Just plain English — and a real answer, pulled directly from your store's database.

That's exactly what this project builds: a **no-code AI agent** powered by [Flowise](https://flowiseai.com/) that connects to a WooCommerce store and lets you query your e-commerce data using natural language.

In this article I'll walk you through the full architecture, show you how it works, and give you everything you need to run it yourself with a single command.

---

## What We're Building

A fully containerized stack with six services working together:

```
┌─────────────────────────────────────────────────────────┐
│                    Your Browser                         │
└──────────────┬──────────────────┬───────────────────────┘
               │                  │
          :8081 (Store)      :3000 (AI Agent)
               │                  │
    ┌──────────▼──────┐  ┌────────▼────────┐
    │  WordPress 6.8  │  │  Flowise (AI)   │
    │  WooCommerce    │  │  Visual Builder │
    │  TechStore Pro  │  │  + Mistral LLM  │
    └──────────┬──────┘  └────────┬────────┘
               │                  │
               └────────┬─────────┘
                        │
              ┌─────────▼─────────┐
              │    MySQL 8.0      │
              │  wordpress DB     │
              │  flowise DB       │
              └───────────────────┘
                        │
              ┌─────────▼─────────┐
              │    Redis 7        │
              │  (Flowise cache)  │
              └───────────────────┘
```

| Service | Image | Port | Purpose |
|---|---|---|---|
| WordPress + WooCommerce | `wordpress:6.8-php8.2-apache` | 8081 | E-commerce storefront |
| Flowise | `flowiseai/flowise:latest` | 3000 | No-code AI flow builder |
| MySQL | `mysql:8.0` | 3306 | Shared data store |
| Redis | `redis:7-alpine` | 6379 | Flowise caching layer |
| WP CLI Setup | `wordpress:cli-2.11.0-php8.2` | — | Automated store initialization |
| DB Init | `mysql:8.0` | — | Database grants & schema setup |

---

## Prerequisites

- [Docker](https://www.docker.com/) or [Podman](https://podman.io/) with Compose
- A [Mistral AI API key](https://console.mistral.ai/) (free tier works)
- 4 GB RAM free

---

## Quick Start

```bash
git clone <your-repo>
cd woocommerce
docker compose up -d
```

Wait about 60 seconds for all services to initialize, then:

- **Store:** http://localhost:8081
- **Flowise AI:** http://localhost:3000
- **WP Admin:** http://localhost:8081/wp-admin (admin / admin123)

That's it. The setup script automatically installs WordPress, WooCommerce 9.4.3, the custom theme, and five sample products — no manual configuration needed.

---

## The Store: TechStore Pro

The WooCommerce store ships with a custom theme called **TechStore Pro** — a dark, modern design built on the Storefront parent theme.

![TechStore Pro Homepage](https://dev-to-uploads.s3.amazonaws.com/uploads/articles/placeholder.png)

The theme includes:
- A full-width hero section with a live product spotlight
- A bento-grid category showcase
- A featured products section
- A custom products catalog page with sort controls

Five sample products are pre-loaded:

| Product | Price |
|---|---|
| Dell XPS 13 Laptop | ~~$1,299.99~~ **$1,099.99** |
| LG 27UP550 4K Monitor | $699.99 |
| Keychron K4 Mechanical Keyboard | ~~$169.99~~ **$149.99** |
| Logitech MX Master 3 Mouse | $99.99 |
| Anker USB-C Cable 6ft | ~~$19.99~~ **$14.99** |

The store is fully functional with BACS (bank transfer) and Cash on Delivery payment methods enabled out of the box.

---

## The AI Agent: Flowise + Mistral

This is where it gets interesting.

[Flowise](https://flowiseai.com/) is an open-source visual builder for LLM-powered workflows. Think of it as a drag-and-drop tool for wiring up AI models, databases, APIs, and chat interfaces — without writing a single line of code.

### How the Agent Works

The flow has two nodes:

```
User Question
     │
     ▼
┌─────────────────────┐
│   ChatMistralAI     │  ← Mistral large model (temp: 0)
│   (LLM Node)        │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│  SqlDatabaseChain   │  ← Connects directly to MySQL
│  (Database Node)    │     Reads wp_* tables
└──────────┬──────────┘
           │
           ▼
    Formatted Answer
```

1. **You ask a question** in plain English via the Flowise chat interface
2. **Mistral translates it** into a SQL query using the WooCommerce schema as context
3. **SqlDatabaseChain executes** the query against the MySQL database
4. **The result is formatted** into a readable markdown response

The LLM never guesses or fabricates data. It only reports what the SQL query actually returns. Temperature is set to `0` for deterministic, accurate outputs.

### What You Can Ask

Here are real queries the agent handles:

```
"How many orders did we receive today?"
"What are the top 5 best-selling products?"
"Show me all pending orders from last week."
"List customer orders for john@example.com"
"What's our total revenue this month?"
"Which products have less than 5 units in stock?"
"Show me all orders paid by Cash on Delivery."
"What was the average order value this quarter?"
```

### Database Views

The flow uses three custom SQL views pre-defined in the schema prompt, making queries more natural:

- `vw_order_summary` — order overview with customer details
- `vw_order_items` — product line items from orders  
- `vw_complete_order_report` — full joined order details

These views abstract away WooCommerce's complex `wp_postmeta` structure so the LLM doesn't need to know internal WordPress conventions.

---

## Setting Up the Flowise Flow

### 1. Open Flowise

Navigate to http://localhost:3000 and log in:
- **Email:** `admin@techstore.local`
- **Password:** `admin123`

### 2. Import the Pre-Built Flow

The repo includes two ready-to-import flows:

- `WooCommerce_OrderReporting_Mistral.json` — SQL-powered order analytics
- `OrderQuery Chatflow.json` — Conversational order queries

Click **Add New** → **Load Chatflow** → select either JSON file.

### 3. Configure Your Mistral API Key

In the flow canvas, click the **ChatMistralAI** node and enter your Mistral API key. The model is set to `mistral-large-latest` with temperature `0`.

### 4. Configure the Database Connection

Click the **SqlDatabaseChain** node and set:
- **Database:** `mysql`
- **Host:** `db`
- **Port:** `3306`
- **Database name:** `wordpress`
- **Username:** `wordpress`
- **Password:** `wordpress123`

### 5. Save and Chat

Click **Save** then **Chat** (the speech bubble icon in the top right). Start asking questions about your store.

---

## Docker Compose Deep Dive

Here's the relevant portion of `docker-compose.yml` for the Flowise service:

```yaml
flowise:
  image: flowiseai/flowise:latest
  container_name: flowise_app
  restart: unless-stopped
  depends_on:
    db:
      condition: service_healthy
    redis:
      condition: service_healthy
  environment:
    DATABASE_TYPE: mysql
    DATABASE_HOST: db
    DATABASE_PORT: 3306
    DATABASE_NAME: flowise
    DATABASE_USER: wordpress
    DATABASE_PASSWORD: wordpress123
    REDIS_HOST: redis
    REDIS_PORT: 6379
    PORT: 3000
    FLOWISE_USERNAME: admin@techstore.local
    FLOWISE_PASSWORD: admin123
    APIKEY_PATH: /root/.flowise
    SECRETKEY_PATH: /root/.flowise
    LOG_PATH: /root/.flowise/logs
  ports:
    - "3000:3000"
  volumes:
    - flowise_data:/root/.flowise
```

Key design decisions:
- Flowise uses its **own separate MySQL database** (`flowise`) while WooCommerce uses the `wordpress` database — both on the same MySQL instance
- **Redis** is used as Flowise's cache layer for repeated query performance
- **Health checks** on both `db` and `redis` ensure Flowise only starts when its dependencies are ready
- All data is persisted in Docker/Podman volumes so flows and API keys survive container restarts

---

## The Automated Setup Script

The `setup-woocommerce.sh` script runs once on first boot and handles all 12 initialization steps automatically:

```
[1/12]  WordPress core install
[2/12]  WooCommerce plugin (v9.4.3)
[3/12]  Themes (Storefront + TechStore Pro)
[4/12]  Store settings (currency, address, reviews)
[5/12]  WooCommerce pages (checkout, cart, shop)
[6/12]  Payment gateways (BACS + COD)
[7/12]  Static homepage
[8/12]  Products catalog page
[9/12]  Clean up default WordPress pages
[10/12] Navigation menu (Home, Products, Checkout)
[11/12] Theme customizer (colors, layout)
[12/12] Sample products (5 items)
```

A sentinel file at `/var/www/html/wp-content/.techstore-setup-done` prevents it from running again on subsequent restarts — making the setup **idempotent**.

---

## Extending the Agent

The real power of Flowise is how easily you can extend this beyond basic order queries.

### Add a Product Recommendation Agent

Wire up a new flow with:
- **OpenAI / Claude node** → for product matching
- **WooCommerce REST API node** → to fetch live product catalog
- **Conversational Memory node** → to remember user preferences
- **Chat interface** → embed on your storefront

### Add Email Alerting

- **Scheduled Trigger node** → runs every morning at 9am
- **SqlDatabaseChain node** → queries overnight orders
- **Email node** → sends daily summary to store owner

### Add a Customer-Facing Chatbot

Embed Flowise's chat widget directly in the WooCommerce storefront to let shoppers ask:
> *"Do you have any mechanical keyboards under $150 in stock?"*

---

## Security Considerations

Before going to production:

1. **Change all default passwords** — `admin123` is fine for development, not for production
2. **Use environment variables** from a secrets manager rather than hardcoding credentials in `docker-compose.yml`
3. **Make the database connection read-only** for the Flowise SqlDatabaseChain — create a dedicated MySQL user with `SELECT` privileges only
4. **Enable HTTPS** — configure SSL certificates for both ports 443 (WordPress) and 3000 (Flowise)
5. **Restrict Flowise port** — in production, put Flowise behind a reverse proxy (nginx/Caddy) rather than exposing port 3000 directly

---

## Useful Commands

```bash
# Start everything
docker compose up -d

# View Flowise logs
docker logs flowise_app -f

# View WordPress logs
docker logs woocommerce_app -f

# Run WP CLI commands
docker exec woocommerce_app wp plugin list --allow-root

# Access MySQL directly
docker exec woocommerce_db mysql -uwordpress -pwordpress123 wordpress

# Stop everything (keep data)
docker compose stop

# Full reset (destroys all data)
docker compose down -v
```

---

## Repository Structure

```
woocommerce/
├── docker-compose.yml                       # All 6 services
├── setup-woocommerce.sh                     # Automated WP/WC setup
├── init-db.sql                              # DB initialization
├── .env                                     # Environment variables
├── theme/                                   # TechStore Pro theme
│   ├── functions.php
│   ├── style.css
│   ├── homepage.css
│   ├── footer.php
│   └── templates/
│       ├── homepage.php
│       ├── homepage-content.php
│       └── products-page.php
├── WooCommerce_OrderReporting_Mistral.json  # Flowise flow export
└── OrderQuery Chatflow.json                 # Flowise flow export
```

---

## Conclusion

With Flowise sitting alongside WooCommerce and sharing the same MySQL database, you get a powerful natural language interface into your store data — no custom API endpoints, no Python scripts, no BI tools.

The entire stack spins up with one command, the store is pre-populated with sample products, and the Flowise flows are ready to import. Whether you're a store owner who wants quick insights or a developer building an AI-powered shopping assistant, this architecture gives you a clean, extensible foundation.

**What would you build on top of this?** Drop a comment below — I'd love to see what people come up with.

---

## Resources

- [Flowise Documentation](https://docs.flowiseai.com/)
- [WooCommerce REST API](https://woocommerce.github.io/woocommerce-rest-api-docs/)
- [Mistral AI](https://mistral.ai/)
- [Podman Compose](https://github.com/containers/podman-compose)

---

*Built and tested on Windows 11 with Podman 5.1.1. Works equally well with Docker Desktop on Mac/Linux.*
