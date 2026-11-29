# 📺 TV Broadcast Simulator — Presentation Guide

> **Live Remote URL:** https://tv-simulator-wt-project-xiha.vercel.app
> **GitHub Repo:** https://github.com/SahilKhaire2006/TV-Simulator_WT_Project

---

## 🗂️ Member Assignments Overview

| Member | Role | Technology |
|--------|------|-----------|
| **Member 1** | WebSocket Server + Admin Dashboard | Java WebSocket, Servlet, JSP |
| **Member 2** | TV Client Player + Commercials | JSP, JavaScript, HLS.js, JDBC |
| **Member 3** | Auth + Database + All User Features | JDBC, MySQL, Java Servlet |
| **Member 4** | PWA Remote Control | React, Vite, WebSocket, Vercel |

---

## 🎤 Presentation Speaking Order

```
Opening (30s) → Member 1 → Member 2 → Member 4 → Member 3
```

---

## 🟦 Opening Statement (Any one member — 30 seconds)

> *"We built a Virtual Television Broadcast Simulator — a full-stack real-time system
> where multiple TV screens can be controlled simultaneously from a remote control,
> just like a real broadcast network. It uses Java WebSockets on the backend,
> a JSP-based TV client, a React PWA remote deployed on Vercel, and MySQL for
> user data. Let me hand it to Member 1 who will show you the server."*

---

---

# 👤 MEMBER 1 — WebSocket Server + Admin Dashboard

## 🗂️ Files You Own

### Backend
| File | Purpose |
|------|---------|
| `backend/src/main/java/com/simulator/websocket/TVServerEndpoint.java` | Central WebSocket hub — the core of the entire system |
| `backend/src/main/java/com/simulator/websocket/TVWebSocketConfig.java` | Registers the WebSocket endpoint with Tomcat |
| `backend/src/main/java/com/simulator/model/WsMessage.java` | Message format DTO — all message types and commands |
| `backend/src/main/java/com/simulator/model/ClientState.java` | Stores state of each connected TV (channel, volume, power, mute) |
| `backend/src/main/java/com/simulator/model/Channel.java` | Channel POJO — holds the 24-channel catalog |

### Frontend
| File | Purpose |
|------|---------|
| `backend/src/main/webapp/WEB-INF/views/dashboard.jsp` | Admin dashboard — connected TVs, channel catalog, DB status |

---

## 🎤 What You Say (3-4 minutes)

**Opening line:**
> *"I built the core broadcast hub — the Java WebSocket server that every TV
> and every remote connects to."*

**Step 1 — Show admin dashboard:**
- Open `http://localhost:8085/tv-simulator/`
- Point out: DB Connected badge, 0 clients connected, 24 channels in catalog

**Step 2 — Show TVs connecting live:**
- Open `client-player.jsp` in one tab → watch Connected TVs counter go to **1**
- Open second `client-player.jsp` tab → counter goes to **2**
- Show the TV clients table — ID, Label, Channel, Volume, State all update live

**Step 3 — Show your code:**
```java
// TVServerEndpoint.java — two separate session maps
TV_SESSIONS    → ConcurrentHashMap<String, ClientState>  // TV clients only
ALL_SESSIONS   → ConcurrentHashMap<String, Session>      // TVs + Remotes
CLIENT_ID_MAP  → ConcurrentHashMap<Integer, String>      // ID → sessionId lookup
```

**Step 4 — Explain command routing:**
```java
// handleCommand() in TVServerEndpoint.java
if (targetId == -1) {
    // Broadcast to ALL TVs
    TV_SESSIONS.forEach((sid, cs) -> applyCommand(cmd, msg, cs, ...))
} else {
    // Target specific TV by clientId
    String sid = CLIENT_ID_MAP.get(targetId)
    applyCommand(cmd, msg, TV_SESSIONS.get(sid), ...)
}
```

**Key sentence to say:**
> *"When a TV connects it registers as payload 'TV' — the server assigns it
> a clientId and stores its state. When a remote connects as 'REMOTE', it gets
> no state — it just sends commands. This separation is what allows one remote
> to control many TVs independently."*

**Hand off line:**
> *"Now that the server is running and TVs are connected, let me show you what
> those TV screens actually look like — Member 2."*

