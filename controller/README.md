# Controller check: the NORVI controller itself

energikalkyl's result assumes a battery that does exactly what the day-ahead
plan says. The results page has a check, "Klarar ett riktigt styrsystem det
här?", that runs the NORVI energy controller (ESP32, Deye inverter, go-e
charger) through the recommended battery's period instead: the firmware's own
controller and Deye driver, minute by minute, in a simulated house, inverter,
charger and meter. See `controller_check.py`.

## What is here

| Path | What |
|---|---|
| `bin/controller_check-linux-x86_64` | the compiled check: NORVI firmware + the simulator's period runner. Their source is private and must not be committed here |
| `check_main.cpp` | reads the calculator's hourly values on stdin, sets the installation, runs, prints JSON |
| `VERSION` | the firmware and simulator commits the program is built from |

Battery, fuse, EV energy, solar kWp and grid fees are set per run. The program
runs as a separate process because the firmware sets the process time zone to
Europe/Stockholm. It is statically linked and needs nothing installed. On other
machines than 64-bit Intel/AMD Linux the app shows that the check is not
available, unless `ENERGIKALKYL_CONTROLLER_CHECK` points to a build for it.

## Updating from the firmware (needs access to the private repositories)

```bash
bash controller/sync.sh ../norvi-energy-controller ../energy-scheduler-sim
python3 -m pytest -q -k "Controller or EnergyFlows"
```

The parity test (`TestControllerCheck`) fails if the firmware planner no
longer reproduces the calculator on its own inputs.
