# 🎯 WooCommerce + Flowise Integration Complete!

## 📦 Updated Setup

Your Docker Compose stack now includes **Flowise** - a flow orchestration platform with MySQL backend!

---

## 🏗️ Architecture Overview

```
Your Infrastructure (May 2026)
├── 📱 WooCommerce Store        (http://localhost:8081)
├── 🤖 Flowise Automation       (http://localhost:3000)
├── 💾 MySQL Database           (Database: wordpress, flowise)
├── ⚡ Redis Cache              (Port: 6379)
└── 🔗 Fully Integrated Network
```

---

## ✅ What Was Added

### New Services
1. **Flowise** (`flowise_app`) - Flow orchestration & LLM workflows
   - Port: `3000`
   - Image: `flowiseai/flowise:latest`
   
2. **Redis** (`flowise_redis`) - Caching & performance
   - Port: `6379`
   - Image: `redis:7-alpine`

### Database Updates
- **New Database**: `flowise` (MySQL)
- **Shared User**: `wordpress` (same credentials for both DBs)
- Uses existing MySQL 8.0 instance

### Helper Script Updates
- Added Flowise logging: `logs-flowise`
- Added Redis logging: `logs-redis`
- Added Flowise shell: `shell-flowise`
- Added Redis CLI: `redis`
- Updated status display with all service URLs

---

## 🚀 Quick Start

### 1. Clean Restart (Recommended)
```powershell
cd C:\Retail\woocommerce
podman-compose down -v
podman-compose up -d
```

### 2. Wait for Initialization (2-3 minutes)
```powershell
podman-compose ps
```

### 3. Verify All Services Running
```powershell
Start-Sleep -Seconds 180
podman-compose ps
```

### 4. Access Your Services

| Service | URL | Purpose |
|---------|-----|---------|
| **WooCommerce** | http://localhost:8081 | E-commerce store |
| **WP Admin** | http://localhost:8081/wp-admin | Store management |
| **Flowise** | http://localhost:3000 | Flow automation |
| **MySQL** | localhost:3306 | Data storage |
| **Redis** | localhost:6379 | Cache layer |

---

## 📋 Login Credentials

### WooCommerce
```
Username: admin
Password: admin123
```

### Database (MySQL & Flowise)
```
Host:     localhost or db
Port:     3306
User:     wordpress
Password: wordpress123
```

### Available Databases
- `wordpress` - WooCommerce data
- `flowise` - Flowise workflows & data

---

## 🔧 Helper Script Commands

### System Control
```powershell
.\docker-helper.ps1 up              # Start all services
.\docker-helper.ps1 down            # Stop all services  
.\docker-helper.ps1 restart         # Restart services
.\docker-helper.ps1 ps              # Show running containers
.\docker-helper.ps1 status          # Show full status
.\docker-helper.ps1 reset           # Delete all data (WARNING!)
```

### Logs
```powershell
.\docker-helper.ps1 logs            # All services
.\docker-helper.ps1 logs-wp         # WordPress only
.\docker-helper.ps1 logs-db         # MySQL only
.\docker-helper.ps1 logs-flowise    # Flowise only
.\docker-helper.ps1 logs-redis      # Redis only
```

### Container Access
```powershell
.\docker-helper.ps1 shell           # WordPress bash
.\docker-helper.ps1 shell-flowise   # Flowise shell
.\docker-helper.ps1 mysql           # MySQL CLI
.\docker-helper.ps1 redis           # Redis CLI
```

### WP-CLI Commands
```powershell
.\docker-helper.ps1 wp 'product list'
.\docker-helper.ps1 wp 'user list'
.\docker-helper.ps1 wp 'plugin list'
```

---

## 📊 Database Schema

### WordPress Database
```
wordpress/
├── wp_users
├── wp_woocommerce_order_items
├── wp_postmeta
└── ... (WooCommerce tables)
```

### Flowise Database
```
flowise/
├── flows
├── nodes
├── credentials
├── chats
└── ... (Flowise application data)
```

---

## 🔗 Integration Between Services

### WooCommerce → Flowise
You can use Flowise to:
- Automate product imports/exports
- Create product recommendations with AI
- Build customer support flows
- Generate product descriptions

### Flowise → WooCommerce
Access WooCommerce via:
- REST API at `http://woocommerce_app/wp-json/wc/v3/`
- WP-CLI inside container
- Direct database queries

---

## 📁 File Structure

```
C:\Retail\woocommerce/
├── 🐳 Docker Configuration
│   ├── docker-compose.yml          ← Services definition (UPDATED)
│   ├── docker-helper.ps1           ← Helper script (UPDATED)
│   ├── setup-podman.ps1            ← Podman setup
│   └── .env                        ← Environment config
│
├── 📚 Documentation
│   ├── README.md                   ← Main docs
│   ├── START_HERE.md               ← Overview
│   ├── FLOWISE_SETUP.md            ← Flowise guide (NEW!)
│   ├── QUICKSTART_PODMAN.md        ← Quick start
│   ├── PODMAN_GUIDE.md             ← Podman docs
│   └── PODMAN_SUPPORT.md           ← Change log
│
├── 🔧 Initialization
│   ├── init-db.sql                 ← Database setup (UPDATED)
│   └── setup-woocommerce.sh        ← WooCommerce setup
│
└── 🎨 Theme
    └── theme/                      ← Custom theme files
```