---

## 📚 What You Need to Understand

### WebSocket Lifecycle Annotations
- `@ServerEndpoint("/ws/tv")` — maps the class to a WebSocket URL
- `@OnOpen` — fires when a new client connects
- `@OnMessage` — fires when a message is received
- `@OnClose` — fires when a client disconnects
- `@OnError` — fires on connection errors

### Why ConcurrentHashMap?
Multiple TV clients connect simultaneously from different browser threads.
`ConcurrentHashMap` is thread-safe — prevents race conditions when two TVs
connect at exactly the same time.

### Two Client Types
- **TV clients** → stored in `TV_SESSIONS`, receive commands, have `ClientState`
- **Remote controls** → NOT in `TV_SESSIONS`, send commands, have no state

### Message Flow
```
Remote → sends COMMAND → TVServerEndpoint.handleCommand()
                              ↓
                         applyCommand() updates ClientState
                              ↓
                         sends STATE_UPDATE to target TV
                              ↓
                         sends STATE_UPDATE to all remotes (LCD refresh)
```

### WsMessage Types to Know
| Type | Direction | Purpose |
|------|-----------|---------|
| `REGISTER` | Client → Server | Client identifies itself as TV or REMOTE |
| `COMMAND` | Remote → Server | Send a control command |
| `STATE_UPDATE` | Server → Client | Push new TV state |
| `CLIENT_LIST` | Server → Remote | List of all connected TVs |
| `PING` / `PONG` | Both | Keepalive to prevent timeout |

---

---

# 👤 MEMBER 2 — TV Client Player + Commercials

## 🗂️ Files You Own

### Backend
| File | Purpose |
|------|---------|
| `backend/src/main/java/com/simulator/controller/CommercialServlet.java` | REST API for ads — GET active, POST create, PUT update, DELETE |
| `backend/src/main/java/com/simulator/dao/CommercialDAO.java` | JDBC — all database operations for commercials |
| `backend/src/main/java/com/simulator/model/Commercial.java` | Commercial POJO |

### Frontend
| File | Purpose |
|------|---------|
| `backend/src/main/webapp/client-player.jsp` | The entire TV client — video player, overlays, WebSocket client, broadcast sync |

---

## 🎤 What You Say (3-4 minutes)

**Opening line:**
> *"I built the TV client — this is what runs on each television screen,
> and the commercial ad system that monetises the broadcast."*

**Step 1 — Show TV screens:**
- Bring the two TV client tabs to focus side by side
- Show: CRT scanline overlay, channel banner (`CH 01 NovaStar News`)
- Show status bar at bottom — WS Connected, Client ID, CH, VOL, Genre

**Step 2 — Show broadcast sync:**
- Point out both TVs are on the exact same video frame
- Explain: they independently calculate the same seek position

**Step 3 — Show your sync code:**
```javascript
// client-player.jsp — getLiveTarget()
function getLiveTarget(ch, dur) {
    const elapsedSec = (serverNow() - _broadcastEpoch) / 1000
    const shift = (ch - 1) * 73   // each channel has a 73s phase offset
    return ((elapsedSec + shift) % dur + dur) % dur
}
// Every TV calculates this independently → same result → same frame
```

**Step 4 — Show commercial system:**
- Open admin dashboard → scroll to Commercial Ad Management
- Show existing seeded ads in the list
- Add a new commercial live (title: "Demo Ad", content: "Buy our product!")
- Show it appears in the list immediately

**Step 5 — Show commercial code:**
```javascript
// client-player.jsp — commercial break every 5 minutes
setInterval(() => {
    if (tvState.powered) showCommercialBreak(tvState.channel)
}, 5 * 60 * 1000)

// Fetches from DB — channel-specific or all-channel ads
fetch('/tv-simulator/api/commercials?channel=' + channelNumber)
```

**Key sentence to say:**
> *"Every TV independently calculates the same seek position using the server's
> broadcast epoch — just like how every TV in a city shows the same frame at
> the same time. No server coordination is needed after the initial sync."*

**Hand off line:**
> *"The TV screens are running and showing content. Now let me show you
> the remote control that controls all of them — Member 4."*

---

## 📚 What You Need to Understand

