# Crossroad Crown

A landscape-first, single-page strategy board game. The game UI is vanilla HTML/CSS/JS + SVG.

## Live game
After GitHub Pages finishes deploying: https://yonglin222.github.io/crossroad-crown/

## Supabase online rooms
1. Open the game and choose **친구 연결**.
2. Enter the Supabase Project URL and the **Publishable key** (or legacy anon key). The game stores these in that browser's local storage.
3. The host chooses player count and at least one **온라인 친구** seat, then creates a room.
4. Share the 5-character invite code. Guests open the same Pages URL, enter the same Supabase URL/key and join with the code.
5. The host starts the game after the guest has joined. The host browser is authoritative for turns and AI seats; room state is saved to `cc_rooms`, and Supabase Realtime broadcasts row changes and guest commands.
6. Reconnect from **친구 연결 → 이전 방 재접속** on the same device/browser.

## Supabase setup
Run `supabase-schema.sql` in the Supabase SQL Editor. It creates `public.cc_rooms`, its RLS policies, and adds the table to `supabase_realtime`.

## Security / prototype status
This is a playable prototype, not a production-secure multiplayer service. The current anonymous RLS policies allow public room reads and updates; do not store secrets or sensitive personal data in room state. The host token is not an authorization boundary in this prototype. Before a public competitive launch, move room membership and turn validation to authenticated server-side functions, prevent arbitrary room updates, add rate limits, and protect private player data.

## Browser notes
- Use HTTPS (GitHub Pages does).
- Fullscreen and orientation locking are browser-controlled and require a user gesture on many mobile browsers.
- A host tab must remain open while the game is in progress because AI turns are executed by the host.
