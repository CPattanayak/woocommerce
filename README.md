# No-Code AI Agent for WooCommerce using Flowise

A fully containerized WooCommerce store with a Flowise-powered AI agent that lets you query your store data using plain English — no SQL, no code, no dashboards.

> *"What are my top 5 selling products?"*
> *"Show me all pending orders from last week."*
> *"How much revenue did we make today?"*

## Stack

| Service | Image | Port | Purpose |
|---|---|---|---|
| WordPress + WooCommerce | `wordpress:6.8-php8.2-apache` | 8081 | TechStore Pro storefront |
| Flowise | `flowiseai/flowise:latest` | 3000 | No-code AI flow builder |
| MySQL | `mysql:8.0` | 3306 | Shared database (wordpress + flowise DBs) |
| Redis | `redis:7-alpine` | 6379 | Flowise cache layer |
| WP CLI Setup | `wordpress:cli-2.11.0-php8.2` | — | Automated store initialization |
| DB Init | `mysql:8.0` | — | Database grants & schema |

## Prerequisites

- **Podman** 4.0+ (recommended) or **Docker** 20.10+
- **Podman Compose** or **Docker Compose** 1.29+
- **RAM**: 4 GB free
- **Disk**: 5 GB free
- A [Mistral AI API key](https://console.mistral.ai/) (free tier works)

### Install Podman (Windows)

```powershell
# Download from https://podman.io/docs/installation/windows
podman machine init
podman machine start
pip install podman-compose
```

### Install Podman (macOS)

```bash
brew install podman podman-compose
podman machine init && podman machine start
```

## Quick Start

```bash
git clone <repo-url>
cd woocommerce
podman compose up -d   # or: docker compose up -d
```

Wait ~60 seconds for all services to initialize. The setup script runs automatically.

| URL | Purpose |
|---|---|
| http://localhost:8081 | WooCommerce store |
| http://localhost:8081/wp-admin | WordPress admin |
| http://localhost:3000 | Flowise AI agent |

## Credentials

| Service | Username / Email | Password |
|---|---|---|
| WordPress Admin | `admin` | `admin123` |
| Flowise | `admin@techstore.local` | `admin123` |
| MySQL (app) | `wordpress` | `wordpress123` |
| MySQL (root) | `root` | `rootpassword123` |

## Sample Products

| Product | Price |
|---|---|
| Dell XPS 13 Laptop | ~~$1,299.99~~ **$1,099.99** |
| LG 27UP550 4K Monitor | $699.99 |
| Keychron K4 Mechanical Keyboard | ~~$169.99~~ **$149.99** |
| Logitech MX Master 3 Mouse | $99.99 |
| Anker USB-C Cable 6ft | ~~$19.99~~ **$14.99** |

## Setting Up the Flowise AI Agent

### 1. Open Flowise

Go to http://localhost:3000 and log in with `admin@techstore.local` / `admin123`.

### 2. Import a Pre-Built Flow

Click **Add New** → **Load Chatflow** and import one of:

- `WooCommerce_OrderReporting_Mistral.json` — SQL-powered order analytics
- `OrderQuery Chatflow.json` — conversational order queries

### 3. Configure Mistral API Key

Click the **ChatMistralAI** node → enter your Mistral API key.

### 4. Configure Database Connection

Click the **SqlDatabaseChain** node and set:

```
Type:     mysql
Host:     db
Port:     3306
Database: wordpress
User:     wordpress
Password: wordpress123
```

### 5. Save and Chat

Click **Save** → **Chat** and start asking questions about your store.

**Example queries:**
```
How many orders did we receive today?
What are the top 5 best-selling products?
Show me all pending orders.
What's our total revenue this month?
Which products have less than 5 units in stock?
```

## File Structure

```
woocommerce/
├── docker-compose.yml                        # All 6 services
├── setup-woocommerce.sh                      # Automated WP/WC setup (12 steps)
├── init-db.sql                               # Database initialization
├── .env                                      # Environment variables
├── theme/                                    # TechStore Pro custom theme
│   ├── functions.php
│   ├── style.css
│   ├── homepage.css
│   ├── footer.php
│   └── templates/
│       ├── homepage.php
│       ├── homepage-content.php
│       └── products-page.php
├── WooCommerce_OrderReporting_Mistral.json   # Flowise flow export
├── OrderQuery Chatflow.json                  # Flowise flow export
└── DEVTO_ARTICLE.md                          # Dev.to article draft
```

## Common Commands

```bash
# Start all services
podman compose up -d

# Stop all services (keep data)
podman compose stop

# View logs
podman logs flowise_app -f
podman logs woocommerce_app -f

# Full reset (destroys all data)
podman compose down -v && podman compose up -d

# Access MySQL
podman exec woocommerce_db mysql -uwordpress -pwordpress123 wordpress

# Run WP-CLI command
podman exec woocommerce_app wp plugin list --allow-root
```

## Troubleshooting

### Flowise "User Not Found"

The Flowise volume may have stale data. Reset it:

```bash
podman compose stop flowise
podman volume rm woocommerce_flowise_data
podman compose up -d flowise
```

Login with `admin@techstore.local` / `admin123`.

### Port Already in Use

Edit `docker-compose.yml` and change the host port:

```yaml
ports:
  - "8082:80"   # Change 8081 to any free port
```

### Services Won't Start

```bash
podman compose ps          # Check service status
podman compose logs db     # Check database logs
podman compose logs flowise_app  # Check Flowise logs
```

### WooCommerce Not Showing Products

The setup script runs once and skips if the sentinel file exists. To force re-run:

```bash
podman exec woocommerce_app rm /var/www/html/wp-content/.techstore-setup-done
podman compose restart wp-setup
```

### Database Connection Error

```bash
podman compose restart db
podman compose logs db
```

## Security Notes

> This configuration is for **development only**. Default passwords and debug mode are intentional for ease of use.

Before going to production:

- Change all passwords in `.env` and `docker-compose.yml`
- Set `WORDPRESS_DEBUG=false`
- Create a read-only MySQL user for Flowise's database queries
- Configure HTTPS with valid SSL certificates
- Put Flowise behind a reverse proxy (nginx/Caddy) — do not expose port 3000 directly
- Move secrets to a secrets manager (Vault, AWS Secrets Manager, etc.)

## Resources

- [Flowise Documentation](https://docs.flowiseai.com/)
- [WooCommerce Documentation](https://woocommerce.com/documentation/)
- [Mistral AI](https://mistral.ai/)
- [Podman Documentation](https://podman.io/docs/)
- [WP-CLI Commands](https://developer.wordpress.org/cli/commands/)

---

**Version**: 2.0 — May 2026