### How the TV Client Registers
```javascript
ws.send(JSON.stringify({
    type: 'REGISTER',
    payload: 'TV',           // identifies as a TV (not a remote)
    clientLabel: 'Living Room TV #123'
}))
```
Server responds with `STATE_UPDATE` containing the assigned `clientId` and `broadcastEpoch`.

### Broadcast Synchronisation
- Server sends `broadcastEpoch` = `System.currentTimeMillis()` at server start (fixed)
- Server sends `serverTime` = current time on each message
- Client calculates `clockOffset = serverTime - Date.now()` (corrects for network delay)
- `getLiveTarget(ch, dur)` uses the offset to find the exact seek position
- Result: every TV on the same channel shows the same frame, like a real broadcast

### HLS vs MP4
- **Channel 1** — uses HLS.js to stream `mux.dev` test stream (live-like)
- **Channels 2-24** — use local MP4 files with loop + seek to simulate live
- **Signal Lost** — channels outside 1-24 show `signal_lost.mp4`

### CommercialDAO Key SQL
```sql
-- Get ads for a specific channel (or all-channel ads)
SELECT * FROM commercials
WHERE is_active = TRUE
AND (target_channel IS NULL OR target_channel = ?)
```
`target_channel IS NULL` means the ad shows on every channel.

### REST API Endpoints You Own
| Method | URL | Access |
|--------|-----|--------|
| GET | `/api/commercials` | Public |
| GET | `/api/commercials?channel=N` | Public |
| GET | `/api/commercials?all=true` | Admin only |
| POST | `/api/commercials` | Admin only |
| PUT | `/api/commercials` | Admin only |
| DELETE | `/api/commercials?id=N` | Admin only |

---

---

# 👤 MEMBER 3 — Authentication + Database + User Features

## 🗂️ Files You Own

### Backend — Database Infrastructure
| File | Purpose |
|------|---------|
| `backend/src/main/java/com/simulator/db/DBConnection.java` | JDBC connection manager — reads `db.properties` |
| `backend/src/main/java/com/simulator/db/SchemaInitializer.java` | Auto-creates all 7 tables on server startup |
| `backend/src/main/java/com/simulator/db/PasswordUtil.java` | SHA-256 hashing for passwords and PINs |
| `backend/src/main/java/com/simulator/listener/AppStartupListener.java` | Runs on startup — triggers schema init and admin seeding |
| `backend/src/main/resources/db.properties.template` | Config template (actual `db.properties` is gitignored) |
| `backend/sql/init.sql` | Full database schema SQL |

### Backend — Auth
| File | Purpose |
|------|---------|
| `backend/src/main/java/com/simulator/controller/AuthServlet.java` | REST API — register, login, logout, me |
| `backend/src/main/java/com/simulator/dao/UserDAO.java` | JDBC — register, login, session tokens, admin seed |
| `backend/src/main/java/com/simulator/model/User.java` | User POJO |

### Backend — User Features
| File | Purpose |
|------|---------|
| `backend/src/main/java/com/simulator/controller/FavoriteServlet.java` | REST API for favourites |
| `backend/src/main/java/com/simulator/dao/FavoriteDAO.java` | JDBC — add, remove, list favourites |
| `backend/src/main/java/com/simulator/model/Favorite.java` | Favourite POJO |
| `backend/src/main/java/com/simulator/controller/VisitHistoryServlet.java` | REST API for visit history |
| `backend/src/main/java/com/simulator/dao/VisitHistoryDAO.java` | JDBC — record visits, aggregate counts |
| `backend/src/main/java/com/simulator/model/VisitRecord.java` | Visit record POJO |
| `backend/src/main/java/com/simulator/controller/ParentalControlServlet.java` | REST API — lock, unlock, PIN, enable/disable |
| `backend/src/main/java/com/simulator/dao/ParentalControlDAO.java` | JDBC — locked channels, PIN hash/verify |

---

## 🎤 What You Say (4-5 minutes)

**Opening line:**
> *"I built the entire database layer — the schema, authentication, session
> management, favourites, visit history, and parental control — all connected
> to MySQL using JDBC."*

### Part A — Auth (1 min)

**Step 1 — Register live:**
- Click 👤 icon on remote → show Register form
- Register user `demo` with password `demo123`
- Show toast: "Account created!"

