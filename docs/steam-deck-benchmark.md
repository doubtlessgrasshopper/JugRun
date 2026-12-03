# Steam Deck frame-rate check

Spec §7: 60 fps on Steam Deck at native 1280×800, with 40 fps as the hard floor, checked on real hardware at the end of each milestone. The scripted benchmark flight makes every check fly the same route, so the results can be compared over time.

## Running it

1. Export a **release** build with the Linux preset. Debug builds are slower and don't give a fair number.
2. Copy it to the Deck and add it to Steam as a non-Steam game.
3. In its Steam **Properties → Launch Options**, enter `-- --benchmark`.
4. Launch it in **Game Mode**. Desktop Mode adds overhead.

The benchmark takes the controls and flies two laps of the route, which takes about 5 minutes, so the Deck has time to heat up. When it finishes, the results appear on screen and the plane goes back to you.

Options (add them after `--`):

| Option | Effect |
|---|---|
| `--benchmark` | Run the benchmark at startup |
| `--benchmark-laps=N` | Number of laps (default 2) |
| `--benchmark-quit` | Close the game when it's done |

In debug builds, you can also start it with **F5**, or by clicking both sticks together on a controller.

## The route

A 6 s warm-up that isn't measured, while shaders compile. Then each lap flies:

| Segment | What it stresses |
|---|---|
| `low_level` | Just above minimum height, looking at the horizon: longest draw distance |
| `climb` | Boosted climb to 1,400 m |
| `long_dive` | Steep dive down to minimum height |
| `pull_out` | Low after the dive |
| `free_look_sweep` | Camera swinging all around |
| `boost_tight_turns` | Boosted figure-eights at full stick |
| `high_look_down` | Near the ceiling, looking down over the whole map |

## Results

Each run writes a JSON report to `~/.local/share/godot/app_userdata/JugRun/benchmarks/` on the Deck (`%APPDATA%\Godot\app_userdata\JugRun\benchmarks\` on Windows). The report includes system info, and overall and per-segment figures: average fps, 1% low, minimum, and the number of frames below 60 and below 40 fps.

Frame times are measured from wall-clock time, not the engine's smoothed delta, so hitches show up. Frames within 5% of the target don't count as misses, which allows for vsync jitter.

When you post results on the milestone's issue, include:
- the commit
- that it was a release build
- the Deck model (LCD or OLED) and SteamOS version
- the on-screen summary or the JSON report
- what the profiler showed for the worst segment, if you profiled it
