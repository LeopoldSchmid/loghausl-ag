# Testing Speech Feature on Mobile

## The Problem

Web Speech API requires **HTTPS** for security reasons. Your current setup (`http://0.0.0.0:3000`) won't work on mobile devices.

## Quick Solutions

### Option 1: Use ngrok (Easiest for Testing)

1. **Install ngrok**:
   ```bash
   # Download from https://ngrok.com/download
   # Or via snap:
   sudo snap install ngrok
   ```

2. **Start ngrok tunnel**:
   ```bash
   ngrok http 3000
   ```

3. **Use the HTTPS URL** on your phone:
   ```
   https://abc123.ngrok.io
   ```

4. **Done!** Speech recognition will work now.

### Option 2: Local HTTPS with mkcert (Better for Development)

1. **Install mkcert**:
   ```bash
   sudo apt install libnss3-tools
   wget https://github.com/FiloSottile/mkcert/releases/download/v1.4.4/mkcert-v1.4.4-linux-amd64
   chmod +x mkcert-v1.4.4-linux-amd64
   sudo mv mkcert-v1.4.4-linux-amd64 /usr/local/bin/mkcert
   ```

2. **Create local CA**:
   ```bash
   mkcert -install
   ```

3. **Generate certificates**:
   ```bash
   cd ~/projects/TripHausl
   mkcert localhost 192.168.1.* 0.0.0.0
   ```

4. **Configure Puma** (create `config/puma.rb` if not exists):
   ```ruby
   ssl_bind '0.0.0.0', '3001', {
     key: 'localhost+2-key.pem',
     cert: 'localhost+2.pem'
   }
   ```

5. **Restart Rails**:
   ```bash
   bundle exec rails s -b 0.0.0.0
   ```

6. **Access via HTTPS**:
   ```
   https://192.168.1.X:3001
   ```

### Option 3: Test on Desktop First

Speech recognition works on desktop Chrome/Edge without HTTPS on `localhost`:

1. Open `http://localhost:3000` in Chrome
2. Navigate to a workout log
3. Click "Start Recording"
4. Grant microphone permission
5. Test the feature

## Browser Support

| Browser | Desktop | Mobile | Notes |
|---------|---------|--------|-------|
| Chrome | ✅ | ✅ (HTTPS only) | Best support |
| Edge | ✅ | ✅ (HTTPS only) | Same as Chrome |
| Safari | ✅ | ✅ (HTTPS only) | iOS 14.5+ |
| Firefox | ❌ | ❌ | Not supported |

## Recommended: ngrok for Quick Testing

For quick mobile testing, **ngrok is the easiest**:

```bash
# Terminal 1: Rails server
bundle exec rails s -b 0.0.0.0

# Terminal 2: ngrok tunnel
ngrok http 3000
```

Then use the `https://` URL from ngrok on your phone!

## Troubleshooting

**"Microphone blocked"**
- Check browser permissions
- Make sure you're on HTTPS
- Try incognito/private mode

**"Speech recognition not supported"**
- Use Chrome or Safari
- Update browser to latest version

**"Nothing happens when I click record"**
- Check browser console for errors
- Verify microphone is connected
- Grant microphone permission when prompted

## Future: Production Deployment

For production, you'll need:
- SSL certificate (Let's Encrypt is free)
- HTTPS configured on your server
- Or use a platform like Heroku/Render (HTTPS by default)
