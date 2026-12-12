# Crossroad Crown
Static board game deployed with GitHub Pages.

## Supabase setup
1. Create a Supabase project.
2. Run supabase-schema.sql in SQL Editor.
3. In the game, open 친구 연결 and enter Project URL and anon/publishable key.
4. Start a game with one or more seats set to 온라인 친구.
5. Host creates a room and shares the 5-character invite code.
6. Guests open the same game URL and join with the code.

Never use the Supabase service_role key in browser code.

## Security warning
The included SQL policies allow anonymous reads, inserts and updates for a no-login prototype. This is not hardened for public production. Add authentication, room membership, host authorization and server-side command validation before public release.
