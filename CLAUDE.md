# CLAUDE.md - AI Assistant Guide

> **Last Updated**: 2025-11-26
> **Current Phase**: Phase 2 Complete (Groups, Static IPs, Pending Changes)
> **Next Phase**: Phase 3 (Event Tracking System) - Planned but not implemented

This document provides a comprehensive guide for AI assistants working on the pfSense WiFi Manager codebase. It covers architecture, conventions, workflows, and best practices.

---

## Table of Contents

1. [Quick Start](#quick-start)
2. [Project Overview](#project-overview)
3. [Codebase Structure](#codebase-structure)
4. [Technology Stack](#technology-stack)
5. [Architecture & Design Patterns](#architecture--design-patterns)
6. [Code Conventions](#code-conventions)
7. [Key Components & Services](#key-components--services)
8. [API Design](#api-design)
9. [State Management](#state-management)
10. [Development Workflow](#development-workflow)
11. [Testing & Debugging](#testing--debugging)
12. [Deployment](#deployment)
13. [Recent Changes & Roadmap](#recent-changes--roadmap)
14. [Common Tasks](#common-tasks)
15. [Best Practices for AI Assistants](#best-practices-for-ai-assistants)

---

## Quick Start

### What is this project?

A **mobile-first web application** for managing pfSense router WiFi clients. Users can:
- View connected devices
- Block/unblock devices and groups
- Create static IP reservations
- Manage firewall aliases (groups)
- Track pending changes across pfSense services

### Tech Stack at a Glance

- **Backend**: Node.js + Express (port 3001)
- **Frontend**: Vue.js 3 + Vite + Pinia (port 8080 via Nginx)
- **Deployment**: Docker Compose (2 services)
- **Integration**: pfSense API v2 (Basic Auth)
- **Database**: None (stateless, all data from pfSense)

### Running the Application

```bash
# Development (Docker)
docker compose up -d

# View logs
docker compose logs -f backend
docker compose logs -f frontend

# Local development (without Docker)
cd backend && npm run dev     # Port 3000
cd frontend && npm run dev    # Port 5173 (with HMR)
```

### Key Files to Know

| File | Purpose |
|------|---------|
| `backend/src/services/pfsense.js` | All pfSense API integration (924 lines) |
| `backend/src/routes/*.js` | API endpoints by feature |
| `frontend/src/views/*.vue` | Main UI pages |
| `frontend/src/stores/*.js` | Pinia state stores |
| `.env` | Configuration (from `.env.example`) |
| `docker-compose.yml` | Service orchestration |

---

## Project Overview

### Purpose

Provide a modern, mobile-friendly interface for managing network access on a pfSense router. Replace command-line or webConfigurator workflows with a streamlined UI optimized for phone/tablet use.

### Core Features

#### Phase 1 (Complete)
- Dashboard with statistics
- Connected clients view with block/unblock toggle
- Blocked clients view
- Simple password authentication
- Auto-refresh every 30 seconds

#### Phase 2 (Complete)
- **Groups/Alias Management**: Full CRUD for firewall aliases
- **Static IP Reservations**: Create DHCP static mappings
- **Pending Changes System**: Track and apply pending changes
- **Unified Blocking API**: Support IP, hostname, and alias blocking
- **Group Membership Management**: Multi-select group assignment

#### Phase 3 (Planned - NOT Implemented)
- **Event Tracking System**: File-based JSONL event logging
- **Connection History**: Track device connections over time
- **History View**: Frontend UI for browsing events
- **11 Event Types**: device.connected, device.blocked, group.blocked, etc.

See `START_HERE.md` and `EVENT_TRACKING_*.md` for Phase 3 details (90KB of planning docs).

### Design Philosophy

1. **Mobile-First**: All UI designed for small screens, enhanced for desktop
2. **Stateless**: No database, all data pulled from pfSense in real-time
3. **Simple Auth**: Single admin password (token-based)
4. **Self-Contained Components**: No shared component library (except NavigationBar)
5. **Direct API Calls**: No frontend API service layer, axios used directly in components

---

## Codebase Structure

### Directory Layout

```
pfsense-mobile/
├── .claude/                          # Claude Code configuration
│   └── settings.local.json          # Pre-approved commands
│
├── backend/                          # Node.js/Express API server
│   ├── src/
│   │   ├── index.js                 # Express app entry point
│   │   ├── middleware/
│   │   │   └── auth.js              # Bearer token middleware
│   │   ├── routes/
│   │   │   ├── blocked.js           # Unified blocking API (Phase 2)
│   │   │   ├── clients.js           # Legacy client API
│   │   │   ├── dhcp.js              # Static IP reservations (Phase 2)
│   │   │   ├── groups.js            # Alias/group management (Phase 2)
│   │   │   ├── pending.js           # Pending changes tracking (Phase 2)
│   │   │   └── stats.js             # Dashboard statistics
│   │   └── services/
│   │       └── pfsense.js           # pfSense API integration (40+ methods)
│   ├── Dockerfile                    # Production build
│   └── package.json
│
├── frontend/                         # Vue.js 3 SPA
│   ├── src/
│   │   ├── main.js                  # App entry + Pinia setup
│   │   ├── App.vue                  # Root component
│   │   ├── router/
│   │   │   └── index.js             # Vue Router + auth guards
│   │   ├── stores/
│   │   │   ├── auth.js              # Authentication state
│   │   │   └── pending.js           # Pending changes state (Phase 2)
│   │   ├── components/
│   │   │   └── NavigationBar.vue    # Top + bottom nav with notifications
│   │   └── views/
│   │       ├── LoginView.vue        # Password login
│   │       ├── DashboardView.vue    # Statistics cards
│   │       ├── ConnectedClientsView.vue  # Main view (1193 lines!)
│   │       ├── BlockedClientsView.vue    # Blocked devices
│   │       └── GroupsView.vue       # Group management (939 lines)
│   ├── nginx.conf                    # Reverse proxy config
│   ├── vite.config.js               # Dev server + build config
│   ├── Dockerfile                    # Multi-stage build
│   └── package.json
│
├── docker-compose.yml                # Service orchestration
├── .env.example                      # Environment template
├── pfsense-proxy.js                  # Standalone proxy script
│
├── README.md                         # Main documentation
├── PROJECT_STATUS.md                 # Phase tracking (outdated)
├── QUICKSTART.md                     # 5-minute setup
├── START_HERE.md                     # Phase 3 planning guide
├── DOCUMENTATION_INDEX.md            # Event tracking docs index
└── EVENT_TRACKING_*.md               # 6 planning documents (90KB)
```

### File Size Indicators

**Large Files (>500 lines):**
- `backend/src/services/pfsense.js` - 924 lines (all pfSense integration)
- `frontend/src/views/ConnectedClientsView.vue` - 1193 lines (complex UI)
- `frontend/src/views/GroupsView.vue` - 939 lines (group management)

**These files may benefit from refactoring/splitting in the future.**

---

## Technology Stack

### Backend Dependencies

```json
{
  "express": "^4.18.2",           // Web framework
  "cors": "^2.8.5",               // CORS middleware
  "axios": "^1.6.2",              // HTTP client for pfSense API
  "dotenv": "^16.3.1",            // Environment config
  "helmet": "^7.1.0",             // Security headers
  "express-rate-limit": "^7.1.5", // DDoS protection
  "nodemon": "^3.0.2"             // Dev auto-reload (devDep)
}
```

**Runtime**: Node.js 18 (Alpine Linux in Docker)

### Frontend Dependencies

```json
{
  "vue": "^3.3.11",               // Vue.js 3 framework
  "vue-router": "^4.2.5",         // SPA routing
  "axios": "^1.6.2",              // HTTP client
  "pinia": "^2.1.7",              // State management
  "vite": "^5.0.8",               // Build tool (devDep)
  "@vitejs/plugin-vue": "^4.5.2"  // Vite Vue plugin (devDep)
}
```

**Build Tool**: Vite 5 (fast HMR, modern bundler)
**Production Server**: Nginx Alpine

### Infrastructure

- **Containerization**: Docker + Docker Compose
- **Web Server**: Nginx (reverse proxy + static file serving)
- **pfSense Integration**: API v2 with Basic Authentication
- **HTTPS**: Self-signed certificates accepted (rejectUnauthorized: false)

---

## Architecture & Design Patterns

### Backend Architecture

**Pattern**: Layered Service-Oriented Architecture

```
┌─────────────────────────────────────┐
│     Express App (index.js)          │
│  - CORS, Helmet, Rate Limiting      │
│  - Trust Proxy (for Nginx)          │
└──────────────┬──────────────────────┘
               │
     ┌─────────┴─────────┐
     │   Middleware      │
     │  - auth.js        │ Bearer token = admin password
     └─────────┬─────────┘
               │
     ┌─────────┴──────────────────────┐
     │        Routes                  │
     │  /api/auth/* (public)          │
     │  /api/clients/* (protected)    │
     │  /api/blocked/* (protected)    │ ← Phase 2
     │  /api/groups/* (protected)     │ ← Phase 2
     │  /api/dhcp/* (protected)       │ ← Phase 2
     │  /api/pending/* (protected)    │ ← Phase 2
     │  /api/stats/* (protected)      │
     └─────────┬──────────────────────┘
               │
     ┌─────────┴─────────┐
     │     Service       │
     │  pfsense.js       │ Singleton instance
     │  - Axios client   │ Basic auth to pfSense
     │  - HTTPS agent    │ Self-signed cert support
     │  - 40+ methods    │
     └───────────────────┘
```

**Key Patterns:**
1. **Singleton Service**: One PfSenseService instance exported
2. **Middleware Chaining**: helmet → cors → rate limit → auth → routes
3. **Error Boundaries**: Global error handler + 404 handler
4. **Environment Config**: All secrets in `.env` via dotenv

### Frontend Architecture

**Pattern**: Vue 3 Composition API + Pinia Stores

```
┌──────────────────────────────────────┐
│           main.js                    │
│  createApp(App)                      │
│    .use(pinia)                       │
│    .use(router)                      │
│    .mount('#app')                    │
└──────────────┬───────────────────────┘
               │
     ┌─────────┴─────────┐
     │   Router Guard    │
     │  beforeEach()     │ Check auth, redirect to /login
     └─────────┬─────────┘
               │
     ┌─────────┴──────────────────────┐
     │         Views                  │
     │  - LoginView                   │
     │  - DashboardView               │
     │  - ConnectedClientsView        │ ← 1193 lines
     │  - BlockedClientsView          │
     │  - GroupsView                  │ ← 939 lines
     └─────────┬──────────────────────┘
               │
     ┌─────────┴─────────┐
     │   Pinia Stores    │
     │  - auth.js        │ Token, isAuthenticated
     │  - pending.js     │ Pending changes tracking
     └─────────┬─────────┘
               │
     ┌─────────┴─────────┐
     │   Axios           │
     │  defaults.headers │ Auto-inject Bearer token
     └───────────────────┘
```

**Key Patterns:**
1. **Composition API**: All components use `<script setup>` syntax
2. **Reactive State**: `ref()` for local, Pinia for global
3. **Auto-Refresh**: `setInterval()` in `onMounted()`, cleanup in `onUnmounted()`
4. **Route Guards**: Check authentication before navigation
5. **Lazy Loading**: Dynamic imports for routes

### Component Structure

**Standard Vue Component Pattern:**

```vue
<template>
  <div class="layout">
    <NavigationBar />
    <main class="main-content">
      <!-- Header with actions -->
      <!-- Loading/Error states -->
      <!-- Data list/grid -->
      <!-- Inline panels/modals -->
    </main>
  </div>
</template>

<script setup>
// 1. Imports
import { ref, computed, onMounted, onUnmounted } from 'vue';
import axios from 'axios';

// 2. Reactive state
const items = ref([]);
const loading = ref(true);
const error = ref('');

// 3. Computed properties
const filteredItems = computed(() => { ... });

// 4. API methods (async)
const fetchItems = async () => { ... };

// 5. UI interaction methods
const handleClick = () => { ... };

// 6. Lifecycle hooks
onMounted(() => {
  fetchItems();
  const interval = setInterval(fetchItems, 30000);
  onUnmounted(() => clearInterval(interval));
});
</script>

<style scoped>
/* Mobile-first responsive CSS */
/* Media queries for desktop */
</style>
```

---

## Code Conventions

### Naming Conventions

**Backend:**
- **Files**: kebab-case (`pfsense.js`, `auth.js`)
- **Classes**: PascalCase (`PfSenseService`)
- **Methods**: camelCase (`getConnectedClients()`)
- **Routes**: RESTful paths (`/api/clients/:mac/block`)
- **Environment vars**: SCREAMING_SNAKE_CASE (`PFSENSE_URL`)

**Frontend:**
- **Component Files**: PascalCase (`NavigationBar.vue`, `DashboardView.vue`)
- **Variables**: camelCase (`showModal`, `processingMAC`)
- **Constants**: SCREAMING_SNAKE_CASE (`PROTECTED_GROUPS`)
- **CSS Classes**: kebab-case (`nav-item`, `client-card`)
- **CSS Custom Properties**: `--primary-color`, `--danger-color`

### Error Handling Pattern

**Consistent across all code:**

```javascript
// Backend service method
async methodName(params) {
  try {
    console.log('Attempting to...');

    if (!param) throw new Error('Validation failed');

    const response = await this.client.get('/api/v2/...');
    return response.data;

  } catch (error) {
    console.error('Error:', error.message);
    if (error.response) {
      console.error('Response:', error.response.data);
    }
    throw new Error('User-friendly error message');
  }
}

// Frontend API call
try {
  const response = await axios.get('...');
  if (response.data.success) {
    // Handle success
  } else {
    error.value = response.data.error || 'Operation failed';
  }
} catch (err) {
  error.value = err.response?.data?.error || 'Network error';
}
```

### File Organization Pattern

**Backend Service Methods:**
1. Log what we're doing
2. Validate inputs
3. Call pfSense API
4. Transform response
5. Log error details if failed
6. Throw user-friendly error

**Frontend View Pattern:**
1. Reactive state declarations
2. Computed properties
3. API methods (async)
4. UI interaction methods
5. Lifecycle hooks

### CSS Architecture

**Mobile-first with CSS custom properties:**

```css
/* Design tokens */
:root {
  --primary-color: #2563eb;
  --success-color: #10b981;
  --danger-color: #ef4444;
  --warning-color: #f59e0b;
  --text-primary: #1f2937;
  --text-secondary: #6b7280;
  --shadow: 0 1px 3px 0 rgba(0, 0, 0, 0.1);
}

/* Mobile styles (default) */
.element {
  padding: 1rem;
  font-size: 1rem;
}

/* Desktop overrides */
@media (min-width: 768px) {
  .element {
    padding: 1.5rem;
    font-size: 1.125rem;
  }
}
```

### Logging Conventions

**Backend:**
- Use `console.log()` for informational messages
- Use `console.error()` for errors
- Log method entry points
- Log API call details (URL, status, data)
- Log environment variables at startup (mask passwords)

**Frontend:**
- Minimal console logging in production
- Use Vue DevTools for debugging
- Log critical errors only

---

## Key Components & Services

### Backend: PfSenseService

**Location**: `backend/src/services/pfsense.js` (924 lines)

**Purpose**: Singleton service that encapsulates all pfSense API v2 communication.

**Key Methods:**

```javascript
// Authentication
constructor() // Sets up axios client with Basic auth

// Aliases (Firewall Groups)
async getAliases()
async getAlias(name)
async createAlias(name, type, addresses, descr)
async updateAlias(name, updatedFields)
async deleteAlias(name)

// Blocking
async getBlockedItems()              // Get BLOCKED alias contents
async blockIdentifier(identifier)    // Block IP/hostname/alias
async unblockIdentifier(identifier)  // Unblock IP/hostname/alias
async parseIdentifier(identifier)    // Detect type (ip/hostname/alias)
async resolveToBlockable(identifier) // Convert to blockable value

// DHCP
async getDHCPLeases()
async createStaticMapping(mac, ip, hostname, descr)
async deleteStaticMapping(mac)
async getStaticMappings()

// ARP Table
async getARPTable()

// Connected Clients
async getConnectedClients() // Merges DHCP + ARP data

// Pending Changes
async getPendingChanges()
async applyPendingChanges(service) // service = 'dhcp' or 'firewall'

// System Info
async getSystemInfo()
```

**Usage Example:**

```javascript
const pfsense = require('../services/pfsense');

// In route handler
const clients = await pfsense.getConnectedClients();
await pfsense.blockIdentifier('192.168.1.100');
```

### Backend: Authentication Middleware

**Location**: `backend/src/middleware/auth.js`

**Pattern**: Bearer token validation

```javascript
const authenticate = (req, res, next) => {
  const authHeader = req.headers.authorization;

  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({
      success: false,
      error: 'No token provided'
    });
  }

  const token = authHeader.substring(7);

  if (token !== process.env.ADMIN_PASSWORD) {
    return res.status(401).json({
      success: false,
      error: 'Invalid token'
    });
  }

  next();
};
```

**Security Note**: Token IS the admin password. Simple but functional for single-admin use.

### Frontend: Auth Store

**Location**: `frontend/src/stores/auth.js`

**Purpose**: Manage authentication state and token persistence.

```javascript
import { defineStore } from 'pinia';
import axios from 'axios';

export const useAuthStore = defineStore('auth', {
  state: () => ({
    token: localStorage.getItem('token') || null,
    isAuthenticated: !!localStorage.getItem('token')
  }),

  actions: {
    async login(password) {
      const response = await axios.post('/api/auth/login', { password });
      this.token = response.data.token;
      this.isAuthenticated = true;
      localStorage.setItem('token', this.token);
      axios.defaults.headers.common['Authorization'] = `Bearer ${this.token}`;
      return { success: true };
    },

    logout() {
      this.token = null;
      this.isAuthenticated = false;
      localStorage.removeItem('token');
      delete axios.defaults.headers.common['Authorization'];
    },

    initAuth() {
      if (this.token) {
        axios.defaults.headers.common['Authorization'] = `Bearer ${this.token}`;
      }
    }
  }
});
```

### Frontend: Pending Store

**Location**: `frontend/src/stores/pending.js`

**Purpose**: Track pending changes across pfSense services (Phase 2).

```javascript
export const usePendingStore = defineStore('pending', {
  state: () => ({
    hasPending: false,
    totalCount: 0,
    services: [],        // [{ service, hasPending, count }]
    showPanel: false,
    loading: false
  }),

  actions: {
    async checkPending() {
      const response = await axios.get('/api/pending');
      // Update state
    },

    async applyService(serviceName) {
      await axios.post(`/api/pending/apply/${serviceName}`);
      await this.checkPending();
    }
  }
});
```

### Frontend: Router Guards

**Location**: `frontend/src/router/index.js`

```javascript
router.beforeEach((to, from, next) => {
  const authStore = useAuthStore();

  if (to.meta.requiresAuth && !authStore.isAuthenticated) {
    next('/login');
  } else if (to.path === '/login' && authStore.isAuthenticated) {
    next('/');
  } else {
    next();
  }
});
```

---

## API Design

### Authentication Flow

```
1. Client → POST /api/auth/login { password: "..." }
2. Backend → Validate password === ADMIN_PASSWORD
3. Backend → Return { token: password, message: "..." }
4. Client → Store token in localStorage
5. Client → Set axios.defaults.headers.common['Authorization'] = Bearer ${token}
6. All requests → Include Bearer token
7. Backend → Validate token === ADMIN_PASSWORD
```

### Response Format

**Success:**
```json
{
  "success": true,
  "data": { ... },
  "message": "Optional success message"
}
```

**Error:**
```json
{
  "success": false,
  "error": "User-friendly error message"
}
```

### API Endpoints Catalog

#### Public Endpoints
- `GET /health` - Health check
- `POST /api/auth/login` - Authentication

#### Legacy Client Management (backward compatibility)
- `GET /api/clients/connected` - List connected devices
- `GET /api/clients/blocked` - List blocked devices
- `POST /api/clients/:mac/block` - Block by MAC (deprecated)
- `POST /api/clients/:mac/unblock` - Unblock by MAC (deprecated)

#### Unified Blocking API (Phase 2)
- `GET /api/blocked` - List all blocked items with metadata
- `POST /api/blocked/:identifier/block` - Block IP/hostname/alias
- `POST /api/blocked/:identifier/unblock` - Unblock IP/hostname/alias

**Identifier Types:**
- IP address: `192.168.1.100`
- Hostname: `johns-laptop`
- Alias name: `GUEST_DEVICES`

#### Group/Alias Management (Phase 2)
- `GET /api/groups` - List all aliases
- `GET /api/groups/:name` - Get alias details
- `POST /api/groups` - Create alias
- `PUT /api/groups/:name` - Update alias
- `DELETE /api/groups/:name` - Delete alias
- `POST /api/groups/:name/block` - Block group
- `POST /api/groups/:name/unblock` - Unblock group
- `POST /api/groups/:name/members` - Add member
- `DELETE /api/groups/:name/members/:member` - Remove member
- `GET /api/groups/client/:identifier` - Get client's groups
- `POST /api/groups/client/:identifier` - Update client's groups

#### DHCP Static Mappings (Phase 2)
- `GET /api/dhcp/static` - List static reservations
- `POST /api/dhcp/static` - Create static reservation
- `DELETE /api/dhcp/static/:mac` - Remove static reservation
- `POST /api/dhcp/validate-ip` - Validate IP address

#### Pending Changes (Phase 2)
- `GET /api/pending` - Get pending changes
- `POST /api/pending/apply/:service` - Apply changes (dhcp/firewall)

#### Statistics
- `GET /api/stats/overview` - Dashboard stats

### Identifier Resolution (Phase 2)

**Backend automatically resolves identifiers:**

```javascript
// Parse identifier type
parseIdentifier('192.168.1.100')  → { type: 'ip', value: '192.168.1.100' }
parseIdentifier('johns-laptop')   → { type: 'hostname', value: 'johns-laptop' }
parseIdentifier('GUEST_DEVICES')  → { type: 'alias', value: 'GUEST_DEVICES' }

// Resolve to blockable value
resolveToBlockable('johns-laptop')   → looks up in DHCP → returns IP
resolveToBlockable('GUEST_DEVICES')  → verifies alias exists → returns 'GUEST_DEVICES'
```

---

## State Management

### Pinia Stores

**Two stores:**
1. **auth.js** - Authentication state (token, isAuthenticated)
2. **pending.js** - Pending changes tracking (hasPending, services, counts)

### Local Component State

**Complex components use local `ref()` for:**
- Loading states (`loading`, `saving`, `processing`)
- Form data (`formData`, `staticIPInput`)
- UI state (`showModal`, `expandedGroups`, `selectedGroups`)
- Error messages (`error`, `validationError`)

**Example from ConnectedClientsView:**

```javascript
const clients = ref([]);           // API data
const loading = ref(true);         // Fetch state
const processingMAC = ref('');     // Which client is being processed
const showGroupManager = ref('');  // Which client's panel is open
const selectedGroups = ref([]);    // Multi-select state
```

---

## Development Workflow

### Local Development (Without Docker)

**Backend:**
```bash
cd backend
npm install
cp ../.env .env
npm run dev  # Starts nodemon on port 3000
```

**Frontend:**
```bash
cd frontend
npm install
npm run dev  # Starts Vite on port 5173 with HMR
```

### Docker Development

```bash
# Build containers
docker compose build

# Start services
docker compose up -d

# View logs
docker compose logs -f backend
docker compose logs -f frontend

# Restart after code changes
docker compose restart backend

# Rebuild and restart
docker compose up -d --build

# Stop
docker compose down
```

### NPM Scripts

**Backend (`backend/package.json`):**
- `npm start` - Production (node src/index.js)
- `npm run dev` - Development (nodemon with auto-reload)

**Frontend (`frontend/package.json`):**
- `npm run dev` - Dev server with HMR (port 5173)
- `npm run build` - Production build to dist/
- `npm run preview` - Preview production build

### Git Workflow

**Branch Strategy:**
- Development on feature branches (e.g., `claude/...`)
- Descriptive commit messages
- Phase-based development

**Commit Message Style:**
```
Action: Description

Examples:
- "Phase 2 Complete: Static IP Reservations & Pending Changes System"
- "Fix alias address field parsing - handle arrays correctly"
- "Add alias/group management API endpoints"
```

### Environment Variables

**Required in `.env`:**
```bash
# pfSense Configuration
PFSENSE_URL=http://host.docker.internal:4443
PFSENSE_USERNAME=admin
PFSENSE_PASSWORD=pfsense

# Application
ADMIN_PASSWORD=changeme
BLOCKED_ALIAS_NAME=BLOCKED

# DHCP Configuration
DHCP_RANGE_START=100
DHCP_RANGE_END=200
```

---

## Testing & Debugging

### Current State

**No automated tests** - Manual testing only.

**Testing Workflow:**
1. Start application (Docker or local)
2. Test each feature manually
3. Check browser console for errors
4. Check backend logs for API errors

### Debugging Tips

**Backend:**
```bash
# View logs
docker compose logs -f backend

# Or in local dev
cd backend && npm run dev  # Shows console.log output
```

**Frontend:**
- Use Vue DevTools browser extension
- Check browser console for errors
- Use Vue DevTools to inspect component state and Pinia stores

**API Testing:**
```bash
# Health check
curl http://localhost:8080/health

# Login (get token)
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"password":"changeme"}'

# Get connected clients (with token)
curl http://localhost:8080/api/clients/connected \
  -H "Authorization: Bearer changeme"
```

### Common Issues

**"Cannot connect to pfSense"**
- Check `PFSENSE_URL` in `.env`
- Verify pfSense API v2 is enabled
- Check network connectivity from Docker container

**"No clients showing up"**
- Verify DHCP is enabled
- Check if devices are actually connected
- Ensure API user has permissions

**"Block/unblock not working"**
- Verify `BLOCKED` alias exists in pfSense
- Check firewall rules reference the alias
- Verify API user has firewall permissions

---

## Deployment

### Docker Compose Production

```bash
# Set environment variables in .env
cp .env.example .env
nano .env  # Edit with real values

# Build optimized images
docker compose build

# Start in detached mode
docker compose up -d

# Monitor
docker compose ps
docker compose logs
```

### Ports

- **Frontend**: http://localhost:8080
- **Backend**: http://localhost:3001 (also proxied through frontend)

### Production Considerations

**Security:**
- Change `ADMIN_PASSWORD` immediately
- Use HTTPS via reverse proxy (Caddy/Nginx)
- Restrict access via firewall rules
- Consider VPN access only

**Performance:**
- Auto-refresh every 30s may cause API load
- Large networks (100+ devices) may need pagination
- Consider caching frequently accessed data

**Monitoring:**
- Check logs regularly
- Monitor pfSense API response times
- Watch for rate limit hits

### Reverse Proxy Example (Nginx)

```nginx
server {
    listen 443 ssl http2;
    server_name wifi-manager.yourdomain.com;

    ssl_certificate /path/to/cert.pem;
    ssl_certificate_key /path/to/key.pem;

    location / {
        proxy_pass http://localhost:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

---

## Recent Changes & Roadmap

### Git History (Recent Commits)

```
0396758 - Fix add to group code
21635ae - Phase 3 planning
18a2def - Phase 2 Complete: Static IP Reservations & Pending Changes System
968e310 - Phase 2 Part 1: Add Groups/Alias Management UI
827de76 - Consolidate block/unblock API with unified IP/hostname/alias support
```

### Phase 2 Changes (Completed)

**Major Features Added:**

1. **Groups/Alias Management**
   - New route: `/api/groups` with full CRUD
   - New view: `GroupsView.vue` (939 lines)
   - Block/unblock entire groups
   - Add/remove members from groups
   - Protected groups (BLOCKED, WAN, LAN)

2. **Static IP Reservations**
   - New route: `/api/dhcp/static`
   - Create DHCP static mappings from UI
   - IP validation (must be outside DHCP range)

3. **Pending Changes System**
   - New route: `/api/pending`
   - New store: `pending.js`
   - Bell icon notification in navbar
   - Apply changes per service

4. **Unified Blocking API**
   - New route: `/api/blocked`
   - Support for IP, hostname, and alias blocking
   - Automatic identifier resolution

5. **Group Membership Management**
   - Multi-select checkboxes in ConnectedClientsView
   - Inline panel for group assignment
   - Real-time change detection

**Breaking Changes:**
- Blocking now uses IP instead of MAC internally
- Legacy MAC-based endpoints maintained for backward compatibility

**UI Changes:**
- ConnectedClientsView grew from ~500 to 1193 lines
- Added "Groups" navigation item
- Added notification bell in navbar
- Added static IP modal

### Phase 3 Plans (NOT Implemented)

**Event Tracking System** - Planned but not yet implemented

**Documentation Available** (90KB of planning):
- `START_HERE.md` - Overview and navigation
- `EVENT_TRACKING_README.md` - Quick reference
- `EVENT_TRACKING_SUMMARY.md` - Executive summary
- `EVENT_TRACKING_QUICK_REFERENCE.md` - Implementation checklist
- `EVENT_TRACKING_ARCHITECTURE.md` - System design
- `EVENT_TRACKING_ANALYSIS.md` - Complete analysis + 950 lines of code

**Planned Features:**
- File-based JSONL event logging
- EventLogger service
- ConnectionTracker service (DHCP polling)
- `/api/events` endpoint with filtering
- History view UI
- 11 event types (device.connected, device.blocked, etc.)

**Timeline**: 2-3 weeks estimated
**Status**: Planning complete, implementation pending

---

## Common Tasks

### Adding a New API Endpoint

1. **Create/update route file** in `backend/src/routes/`
2. **Add method to PfSenseService** if pfSense interaction needed
3. **Register route** in `backend/src/index.js`
4. **Test with curl** or Postman
5. **Add frontend API call** in appropriate view

**Example:**

```javascript
// backend/src/routes/example.js
const express = require('express');
const router = express.Router();
const pfsense = require('../services/pfsense');

router.get('/example', async (req, res) => {
  try {
    const data = await pfsense.someMethod();
    res.json({ success: true, data });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

module.exports = router;

// backend/src/index.js
const exampleRoutes = require('./routes/example');
app.use('/api/example', authenticate, exampleRoutes);
```

### Adding a New View

1. **Create Vue file** in `frontend/src/views/`
2. **Register route** in `frontend/src/router/index.js`
3. **Add navigation link** in `NavigationBar.vue`
4. **Follow component pattern** (see [Component Structure](#component-structure))

**Example:**

```javascript
// frontend/src/router/index.js
{
  path: '/example',
  name: 'Example',
  component: () => import('../views/ExampleView.vue'),
  meta: { requiresAuth: true }
}

// frontend/src/components/NavigationBar.vue
// Add to navItems array
{
  name: 'Example',
  path: '/example',
  icon: '📋'
}
```

### Adding a New pfSense API Method

1. **Add method** to `PfSenseService` class in `backend/src/services/pfsense.js`
2. **Follow error handling pattern**
3. **Log method entry and errors**
4. **Return transformed data**

**Example:**

```javascript
async getExample() {
  try {
    console.log('Fetching example data...');
    const response = await this.client.get('/api/v2/example');
    return response.data;
  } catch (error) {
    console.error('Error fetching example:', error.message);
    if (error.response) {
      console.error('Response:', error.response.data);
    }
    throw new Error('Failed to fetch example data');
  }
}
```

### Modifying Environment Variables

1. **Update `.env.example`** with new variable
2. **Access in backend** via `process.env.VAR_NAME`
3. **Add to docker-compose.yml** environment section
4. **Document in README.md**

### Working with Pending Changes

**When making changes that require pfSense apply:**
1. Check for pending changes: `GET /api/pending`
2. Make your change (e.g., create static IP, update alias)
3. Re-check pending: `GET /api/pending`
4. Apply changes: `POST /api/pending/apply/dhcp` or `/api/pending/apply/firewall`
5. Update UI to reflect applied state

---

## Best Practices for AI Assistants

### When Working on This Codebase

**DO:**
- ✅ Follow established naming conventions
- ✅ Use the consistent error handling pattern
- ✅ Add console.log() for debugging in backend
- ✅ Keep mobile-first CSS approach
- ✅ Use `ref()` for local state, Pinia for global
- ✅ Test in Docker after changes
- ✅ Update documentation if adding features
- ✅ Check for pending changes after pfSense modifications
- ✅ Follow the existing component structure pattern
- ✅ Use `<script setup>` syntax for new components

**DON'T:**
- ❌ Create shared component library (keep self-contained)
- ❌ Add frontend API service layer (use axios directly)
- ❌ Change authentication mechanism without discussion
- ❌ Add database without explicit requirement
- ❌ Break backward compatibility without noting it
- ❌ Add automated tests without discussing framework choice
- ❌ Implement Phase 3 features without confirming readiness
- ❌ Modify protected groups (BLOCKED, WAN, LAN) deletion behavior
- ❌ Change token storage mechanism

### Code Quality Guidelines

**Backend:**
- Validate all user inputs
- Use try-catch for all async operations
- Log errors with context
- Return consistent response format
- Use environment variables for config
- Accept self-signed certificates for pfSense

**Frontend:**
- Handle loading states
- Show user-friendly error messages
- Clean up intervals in `onUnmounted()`
- Use computed properties for derived state
- Debounce expensive operations
- Test on mobile viewport sizes

### Performance Considerations

- Auto-refresh is 30 seconds (not configurable via UI)
- Large components (>1000 lines) may benefit from splitting
- Consider pagination for networks with 100+ devices
- pfSense API calls are not cached (always fresh data)

### Security Considerations

- Token is stored in localStorage (XSS risk acknowledged)
- Simple password auth (single admin only)
- No rate limiting on frontend
- Self-signed certificates accepted (pfSense typical setup)
- No CSRF protection (stateless API)

**These are known limitations of Phase 1/2. Future phases may address them.**

### Documentation Updates

**When adding features:**
1. Update `README.md` if user-facing
2. Update `PROJECT_STATUS.md` if completing a phase
3. Update this `CLAUDE.md` if changing conventions
4. Add inline code comments for complex logic

### Git Practices

- Write descriptive commit messages
- Develop on feature branches
- Don't push to main/master without approval
- Reference phase numbers in commits (e.g., "Phase 2: ...")

### Testing Before Committing

**Minimum Manual Testing:**
1. Build succeeds: `docker compose build`
2. Services start: `docker compose up -d`
3. Frontend loads: Visit http://localhost:8080
4. Login works
5. Navigate to affected pages
6. Test changed functionality
7. Check browser console for errors
8. Check backend logs: `docker compose logs backend`

---

## Quick Reference

### Important Constants

```javascript
// Protected Groups (cannot delete)
PROTECTED_GROUPS = ['BLOCKED', 'WAN', 'LAN', 'WANIP', 'LANIP']

// Auto-refresh interval
REFRESH_INTERVAL = 30000  // 30 seconds

// DHCP range (from .env)
DHCP_RANGE_START = 100    // Last octet
DHCP_RANGE_END = 200      // Last octet
```

### Key Directories

```
backend/src/services/    # pfSense integration
backend/src/routes/      # API endpoints
backend/src/middleware/  # Auth middleware
frontend/src/views/      # Main UI pages
frontend/src/stores/     # Pinia state stores
frontend/src/components/ # Reusable components (just NavigationBar)
```

### Useful Commands

```bash
# Docker
docker compose up -d              # Start services
docker compose down               # Stop services
docker compose logs -f backend    # Follow backend logs
docker compose restart backend    # Restart backend
docker compose build --no-cache   # Rebuild from scratch

# NPM
cd backend && npm run dev         # Backend dev mode
cd frontend && npm run dev        # Frontend dev mode with HMR
npm run build                     # Production build

# API Testing
curl http://localhost:8080/health
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"password":"changeme"}'
```

### File Sizes

- **Small** (<200 lines): Most routes, middleware, stores
- **Medium** (200-500 lines): Most views, pfsense.js sections
- **Large** (500+ lines): pfsense.js (924), ConnectedClientsView (1193), GroupsView (939)

---

## Additional Resources

### Documentation Files

- `README.md` - User documentation and setup guide
- `QUICKSTART.md` - 5-minute setup walkthrough
- `PROJECT_STATUS.md` - Phase tracking (may be outdated)
- `START_HERE.md` - Phase 3 planning entry point
- `DOCUMENTATION_INDEX.md` - Event tracking docs navigation
- `EVENT_TRACKING_*.md` - Phase 3 planning (6 files, 90KB)

### External Documentation

- [pfSense API v2 Docs](https://docs.netgate.com/pfsense/en/latest/api/index.html)
- [Vue 3 Docs](https://vuejs.org/)
- [Pinia Docs](https://pinia.vuejs.org/)
- [Vite Docs](https://vitejs.dev/)
- [Express Docs](https://expressjs.com/)

### Claude Code Configuration

**Location**: `.claude/settings.local.json`

**Pre-approved commands:**
- Git operations (commit, add)
- Docker operations (compose, exec, logs)
- API testing (curl with auth)
- Utilities (echo, ls, awk, ping)
- WebSearch

---

## Version History

- **2025-11-26**: Created comprehensive CLAUDE.md
- **Phase 2 Complete**: Groups, Static IPs, Pending Changes
- **Phase 1 Complete**: Core blocking/unblocking functionality

---

**For questions or clarifications, refer to the extensive documentation in this repository or explore the codebase directly. Happy coding!** 🚀