**Step 2 — Show MySQL:**
```sql
SELECT id, username, password, role FROM users;
-- password column shows SHA-256 hash, never plain text
SELECT token, user_id, expires_at FROM sessions;
-- token stored, expires in 24 hours
```

**Key point:**
> *"The password is never stored in plain text. It goes through SHA-256 hashing
> with a salt before hitting the database. Even if someone stole the database,
> they can't reverse the hash to get the original password."*

### Part B — Favourites + Visit History (1.5 min)

**Step 3 — Show favourites:**
- Login as `admin` → click ⭐ → panel opens empty
- Add current channel → show success toast
- Show MySQL: `SELECT * FROM favorites WHERE user_id = 1;`

**Step 4 — Show visit history:**
- Switch 3-4 channels via remote → visit history recording happens automatically
- Open admin dashboard → Visit History bar chart now shows bars
- Longer bar = more visits = recommended more

**Code to show:**
```sql
-- Smart upsert — increments count if already exists
INSERT INTO visit_history (user_id, channel_number, visit_count)
VALUES (?, ?, 1)
ON DUPLICATE KEY UPDATE
    visit_count = visit_count + 1,
    last_visited = NOW()

-- Recommendation aggregate across all users
SELECT channel_number, SUM(visit_count) AS total_visits
FROM visit_history
GROUP BY channel_number
ORDER BY total_visits DESC
```

### Part C — Parental Control (1.5 min)

**Step 5 — Enable and lock channels:**
- Click 🛡 → Enable toggle ON
- Tap CH 17 (Gaming) → turns red 🔒
- Tap CH 23 (Anime) → turns red 🔒

**Step 6 — Trigger PIN prompt:**
- Type `1` `7` on keypad → PIN prompt modal appears
- Type wrong PIN → "Invalid PIN" error
- Type correct PIN → channel unlocks, TV switches to CH 17

**Step 7 — Show MySQL:**
```sql
SELECT * FROM parental_control;    -- locked channels per user
SELECT parental_pin FROM user_settings WHERE user_id = 1;
-- PIN stored as SHA-256 hash
```

**Key closing sentence:**
> *"All 7 database tables are created automatically when the server starts —
> no manual SQL setup needed. Every sensitive value — passwords and PINs —
> is stored as a SHA-256 hash. The plain text never touches the database."*

---

## 📚 What You Need to Understand

### The 7 Database Tables
| Table | Stores |
|-------|--------|
| `users` | username, hashed password, role (user/admin) |
| `sessions` | auth token, user_id, 24hr expiry |
| `favorites` | user_id + channel_number (unique pair) |
| `visit_history` | user_id + channel_number + visit_count |
| `parental_control` | user_id + channel_number + is_locked |
| `user_settings` | user_id + hashed PIN + parental_enabled flag |
| `commercials` | ad title, content, target_channel, duration |

### Why Token Auth (not cookies)?
The frontend is on **Vercel** (different domain) and the backend is on **Tomcat**.
Cookies don't work cross-origin by default. Tokens in `localStorage` sent as
`X-Auth-Token` header work from any domain.

### JDBC Flow (every DAO follows this pattern)
```java
try (Connection c = DBConnection.getConnection();
     PreparedStatement ps = c.prepareStatement("SELECT ...")) {
    ps.setInt(1, userId);        // parameterized — prevents SQL injection
    try (ResultSet rs = ps.executeQuery()) {
        while (rs.next()) {
            // read data
        }
    }
}
```

### PreparedStatement vs Statement
- **Statement** — vulnerable to SQL injection (`"SELECT * WHERE id = " + input`)
- **PreparedStatement** — safe, parameters are escaped automatically

### SHA-256 Hashing
```java
// PasswordUtil.java
MessageDigest md = MessageDigest.getInstance("SHA-256")
byte[] hash = md.digest((SALT + password).getBytes(UTF_8))
return HexFormat.of().formatHex(hash)  // 64-char hex string stored in DB
```

### Key SQL Patterns to Know
```sql
INSERT IGNORE                           -- skip if duplicate (favourites)
ON DUPLICATE KEY UPDATE                 -- upsert (visit counting)
SUM() GROUP BY                          -- aggregate (recommendations)
DATE_ADD(NOW(), INTERVAL 24 HOUR)       -- session expiry
```

