# Store-agnostic and DRM-free: store SDKs are optional plug-ins

Jug Run will ship on Steam, Epic, GOG, and possibly other stores, and GOG expects DRM-free builds. The game therefore runs completely with no store SDK present. Store features such as achievements and cloud saves sit behind one shared interface, with a separate plug-in for each store and a default that does nothing. Challenges remain the real progression system inside the game; store achievements only mirror them.

## Consequences

Game code must never call a store SDK (Steamworks, Epic Online Services, GOG Galaxy) directly. Ignoring this "just for Steam" is what makes later ports expensive.
