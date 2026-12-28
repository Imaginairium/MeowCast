# MeowCast on your phone

Watch MeowCast from any phone or browser while it fishes on your PC, and get an alert when something needs you. It runs on your own server, there is no account, and only devices you pair can see anything. Phones can watch, but they can't control your PC.

You need a MeowCast version whose **Options** page has a **Phone** button. That's 12.25 or newer. In the 12.26 beta, it's called **Phone & browser**.

## 1. Start the server

In Dockge, press **Compose**, name the stack `meowcast`, paste this in, and press **Deploy**:

```yaml
services:
  meowcast:
    image: ghcr.io/imaginairium/meowcast-phone:latest
    container_name: meowcast-phone
    restart: unless-stopped
    ports:
      - "8420:8420"
    volumes:
      - data:/data
    environment:
      # The https address that phones open, if you have one, such as https://meowcast.example.com
      MEOWCAST_ADDRESS: ""
    read_only: true
    cap_drop:
      - ALL
    security_opt:
      - no-new-privileges:true

volumes:
  data:
```

The log then shows your **pairing key**. Keep it to yourself: anyone who has the key and can reach the server can watch.

Without Dockge, save it as `compose.yaml`, run `docker compose up -d`, and read the key with `docker logs meowcast-phone`.

## 2. Pair your PC

In MeowCast, open **Options**, then **Phone**. Type the server's address, such as `192.168.1.20:8420`, and the pairing key.

## 3. Pair your phone

On the same page in MeowCast, press **Show the code** and scan it with your phone's camera. The code works once, for ten minutes. You can also open the server's address on the phone and type the pairing key.

## Alerts, and watching away from home

At home, the page works right away. Alerts need an **https** address, because phones refuse them otherwise. Pick one way:

- **Tailscale.** Install it on the server and on your phone, then run `tailscale serve --bg 8420` on the server. It shows an https address that only your own devices can open. The first time, it may give you a link to turn on https.
- **A reverse proxy you already have**, such as Caddy, Nginx Proxy Manager or Traefik. Point a name with https at port 8420.

Put the https address after `MEOWCAST_ADDRESS` in Dockge, inside the quotes, and deploy again. Codes then open that address. Pair the phone again from there, because a phone is paired with one address.

Then open **Alerts** on the phone and turn them on.

**On an iPhone or iPad**, first open the page in Safari, press **Share**, then **Add to Home Screen**, and open it from there. Alerts only work in that version.

## Good to know

- **Find a catch:** the **Catches** page has a search and filters, and swiping a photo opens the next one.
- **Update:** press **Update** in Dockge. Pairings and photos are kept.
- **Lost a phone?** Remove it on the **Alerts** page of another paired phone, then make a new pairing key under **Pair another phone**.
- **Removing it all:** delete the stack and its `data` volume.

Made by R for C with love.
