# LUMA Web Client Management Scripts

This directory contains shell scripts to efficiently manage the LUMA Web Client Next.js application.

## Available Scripts

### `start.sh` - Start the Application
Starts the Next.js development server in the background and logs output to `app.log`.

**Features:**
- ✅ Runs the app in the background using `nohup`
- ✅ Logs all output to `app.log` file
- ✅ Checks if app is already running
- ✅ Automatically installs dependencies if needed
- ✅ Configurable port (default: 3000)
- ✅ Colorful status output
- ✅ Process ID tracking

**Usage:**
```bash
./start.sh
```

**Environment Variables:**
- `PORT` - Set custom port (default: 3000)

### `stop.sh` - Stop the Application
Safely stops the running Next.js application and cleans up.

**Features:**
- ✅ Graceful shutdown with TERM signal
- ✅ Force kill if graceful shutdown fails
- ✅ Cleans up PID file
- ✅ Handles stale PID files
- ✅ Can detect processes by port if PID file is missing
- ✅ Interactive confirmation for port-based process detection

**Usage:**
```bash
./stop.sh
```

### `status.sh` - Check Application Status
Shows the current status of the application.

**Features:**
- ✅ Shows if app is running or stopped
- ✅ Displays process details (PID, uptime, CPU, memory)
- ✅ Checks if port is listening
- ✅ Shows recent log entries
- ✅ Provides helpful command suggestions

**Usage:**
```bash
./status.sh
```

## Quick Start

1. **Start the application:**
   ```bash
   ./start.sh
   ```

2. **Check status:**
   ```bash
   ./status.sh
   ```

3. **Monitor logs in real-time:**
   ```bash
   tail -f app.log
   ```

4. **Stop the application:**
   ```bash
   ./stop.sh
   ```

## Files Created

The scripts create and manage these files:

- `app.pid` - Contains the process ID of the running application
- `app.log` - Contains all application logs and output
- `node_modules/` - Dependencies (created automatically if missing)

## Troubleshooting

### App won't start
- Check if `pnpm` is installed: `which pnpm`
- Check the log file: `cat app.log`
- Ensure port 3000 is not in use: `lsof -i:3000`

### App won't stop
- Check if process is running: `./status.sh`
- Force kill by port: `lsof -ti:3000 | xargs kill -KILL`
- Remove stale PID file: `rm app.pid`

### Permission denied
- Make scripts executable: `chmod +x *.sh`

## Environment Configuration

You can customize the behavior by setting environment variables:

```bash
# Set custom port
PORT=3001 ./start.sh

# Check status with custom port
PORT=3001 ./status.sh
```

## Integration with Development Workflow

These scripts are designed to work seamlessly with your development workflow:

1. **Development:** Use `./start.sh` to run the app in background
2. **Monitoring:** Use `tail -f app.log` to watch logs
3. **Testing:** Use `./status.sh` to verify app is running
4. **Cleanup:** Use `./stop.sh` when done developing

The scripts handle all the complexity of process management, logging, and cleanup so you can focus on development. 