---

---

# 👤 MEMBER 4 — PWA Remote Control

## 🗂️ Files You Own

### Frontend
| File | Purpose |
|------|---------|
| `frontend-remote/src/App.jsx` | The entire remote control UI — LCD, keypad, CH/VOL controls, power, mute, broadcast, all panel integrations, PIN modal |
| `frontend-remote/src/hooks/useWebSocket.js` | WebSocket hook — connect, auto-reconnect, ping/pong |
| `frontend-remote/src/hooks/useAuth.jsx` | Auth context — login/register/logout state management |
| `frontend-remote/src/components/AuthPanel.jsx` | Login/Register form UI |
| `frontend-remote/src/components/FavoritesPanel.jsx` | ⭐ Favourites panel — list, add, remove, tune-to |
| `frontend-remote/src/components/ParentalControlPanel.jsx` | 🛡 Parental control panel — toggle, channel lock grid, PIN setup |
| `frontend-remote/src/api/client.js` | API client — token storage, all HTTP calls, ngrok header |
| `frontend-remote/src/main.jsx` | React entry point — wraps app with AuthProvider |
| `frontend-remote/src/index.css` | All custom styles — remote shell, LCD, keypad, buttons |
| `frontend-remote/vite.config.js` | Vite dev server + proxy to Tomcat |
| `frontend-remote/vercel.json` | Vercel deployment config |
| `frontend-remote/package.json` | Project dependencies |

---

## 🎤 What You Say (3-4 minutes)

**Opening line:**
> *"I built the remote control — a React PWA deployed on Vercel that works
> from any device, anywhere in the world, controlling the TVs in real time."*

**Step 1 — Show the deployed app:**
- Open `https://tv-simulator-wt-project-xiha.vercel.app`
- Show — green Connected dot, TARGET dropdown shows both TVs
- Point out the LCD display, channel info, volume bar

**Step 2 — Channel control:**
- Type `0` `5` on keypad → both TVs switch to CH 05 KidsZone simultaneously
- Show the 1.5 second digit accumulation (floating CH indicator)
- Select TV #1 from dropdown → type `1` `0` → only TV #1 changes to CH 10

**Step 3 — Volume + Power:**
- VOL UP a few times → volume bar on TV increases
- Power OFF TV #2 → off-screen overlay appears on that tab
- Power back ON → resumes

**Step 4 — Show settings panel:**
- Click ⚙ → show WS URL and API Base URL fields
- Explain: locally these are auto-handled by Vite proxy, on Vercel you set ngrok URL

**Step 5 — Show your code:**
```javascript
// useWebSocket.js — auto reconnect on drop
ws.onclose = () => {
    reconnectTimer = setTimeout(connect, 3500)  // retries every 3.5s
}

// App.jsx — digit accumulation for channel entry
setDigitBuffer(prev => {
    const next = prev + digit
    clearTimeout(digitTimer.current)
    digitTimer.current = setTimeout(() => {
        sendCommand('CHANNEL_SET', { channel: parseInt(next) })
    }, 1500)   // commits after 1.5s of no input
    return next
})

// App.jsx — parental control intercept BEFORE sending WebSocket command
const sendCommand = (command, extra = {}) => {
    if (parentalEnabled && command === 'CHANNEL_SET') {
        if (lockedChannels.has(extra.channel)) {
            setShowPinPrompt(true)   // block and show PIN modal
            return
        }
    }
    send({ type: 'COMMAND', command, clientId: targetId, ...extra })
}
```

**Key sentence to say:**
> *"The remote is deployed on Vercel — completely separate from the Java backend.
> It connects directly via WebSocket using an ngrok tunnel to reach our local
> Tomcat server. The parental control check happens right here in the remote
> before any command is even sent — if the channel is locked, the WebSocket
> message never gets sent."*

---

## 📚 What You Need to Understand

### WebSocket Hook — useWebSocket.js
```javascript
// 1. Connect on mount
// 2. On open — send REGISTER as REMOTE
// 3. On message — call onMessage callback (App.jsx handles it)
// 4. On close — schedule reconnect after 3500ms
// 5. Ping every 25s to keep connection alive (prevents server timeout)
```

