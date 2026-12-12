# Crossroad Crown online setup

## Supabase project values needed
Create a Supabase project, then provide the **Project URL** and **anon/public key** (never the service_role/secret key).

1. In Supabase Authentication > Providers, enable **Anonymous Sign-Ins**.
2. In SQL Editor, run `supabase/schema.sql`.
3. In Database > Replication / Realtime, enable Realtime for `public.cc_rooms` if using Postgres Changes. The client can also use Broadcast/Presence channels.
4. Put the project URL and anon key into the game's online configuration.

## Multiplayer model
- The room code is six characters.
- One host owns the canonical game state and persists each turn/action to `cc_rooms.game_state`.
- Other players subscribe to room updates and submit commands; the host validates the active seat and applies commands.
- AI seats are executed by the host only, preventing duplicate bot turns.
- Reconnect loads the persisted snapshot and rejoins the room channel.

## Security
- Never put a Supabase service_role key in browser code.
- This starter schema restricts room creation and canonical updates to the authenticated host.
- Before public launch, add rate limits, room expiry/cleanup, host handoff, and server-side command validation (Edge Function or database RPC) to prevent a modified browser from forging moves.
