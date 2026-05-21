# WooCommerce Docker/Podman Compose Setup

This Podman/Docker Compose configuration sets up a complete WooCommerce e-commerce environment with MySQL backend, test store, and sample products.

## Requirements

- **Podman** (recommended) Version 4.0+ OR **Docker** Version 20.10+
- **Podman Compose** OR **Docker Compose** Version 1.29+
- **Disk Space**: At least 5GB available
- **RAM**: At least 4GB available for containers
- **Port Availability**: Ports 80, 443, and 3306 must be available

## Installation & Setup

### Option 1: Using Podman (Recommended)

#### Install Podman
- **Windows**: Download from [Podman.io](https://podman.io/docs/installation/windows)
- **macOS**: `brew install podman`
- **Linux**: Follow [official guide](https://podman.io/docs/installation/linux)

#### Install Podman Compose
```powershell
pip install podman-compose
# or
choco install podman-compose   # if using Chocolatey
```

#### Start Podman Machine (Windows/macOS)
```powershell
podman machine init
podman machine start
```

### Option 2: Using Docker

Install Docker Desktop from [Docker.com](https://www.docker.com/products/docker-desktop)

### Auto-Detection
The helper script automatically detects whether you have Docker or Podman installed and uses the appropriate tool.

## Services

### 1. **MySQL Database** (`db`)
- **Image**: mysql:8.0
- **Port**: 3306
- **Volume**: Persistent storage for database
- **Health Check**: Enabled

### 2. **WordPress with WooCommerce** (`wordpress`)
- **Image**: wordpress:latest-php8.1-apache
- **Port**: 80 (HTTP) and 443 (HTTPS)
- **Volume**: Persistent storage for WordPress files
- **Depends on**: MySQL database (with health check)

### 3. **WP-CLI** (`wp-cli`)
- **Image**: wordpress:cli-php8.1
- **Purpose**: Automated setup of store, products, and configuration
- **Profile**: Only runs when explicitly needed

## Quick Start

### 1. Navigate to the Project Directory
```powershell
cd C:\Retail\woocommerce
```

### 2. Start the Services
```powershell
docker-compose up -d
```

### 3. Initialize WooCommerce (Optional - Runs Automatically)
The wp-cli service runs automatically during startup and:
- Installs WordPress
- Installs and activates WooCommerce plugin
- Installs and activates Storefront theme
- Creates 5 sample products
- Configures store settings

**Wait 2-3 minutes for full initialization.**

chandan.manh@gmsil.com

### 4. Access Your Store

| Service | URL | Details |
|---------|-----|---------|
| **WooCommerce Store** | http://localhost:8081 | Public store front |
| **WordPress Admin** | http://localhost:8081/wp-admin | Admin dashboard |
| **WooCommerce Settings** | http://localhost:8081/wp-admin/admin.php?page=wc-settings | Store configuration |
| **Products Page** | http://localhost:8081/shop | All products |

## Login Credentials

```
Username: admin
Password: admin123
Email: admin@teststore.local
```

## Database Access

If you need direct database access via tools like MySQL Workbench or phpMyAdmin:

```
Host: localhost
Port: 3306
User: wordpress
Password: wordpress123
Database: wordpress

Root Access:
User: root
Password: rootpassword123
```

## Sample Products

The setup script creates the following test products:

1. **Dell XPS 13 Laptop** - $1,299.99 (On Sale: $1,099.99)
   - 10 in stock
   - Professional ultrabook laptop

2. **Logitech MX Master 3 Mouse** - $99.99
   - 25 in stock
   - Advanced wireless mouse

3. **Keychron K4 Mechanical Keyboard** - $169.99 (On Sale: $149.99)
   - 15 in stock
   - RGB Mechanical Keyboard

4. **LG 27UP550 4K Monitor** - $699.99
   - 8 in stock
   - Professional 4K display

5. **Anker USB-C Cable 6ft** - $19.99 (On Sale: $14.99)
   - 50 in stock
   - Fast charging USB-C cable

## Common Commands

### View Logs
```powershell
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f wordpress
docker-compose logs -f db
```

### Stop Services
```powershell
docker-compose down
```

### Stop and Remove All Data
```powershell
docker-compose down -v
```

### Reset Everything and Start Fresh
```powershell
docker-compose down -v
docker-compose up -d
```

### Access WordPress Console
```powershell
docker-compose exec wordpress bash
```

### Access MySQL Console
```powershell
docker-compose exec db mysql -u wordpress -pwordpress123 wordpress
```

### Run WP-CLI Commands
```powershell
docker-compose run --rm wp-cli wp --allow-root [command]
```

Example: Create a new product
```powershell
docker-compose run --rm wp-cli wp product create --name="New Product" --regular_price=99.99 --allow-root
```

## File Structure

```
woocommerce/
├── docker-compose.yml          # Docker Compose configuration
├── .env                        # Environment variables
├── init-db.sql                 # MySQL initialization script
├── setup-store.sh              # WooCommerce setup script
└── volumes/                    # (Created automatically)
    ├── wordpress_data/         # WordPress files
    └── db_data/                # MySQL database
```

## Troubleshooting

### Port Already in Use
If ports 80, 443, or 3306 are already in use:

1. Stop other services using those ports
2. Or modify `docker-compose.yml` to use different ports

Example: Change WordPress port from 80 to 8080:
```yaml
ports:
  - "8080:80"  # Changed from 80:80
```

Then access the store at: http://localhost:8080

### Services Won't Start
1. Check Docker is running: `docker --version`
2. Check Docker Compose: `docker-compose --version`
3. View logs: `docker-compose logs`
4. Ensure ports are free: `netstat -an | findstr :80` (Windows)

### Database Connection Error
1. Verify MySQL is running: `docker-compose ps`
2. Check database logs: `docker-compose logs db`
3. Restart database: `docker-compose restart db`

### WooCommerce Not Showing Products
1. Wait for wp-cli initialization (2-3 minutes after startup)
2. Check wp-cli logs: `docker-compose logs wp-cli`
3. Manually run setup: `docker-compose run --rm wp-cli sh -c 'sleep 30 && wp plugin install woocommerce --activate --allow-root'`

### Can't Connect to Admin Panel
1. Clear browser cache and cookies
2. Clear WordPress cache: `docker-compose run --rm wp-cli wp cache flush --allow-root`
3. Restart WordPress: `docker-compose restart wordpress`

## Performance Tips

1. **Allocate Adequate Resources** to Docker (at least 4GB RAM, 2 CPU cores)
2. **Use SSD** for volumes for better performance
3. **Monitor Resources**: `docker stats`
4. **Enable Caching**: Install and activate caching plugins from WordPress admin

## Security Notes

⚠️ **For Development Only**: This configuration uses default passwords and debug mode enabled.

**For Production**, you should:
- Change all default passwords in `.env`
- Set `WORDPRESS_DEBUG=false`
- Use HTTPS with valid SSL certificates
- Implement proper firewall rules
- Set strong database passwords
- Use environment-specific configurations

## Additional Resources

- [WooCommerce Documentation](https://woocommerce.com/documentation/)
- [WordPress Documentation](https://wordpress.org/documentation/)
- [Docker Documentation](https://docs.docker.com/)
- [WP-CLI Documentation](https://developer.wordpress.org/cli/commands/)

## Support

For issues or questions:
1. Check the troubleshooting section above
2. Review Docker Compose logs
3. Consult the official documentation links

---

**Created**: May 2026
**Version**: 1.0