### React Context for Auth — useAuth.jsx
```javascript
// AuthContext holds: { user, login, register, logout, loading }
// AuthProvider wraps the whole app in main.jsx
// Any component calls: const { user } = useAuth()
// Token stored in localStorage — persists across page refreshes
```

### API Client — client.js
```javascript
// On localhost → getApiBase() returns '' → Vite proxy handles /api/*
// On Vercel   → getApiBase() returns localStorage value (ngrok URL)
// Every request automatically includes: 'X-Auth-Token': getToken()
// Every request includes: 'ngrok-skip-browser-warning': 'true'
```

### Vite Proxy (dev only)
```javascript
// vite.config.js
proxy: {
    '/api': {
        target: 'http://localhost:8085',
        rewrite: path => path.replace(/^\/api/, '/tv-simulator/api')
    }
}
// Browser calls /api/auth/login
// Vite rewrites to http://localhost:8085/tv-simulator/api/auth/login
// No CORS error because Vite makes the request server-side
```

### Vercel Deployment
```json
// vercel.json
{
    "rewrites": [{ "source": "/(.*)", "destination": "/index.html" }]
}
// All URLs (like /settings, /favorites) redirect to index.html
// React Router then handles the route client-side
// Auto-deploys on every git push to main branch
```

### Parental Control Intercept Flow
```
User presses CH 17 on keypad
    ↓
sendCommand('CHANNEL_SET', { channel: 17 })
    ↓
Check: parentalEnabled && lockedChannels.has(17)  → TRUE
    ↓
setPendingChannel(17) + setShowPinPrompt(true)    → PIN modal appears
    ↓
User enters PIN → api.verifyPin(pin) → backend checks hash
    ↓
Correct → send WebSocket command → TV changes channel ✅
Wrong  → toast "Invalid PIN" → channel blocked ❌
```

---

---

## 🚀 How to Run for Presentation

### Step 1 — Start MySQL
MySQL80 service should already be running on Windows.

### Step 2 — Start Tomcat
```bat
A:\VIT-3rd-sem\3rd_sem\wt\CP\tv-broadcast-simulator\.tools\apache-tomcat-10.1.20\bin\startup.bat
```
Wait 15 seconds. Verify: `http://localhost:8085/tv-simulator/` shows **DB: Connected**

### Step 3 — Start React Remote (local testing)
```bat
cd frontend-remote
npm run dev
```
Open: `http://localhost:5173`

### Step 4 — Open TV Clients
Open 2-3 tabs of:
```
http://localhost:8085/tv-simulator/client-player.jsp
```

### Step 5 — For Vercel Remote (ngrok)
```bat
ngrok http 8085
```
Copy the ngrok URL (e.g. `https://xxxx.ngrok-free.app`).
On Vercel app → ⚙ Settings:
- **WS URL:** `wss://xxxx.ngrok-free.app/tv-simulator/ws/tv`
- **API Base:** `https://xxxx.ngrok-free.app/tv-simulator`

### Default Login
```
Username: admin
Password: admin123
```

---

## ❓ Common Questions the Sir May Ask

| Question | Who answers | Answer |
|----------|-------------|--------|
| Why WebSocket instead of HTTP? | M1 | HTTP is request-response — WebSocket is persistent bidirectional, needed for real-time push |
| What is ConcurrentHashMap? | M1 | Thread-safe HashMap — multiple browser threads connect simultaneously |
| How does broadcast sync work? | M2 | Fixed epoch + clock offset → same seek position calculated independently by every TV |
| Why is db.properties not in GitHub? | M3 | Contains real password — added to .gitignore, template committed instead |
| Why token auth not cookies? | M3 | Cross-origin — Vercel and Tomcat are on different domains, cookies blocked by browser SameSite policy |
| What is PreparedStatement? | M3 | Parameterized SQL — prevents SQL injection by escaping user input |
| How does Vercel deployment work? | M4 | Connected to GitHub — every push to main triggers automatic rebuild and deploy |
| What is ngrok? | M4 | Tunnels localhost to internet — Vercel can't reach localhost:8085 directly |
| Why React for the remote? | M4 | Component-based UI, state management, PWA installable on mobile |

---

*Last updated: October 2026*
