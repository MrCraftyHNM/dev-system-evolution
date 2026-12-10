breed [ integrations integration ]
breed [ hubs hub ]

integrations-own [ stage lane wait-time ]

globals [
  shipped
  money
  maturity
  flow-1
  flow-2
  flow-3
]

to setup
  clear-all
  set shipped 0
  set money 0
  set maturity "scaffolding"
  set flow-1 0
  set flow-2 0
  set flow-3 0
  setup-zones
  setup-hubs
  reset-ticks
end

to setup-zones
  ask patches with [ pxcor < -12 ] [ set pcolor 105 ]
  ask patches with [ pxcor >= -12 and pxcor < 0 ] [ set pcolor 55 ]
  ask patches with [ pxcor >= 0 and pxcor < 13 ] [ set pcolor 45 ]
  ask patches with [ pxcor >= 13 ] [ set pcolor 15 ]
  ask patch -19 16 [ set plabel "AI SHELL" set plabel-color 9.9 ]
  ask patch -6 16 [ set plabel "DEV SERVER" set plabel-color 9.9 ]
  ask patch 6 16 [ set plabel "MASTER" set plabel-color 9.9 ]
  ask patch 19 16 [ set plabel "SUB ENV" set plabel-color 9.9 ]
end

to setup-hubs
  create-hubs 1 [ setxy -19 0 set hidden? true ]
  create-hubs 1 [ setxy -6 0 set hidden? true ]
  create-hubs 1 [ setxy 6 0 set hidden? true ]
  create-hubs 1 [ setxy 19 0 set hidden? true ]
  ask hub 0 [ create-link-with hub 1 ]
  ask hub 1 [ create-link-with hub 2 ]
  ask hub 2 [ create-link-with hub 3 ]
  ask links [ set thickness 0.3 set color 9.9 ]
end

to go
  spawn-integrations
  ask integrations [ move-integration ]
  update-paths
  update-maturity
  tick
end

to spawn-integrations
  if random-float 1 < release-rate / 10 [
    create-integrations 1 [
      set shape "default"
      set color 9.9
      set size 1.5
      set lane random 10 - 5
      set stage 0
      set wait-time 0
      setxy -19 + random 5 - 2 lane
    ]
  ]
end

to move-integration
  ifelse stage = 0 [
    facexy -6 lane
    fd 0.7
    if distancexy -6 lane < 1 [
      set stage 1
      set flow-1 flow-1 + 1
    ]
  ] [ ifelse stage = 1 [
    facexy 6 lane
    fd 0.7
    if distancexy 6 lane < 1 [
      set stage 2
      set flow-2 flow-2 + 1
      set wait-time 0
    ]
  ] [ ifelse stage = 2 [
    ifelse wait-time < gate-strictness [
      set wait-time wait-time + 1
      rt random 90 - 45
      fd 0.2
    ] [
      facexy 19 lane
      fd 0.7
      if distancexy 19 lane < 1 [
        set stage 3
        set flow-3 flow-3 + 1
      ]
    ]
  ] [
    facexy 24 lane
    fd 0.7
    if pxcor >= 24 [ ship ]
  ] ] ]
end

to ship
  set shipped shipped + 1
  set money money + value-per-integration
  die
end

to update-paths
  set flow-1 flow-1 * 0.99
  set flow-2 flow-2 * 0.99
  set flow-3 flow-3 * 0.99
  ask link 0 1 [ set thickness min list 3 (0.3 + flow-1 * 0.08) ]
  ask link 1 2 [ set thickness min list 3 (0.3 + flow-2 * 0.08) ]
  ask link 2 3 [ set thickness min list 3 (0.3 + flow-3 * 0.08) ]
  ask links [
    ifelse maturity = "finished" [ set color 55 ] [ set color 9.9 ]
  ]
end

to update-maturity
  ifelse shipped < 10 [ set maturity "scaffolding" ]
  [ ifelse shipped < 30 [ set maturity "wiring" ]
    [ ifelse shipped < 60 [ set maturity "gated" ]
      [ set maturity "finished" ] ] ]
end
@#$#@#$#@
GRAPHICS-WINDOW
230
10
620
452
-1
-1
12.0
1
10
1
1
1
0
1
1
1
-25
25
-18
18
0
0
1
ticks
30.0

BUTTON
10
10
110
43
NIL
setup
NIL
1
T
OBSERVER
NIL
X
NIL
NIL
1

BUTTON
120
10
200
43
go
go
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

SLIDER
10
53
210
86
release-rate
release-rate
0
10
3.0
1
1
NIL
HORIZONTAL

SLIDER
10
96
210
129
gate-strictness
gate-strictness
0
20
5.0
1
1
ticks
HORIZONTAL

SLIDER
10
139
210
172
value-per-integration
value-per-integration
0
50
10.0
5
1
$
HORIZONTAL

MONITOR
10
190
210
235
system stage
maturity
0
1
11

MONITOR
10
243
210
288
integrations shipped
shipped
0
1
11

MONITOR
10
296
210
341
in flight
count integrations
0
1
11

MONITOR
10
349
210
394
money earned
word "$" money
0
1
11

PLOT
230
472
850
632
Throughput
ticks
shipped
0.0
100.0
0.0
100.0
true
true
"" ""
PENS
"shipped" 1.0 0 -16776961 true "" "plot shipped"
"in flight" 1.0 0 -2674135 true "" "plot count integrations"
@#$#@#$#@
## WHAT IS IT?

A simple animation of a development system on one local machine growing into a finished system. Four environments sit left to right: the AI shell, the dev server, the master env, and a sub env. Little white dots are pipeline integrations. Each one is born in the AI shell, travels to the dev server, waits at the master env while it is tested (the gate), moves into the sub env, and ships out the right edge. Every shipped integration earns money.

## HOW IT WORKS

New integrations arrive often, because in the real world pipeline integrations are released often. The lines between environments are paths: the more integrations flow across a path, the thicker it gets. The system itself evolves as integrations ship: scaffolding (under 10 shipped), wiring (under 30), gated (under 60), finished (60+). When it reaches finished, the paths turn green.

## HOW TO USE IT

Press setup, then go. Watch the dots flow and the paths thicken.
- release-rate: how often new integrations arrive. Turn it up and watch the master env jam.
- gate-strictness: how many ticks an integration waits at the master env for testing. Turn it up and the queue at the master grows; turn it to 0 and everything flies through untested.
- value-per-integration: dollars earned per shipped integration. The money monitor is the point: a system that can swallow frequent releases without jamming is a system that keeps earning.
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
