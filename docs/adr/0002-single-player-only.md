# Single-player only, with no co-op planned

Jug Run is single-player, and the code makes no allowance for networking or a second player. Co-op would roughly double the engineering and testing work, and survivor-style roguelites do well as solo games. Deciding this for good keeps game state, AI, and the camera free of synchronization concerns. Revisiting it later would mean a major rewrite, not an add-on.