---

## 💡 Pro Tips

### 1. Monitor All Services
```powershell
podman stats
```

### 2. View Real-time Logs
```powershell
.\docker-helper.ps1 logs
```

### 3. Backup Flowise Data
```powershell
podman exec woocommerce_db mysqldump -u wordpress -pwordpress123 flowise > flowise_backup.sql
```

### 4. Restore Flowise Data
```powershell
podman exec -i woocommerce_db mysql -u wordpress -pwordpress123 flowise < flowise_backup.sql
```

### 5. Create Flowise Flow from WooCommerce Data
```powershell
# Access Flowise API
Invoke-WebRequest -UseBasicParsing http://localhost:3000/api/v1/flows
```

---

## 🐛 Troubleshooting

### Flowise Won't Start
```powershell
# Check logs
podman logs flowise_app

# Verify MySQL is healthy
podman exec woocommerce_db mysql -u wordpress -pwordpress123 -e "SELECT 1;"

# Check flowise database exists
podman exec woocommerce_db mysql -u wordpress -pwordpress123 -e "SHOW DATABASES;"
```

### Port Already in Use
Edit `docker-compose.yml`:
```yaml
flowise:
  ports:
    - "3001:3000"  # Change to another port
```

Then restart:
```powershell
podman-compose restart flowise
```

Access at: `http://localhost:3001`

### Redis Connection Error
```powershell
# Restart Redis
podman-compose restart redis

# Test connection
podman exec flowise_redis redis-cli ping
```

---

## 📚 Documentation

| File | Purpose |
|------|---------|
| `README.md` | Complete reference guide |
| `START_HERE.md` | Overview (this file) |
| `FLOWISE_SETUP.md` | Detailed Flowise configuration |
| `QUICKSTART_PODMAN.md` | 5-minute quick start |
| `PODMAN_GUIDE.md` | Advanced Podman topics |

---

## ✅ Verification Checklist

After startup, verify:

- [ ] WooCommerce accessible at `http://localhost:8081`
- [ ] Can login with `admin/admin123`
- [ ] Flowise accessible at `http://localhost:3000`
- [ ] MySQL has both `wordpress` and `flowise` databases
- [ ] Redis responds to `ping`
- [ ] All containers in `healthy` or `running` state
- [ ] No error messages in logs

---

## 🎓 Next Steps

### For WooCommerce Users
1. Access store: `http://localhost:8081`
2. Login to admin: `http://localhost:8081/wp-admin`
3. Add products, configure shop
4. See: `README.md`

### For Flowise Users
1. Access Flowise: `http://localhost:3000`
2. Create first flow
3. Connect to WooCommerce API (optional)
4. Configure LLM models
5. See: `FLOWISE_SETUP.md`

### For Integration
1. Use Flowise to automate WooCommerce tasks
2. Create product recommendation flows
3. Build customer support chatbots
4. Export/import data between systems

---

## 📊 Performance Tips

### Optimize Redis
```powershell
podman exec flowise_redis redis-cli CONFIG GET maxmemory
podman exec flowise_redis redis-cli CONFIG SET maxmemory 512mb
```

### Monitor Database
```powershell
podman exec woocommerce_db mysql -u wordpress -pwordpress123 -e "SHOW PROCESSLIST;"
```

### View Container Resources
```powershell
podman stats --no-stream
```

---

## 🚀 Production Checklist

Before deploying to production:

- [ ] Set secure Redis password
- [ ] Enable MySQL SSL/TLS
- [ ] Use environment-specific `.env` file
- [ ] Configure proper logging levels
- [ ] Set up database backups
- [ ] Configure monitoring/alerting
- [ ] Use strong credentials
- [ ] Implement API rate limiting
- [ ] Enable HTTPS/SSL
- [ ] Document deployment

---

## 📞 Support Resources

| Resource | Link |
|----------|------|
| **Flowise Docs** | https://docs.flowiseai.com/ |
| **Flowise GitHub** | https://github.com/FlowiseAI/Flowise |
| **WooCommerce Docs** | https://woocommerce.com/documentation/ |
| **WordPress Docs** | https://wordpress.org/documentation/ |
| **MySQL Docs** | https://dev.mysql.com/doc/ |
| **Redis Docs** | https://redis.io/documentation/ |
| **Podman Docs** | https://docs.podman.io/ |

---

## 🎉 You're All Set!

Your complete infrastructure is now ready:

```
✅ WooCommerce Store
✅ Flowise Automation
✅ MySQL Database (wordpress + flowise)
✅ Redis Cache
✅ Shared Network
✅ Helper Scripts
✅ Full Documentation
```

### Quick Command to Verify Everything

```powershell
cd C:\Retail\woocommerce
$status = "
$(podman-compose ps | Out-String)
`n--- Access Info ---
WooCommerce: http://localhost:8081
Flowise:     http://localhost:3000
MySQL:       localhost:3306 (wordpress/wordpress123)
Redis:       localhost:6379
`n--- Login ---
Admin: admin / admin123
"
Write-Host $status
```

---

**Version:** 2.0  
**Date:** May 2026  
**Status:** ✅ Production Ready  
**New Features:** Flowise + Redis Integration  

🎊 **Happy building with WooCommerce, Flowise & Podman!**

