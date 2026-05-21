# 🚀 Flowise Setup Guide

Flowise is a flow orchestration platform that builds AI/LLM workflows. This setup includes Flowise integrated with your WooCommerce stack.

---

## 📋 What's Included

✅ **Flowise Service** - Flow automation & LLM orchestration  
✅ **Redis Cache** - Performance optimization  
✅ **MySQL Backend** - Persistent data storage  
✅ **Shared Network** - Integration with WooCommerce  

---

## 🎯 Access Flowise

After startup (2-3 minutes):

```
🌍 Flowise UI:      http://localhost:3000
PostgreSQL/MySQL:   User: wordpress
                    Password: wordpress123
                    Database: flowise
                    Host: db (localhost:3306)
```

---

## 🔧 Database Details

### Flowise Database Config

| Property | Value |
|----------|-------|
| **Type** | MySQL 8.0 |
| **Host** | `db` (or `localhost` from host machine) |
| **Port** | 3306 |
| **Database** | `flowise` |
| **User** | `wordpress` |
| **Password** | `wordpress123` |

---

## 📊 Service Architecture

```
┌─────────────────────────────────────────────────────────┐
│            Podman Network: woocommerce_network          │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  ┌──────────────────┐  ┌──────────────────┐             │
│  │  WooCommerce     │  │   Flowise        │             │
│  │  (port 8081)     │  │  (port 3000)     │             │
│  └────────┬─────────┘  └────────┬─────────┘             │
│           │                     │                       │
│           ├─────────┬───────────┤                       │
│           │         │           │                       │
│      ┌────▼───────┐ │  ┌────────▼──────┐                │
│      │   MySQL    │◄┘  │    Redis      │                │
│      │  :3306     │    │   :6379       │                │
│      └────────────┘    └───────────────┘                │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

---

## 🚀 Start Services

### Option 1: Start Everything
```powershell
cd C:\Retail\woocommerce
podman-compose up -d
podman-compose ps
```

### Option 2: Just Flowise
```powershell
# Start only Flowise + dependencies
podman-compose up -d flowise redis db
```

### Option 3: View Logs
```powershell
# All services
podman-compose logs -f

# Just Flowise
podman logs -f flowise_app

# Just Redis
podman logs -f flowise_redis
```

---

## 🧪 Health Checks

Verify all services are running:

```powershell
# Check container status
podman ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

# Check MySQL connection
podman exec flowise_app mysql -h db -u wordpress -pwordpress123 -e "SELECT DATABASE();"

# Check Redis connection
podman exec flowise_redis redis-cli ping

# Check Flowise health
Invoke-WebRequest -UseBasicParsing http://localhost:3000/health
```

---

## 📝 Flowise Configuration

### Environment Variables (in docker-compose.yml)

```yaml
DATABASE_TYPE: mysql           # Database backend
DATABASE_HOST: db              # MySQL host
DATABASE_PORT: 3306            # MySQL port
DATABASE_NAME: flowise         # Database name
DATABASE_USER: wordpress       # DB username
DATABASE_PASSWORD: wordpress123 # DB password

REDIS_HOST: redis              # Cache host
REDIS_PORT: 6379               # Cache port

PORT: 3000                      # Flowise API port
LOG_LEVEL: info                 # Logging level
DEBUG: 'false'                  # Debug mode
```

### Customize Configuration

Edit `docker-compose.yml` under the `flowise` service `environment` section:

```yaml
flowise:
  # ...existing...
  environment:
    # Add custom settings here
    FLOWISE_USERNAME: admin
    FLOWISE_PASSWORD: your_secure_password
    # ...
```

Then restart:
```powershell
podman-compose restart flowise
```

---

## 🔌 API Endpoints

Once Flowise is running, access:

| Endpoint | Purpose |
|----------|---------|
| `http://localhost:3000` | Web UI |
| `http://localhost:3000/api/` | API docs |
| `http://localhost:3000/health` | Health check |
| `http://localhost:3000/api/v1/flows` | List flows |
| `http://localhost:3000/api/v1/nodes` | List nodes |

---

## 💾 Data Persistence

### Volumes

Flowise data is stored in Docker volumes:

| Volume | Purpose |
|--------|---------|
| `flowise_data` | Application data, API keys |
| `flowise_models` | LLM models cache |
| `db_data` | MySQL database files |
| `redis_data` | Redis persistence |

All volumes are persistent across restarts.

### Backup Flowise Data

```powershell
# Backup MySQL flowise database
podman exec flowise_app mysqldump -h db -u wordpress -pwordpress123 flowise > flowise_backup.sql

# Restore from backup
podman exec -i flowise_app mysql -h db -u wordpress -pwordpress123 flowise < flowise_backup.sql
```

---

## 🛠️ Common Commands

### Start/Stop Services

```powershell
# Start all services
podman-compose up -d

# Stop all services
podman-compose down

# Stop and remove all data (WARNING)
podman-compose down -v

# Restart Flowise only
podman-compose restart flowise

# View service status
podman-compose ps
```

### Access Containers

```powershell
# Flowise shell
podman exec -it flowise_app sh

# MySQL shell
podman exec -it woocommerce_db mysql -u wordpress -pwordpress123

# Redis CLI
podman exec -it flowise_redis redis-cli
```

### View Logs

```powershell
# Flowise logs
podman logs -f flowise_app

# MySQL logs
podman logs -f woocommerce_db

# Redis logs
podman logs -f flowise_redis
```

---

## 🔍 Troubleshooting

### Issue: Flowise won't start - "Cannot connect to MySQL"

**Solution:**
```powershell
# Check MySQL is running
podman logs woocommerce_db | tail -20

# Wait for MySQL to be healthy
podman-compose up -d db
Start-Sleep -Seconds 5
podman-compose up -d flowise
```

### Issue: Port 3000 already in use

**Solution:** Edit `docker-compose.yml` and change:
```yaml
flowise:
  ports:
    - "3001:3000"  # Change to any available port
```

Then restart:
```powershell
podman-compose restart flowise
```

Access at: `http://localhost:3001`

### Issue: Redis connection error

**Solution:**
```powershell
# Restart Redis
podman-compose restart redis

# Verify Redis is responding
podman exec flowise_redis redis-cli ping
# Expected output: PONG
```

### Issue: Database initialization failed

**Solution:**
```powershell
# Clean restart
podman-compose down -v
podman-compose up -d db
Start-Sleep -Seconds 10

# Verify databases were created
podman exec woocommerce_db mysql -u root -prootpassword123 -e "SHOW DATABASES;"

# Should show: wordpress, flowise
```

---

## 📚 Resources

| Resource | Link |
|----------|------|
| **Flowise Docs** | https://docs.flowiseai.com/ |
| **Flowise GitHub** | https://github.com/FlowiseAI/Flowise |
| **MySQL Docs** | https://dev.mysql.com/doc/ |
| **Redis Docs** | https://redis.io/documentation/ |

---

## 🎓 Next Steps

1. **Access Flowise UI**
   ```
   http://localhost:3000
   ```

2. **Create Your First Flow**
   - Click "Create New" in the UI
   - Select nodes to build workflow
   - Configure LLM model connections

3. **Connect to WooCommerce**
   - Use Flowise flows to automate WooCommerce tasks
   - Export/fetch product data from shop

4. **Deploy in Production**
   - Set secure API keys
   - Configure authentication
   - Set appropriate log levels

---

## ✅ Verification Checklist

- [ ] Flowise container is running (`podman ps`)
- [ ] Can access UI at `http://localhost:3000`
- [ ] MySQL `flowise` database exists
- [ ] Redis is healthy (`redis-cli ping`)
- [ ] No connection errors in logs (`podman logs flowise_app`)
- [ ] Health endpoint returns 200 (`http://localhost:3000/health`)

---

## 🚀 Quick Start Summary

```powershell
# 1. Start all services
cd C:\Retail\woocommerce
podman-compose up -d

# 2. Wait for initialization (2-3 minutes)
Start-Sleep -Seconds 180

# 3. Verify services
podman-compose ps

# 4. Access Flowise
Start-Process "http://localhost:3000"

# 5. View logs if needed
podman logs -f flowise_app
```

---

**Version:** 1.0  
**Date:** May 2026  
**Status:** ✅ Ready to Use  

🎉 **Flowise is now integrated with your WooCommerce stack!**

