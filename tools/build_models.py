"""The 3D models of Planet Restoration.  Blender -b --factory-startup -P tools/build_models.py"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE + '/../addons/bt_engine/tools')
from models_common import *

bit(); cloud(); pine(); slab(); flower('flowers')
m = tree('oak', leaf=('#2f7d33', '#7fc04c'), wide=1.15)
m = Model('moss')
for x, z, r in ((0, 0, .34), (.34, .1, .24), (-.3, .12, .26), (.05, .33, .2), (-.05, -.28, .22)): m.ball((r, r * .55, r), (x, .03, z), ('#4f9e2f', '#b4e062'), lumps=.12, seed=int(r * 90))
for i in range(5): m.cyl(.012, .22, (.3 * math.cos(i * 2.4), .1, .25 * math.sin(i * 2.4)), '#c98f4a', n=4, bevel=0); m.ball(.035, (.3 * math.cos(i * 2.4), .33, .25 * math.sin(i * 2.4)), '#e0a050', n=1)
m = Model('fern')
for i in range(9):
    a = i * 2.4; q = lambda d, y: (math.cos(a) * d, y, math.sin(a) * d); s = .8 + .2 * (i % 3)
    m.tube([q(0, .02), q(.14 * s, .4 * s), q(.36 * s, .62 * s), q(.62 * s, .5 * s)], [.02, .09, .07, .008], ('#2c7a35', '#7ed05a'), n=5, joint=sway(1.3))
m = Model('bee', ground=False)
m.ball((.26, .25, .36), (0, 0, 0), '#ffc52e'); [m.ring(.235 - .05 * abs(k), .035, (0, 0, k * .15 - .03), '#3a2a1a', n=18, m=6) for k in (-1, 0, 1)]
m.ball(.2, (0, .03, .36), '#4a3520'); m.eyes(.1, .07, .52, .05, white=True); m.cyl(.05, .14, (0, 0, -.35), '#3a2a1a', top=.003, n=6, r=(-90, 0, 0))
for k in (-1, 1): m.ball((.3, .02, .16), (.34 * k, .24, 0), '#dff4ff', r=(0, 0, 14 * k), joint=wing(k * 1.2, .08 * k, .2), mat=SHINY); m.tube([(.06 * k, .18, .46), (.12 * k, .34, .55)], .015, '#3a2a1a', n=5)
m = Model('frog')
m.blob([((0, .3, 0), (.34, .24, .4), '#4caf3c'), ((0, .2, .1), (.28, .15, .32), '#e6f0b0'), ((.17, .5, .2), (.11, .12, .11), '#4caf3c'), ((-.17, .5, .2), (.11, .12, .11), '#4caf3c'), ((.34, .2, -.16), (.15, .16, .25), '#3f9a33'), ((-.34, .2, -.16), (.15, .16, .25), '#3f9a33')], edge=.3)
m.eyes(.17, .53, .3, .06, white=True); [m.ball((.13, .04, .16), (x, .04, z), '#3f9a33') for x, z in ((.25, .3), (-.25, .3), (.42, .05), (-.42, .05))]
m = Model('turtle')
m.ball((.46, .36, .54), (0, .16, 0), ('#3f7a3a', '#8fae48'), cut=0.0); m.cyl(.5, .09, (0, .1, 0), '#c9b070', n=18, sz=1.15)
for i in range(6): a = i * math.pi / 3; m.ball((.15, .05, .15), (.28 * math.cos(a), .38, .32 * math.sin(a)), '#5f9142', r=(38 * math.sin(a), 0, -38 * math.cos(a)))
m.ball((.17, .06, .17), (0, .5, 0), '#5f9142'); m.blob([((0, .24, .62), (.13, .11, .2), '#8cc25a'), ((0, .31, .8), (.17, .15, .18), '#8cc25a')]); m.eyes(.1, .35, .93, .035)
for k in (-1, 1):
    m.ball((.3, .05, .15), (.58 * k, .1, .32), '#7ab04e', r=(0, 30 * k, 0), joint=wing(k * .5, .3 * k, .1)); m.ball((.18, .05, .11), (.46 * k, .1, -.44), '#7ab04e', r=(0, -35 * k, 0))
m = Model('parrot', ground=False)
m.blob([((0, 0, 0), (.2, .24, .36), '#e0342c'), ((0, .2, .3), (.18, .18, .19), '#e0342c'), ((0, -.08, .05), (.15, .15, .26), '#f4b030')], edge=.3); m.eyes(.13, .26, .4, .04, white=True)
m.ball((.07, .1, .11), (0, .18, .5), '#fff0d0'); m.cyl(.06, .12, (0, .12, .52), '#2a2a2a', top=.01, n=8, r=(150, 0, 0))
for k in (-1, 1): m.ball((.4, .03, .19), (.46 * k, .08, -.02), ('#2468c8', '#2e9ae0'), joint=wing(k * 1.3, .1 * k, .08)); m.ball((.2, .035, .15), (.26 * k, .085, .02), '#f4c030', joint=wing(k * 1.3, .1 * k, .08))
for k in (-1, 0, 1): m.ball((.05, .02, .34), (.06 * k, -.04, -.58), ('#2468c8', '#e0342c')[k == 0], r=(8, 10 * k, 0))
m, hy, hz = quad('deer', '#c67f42', '#f0d4a8', long=.86, tall=.86, fat=.22, legs=.05, head=.19, neck=.36, dark='#7a4a28')
for k in (-1, 1):
    m.ball((.16, .05, .08), (.24 * k, hy + .09, hz - .05), '#c67f42', r=(0, 0, 24 * k)); m.tube([(.08 * k, hy + .15, hz - .04), (.18 * k, hy + .38, hz - .1), (.14 * k, hy + .6, hz)], [.035, .03, .012], '#8a6844'); m.tube([(.17 * k, hy + .36, hz - .09), (.32 * k, hy + .5, hz - .02)], [.026, .01], '#8a6844')
m.ball(.045, (0, hy - .03, hz + .3), '#2a1a14'); m.ball((.07, .1, .06), (0, .96, -.46), '#ffffff')
for i in range(8): m.ball((.035, .03, .035), ((-1) ** i * .15, 1.0 + .03 * (i % 3), -.34 + .08 * i), '#fff0d8', n=1)
m, hy, hz = quad('elephant', '#8f9db2', '#a9b5c6', long=1.1, tall=.82, fat=.44, legs=.14, head=.33, neck=.2, muzzle=.05)
m.tube([(0, hy - .05, hz + .25), (0, hy - .25, hz + .46), (0, hy - .56, hz + .46), (0, hy - .66, hz + .62)], [.13, .11, .085, .065], '#8f9db2', joint=tail(.3, 0, hz + .2))
for k in (-1, 1): m.ball((.3, .34, .05), (.44 * k, hy + .02, hz - .1), '#8f9db2', r=(0, 24 * k, 0)); m.ball((.22, .25, .03), (.45 * k, hy + .02, hz - .05), '#e0a8b0', r=(0, 24 * k, 0)); m.cyl(.045, .24, (.14 * k, hy - .2, hz + .26), '#fff8e8', top=.012, n=8, r=(70, 0, 0))
m.tube([(0, .95, -.64), (0, .6, -.72)], [.035, .02], '#8f9db2', joint=tail(.5, 0, -.6))
m = Model('whale')
m.blob([((0, .3, .1), (.46, .38, .68), '#2f6fc0'), ((0, .3, -.5), (.26, .24, .48), '#2f6fc0'), ((0, .18, .2), (.4, .26, .58), '#e8f2fa'), ((0, .5, -.95), (.11, .13, .22), '#2f6fc0')], voxel=.06, edge=.25)
m.eyes(.37, .33, .5, .05)
for k in (-1, 1): m.ball((.32, .05, .15), (.24 * k, .64, -1.1), '#2f6fc0', r=(0, 28 * k, 20 * k), joint=wing(k * .4, 0, .6)); m.ball((.3, .05, .15), (.5 * k, .14, .2), '#2660a8', r=(0, 30 * k, -24 * k), joint=wing(k * .4, .3 * k, .2))

# ---- helpers ----
m = Model('tower'); m.cyl(.36, .12, (0, 0, 0), '#e8eef0', n=18); m.cyl(.26, 1.0, (0, .1, 0), '#f4f8f8', top=.2, n=18); m.cyl(.3, .07, (0, .42, 0), '#3aa868', n=18); m.cyl(.27, .07, (0, .78, 0), '#3aa868', n=18)
m.ball(.24, (0, 1.16, 0), '#a8f0ff', mat=WINDOW); m.ring(.3, .035, (0, 1.16, 0), '#3aa868', r=(90, 0, 0))
for i in range(3): a = i * 120; m.box((.42, .03, .13), (math.cos(math.radians(a)) * .25, 1.48, -math.sin(math.radians(a)) * .25), '#ffffff', r=(0, a, 0), joint=rotor(speed=1.6))
m.cyl(.05, .14, (0, 1.4, 0), '#3aa868', n=10)
for i in range(4): a = i * math.pi / 2; m.ball((.1, .13, .1), (.29 * math.cos(a), .55, .29 * math.sin(a)), '#6abf4b', lumps=.15)
m = Model('comet'); m.cyl(.42, .12, (0, 0, 0), '#56657a', n=18); m.ring(.5, .09, (0, .78, 0), '#d8a63c', r=(90, 0, 0), mat=METAL, n=28); m.ring(.5, .05, (0, .69, 0), '#56657a', r=(90, 0, 0), n=28)
m.ball((.34, .34, .3), (0, .78, 0), ('#58b8f0', '#e8fbff'), lumps=.35, seed=8, mat=SHINY, joint=turnz(0, .78, .6))
for k in (-1, 1): m.box((.12, .36, .2), (.36 * k, .08, 0), '#56657a', r=(0, 0, -24 * k))
m = Model('worms'); m.box((.9, .34, .62), (0, 0, 0), '#a8683a', bevel=.04); m.box((.78, .1, .5), (0, .29, 0), '#5a3a24', bevel=.03); [m.box((.96, .07, .68), (0, y, 0), '#c98a50', bevel=.02) for y in (.06, .25)]
for x, z in ((-.24, .1), (.2, -.08), (.02, .12)): m.tube([(x, .32, z), (x, .5, z + .02), (x + .08, .6, z + .05), (x + .16, .52, z + .08)], [.055, .05, .05, .04], '#f08a8a', joint=sway(3, .3))
m.ball((.1, .14, .03), (-.05, .52, -.14), '#6abf4b', joint=sway(2, .3)); m.ball((.1, .14, .03), (.3, .5, .14), '#7ed05a', joint=sway(2, .3))
m = Model('drone', ground=False); m.ball((.26, .2, .26), (0, 0, 0), '#f4f8f8', mat=SHINY); m.ball((.19, .12, .1), (0, .01, .2), '#23344a', mat=SHINY); m.eyes(.075, .02, .3, .03, color='#7ff0ff'); m.cyl(.13, .14, (0, -.28, 0), '#3aa868', top=.17, n=12)
for x in (-1, 1):
    for z in (-1, 1): m.tube([(.14 * x, .06, .14 * z), (.4 * x, .14, .4 * z)], .03, '#56657a', n=6); m.cyl(.04, .1, (.4 * x, .12, .4 * z), '#56657a', n=8); m.box((.46, .015, .06), (.4 * x, .22, .4 * z), '#f0c040', bevel=.005, joint=rotor(.4 * x, .4 * z, 9))
m = Model('rain', ground=False, ao=.6); m.blob([((0, 0, 0), (.5, .28, .34), '#dfe9f4'), ((.4, -.05, .04), (.32, .2, .25), '#c8d8ea'), ((-.4, -.04, 0), (.33, .21, .26), '#c8d8ea'), ((.1, .17, 0), (.32, .28, .28), '#ffffff')], voxel=.06); m.eyes(.13, .02, .34, .045)
m = Model('drop', ground=False, ao=0); m.lathe([(0, .5), (.1, .18), (.14, 0), (.1, -.11), (0, -.15)], (0, 0, 0), '#5fc4ff', n=8, mat=SHINY)
m = Model('greenhouse'); m.cyl(.56, .14, (0, 0, 0), '#e8e2d4', n=24); m.ball((.5, .5, .5), (0, .12, 0), ('#8fe0c8', '#d4fbf0'), cut=0.0, mat=WINDOW, n=3)
for i in range(4): m.ring(.505, .025, (0, .12, 0), '#ffffff', r=(0, i * 45, 0), n=20, m=5, arc=180)
m.ring(.5, .03, (0, .15, 0), '#ffffff', r=(90, 0, 0)); m.box((.26, .34, .16), (0, .1, .47), '#3aa868', bevel=.05); m.box((.16, .24, .05), (0, .12, .55), '#f6fff8', bevel=.03)
for a in (.7, 2.5, 4, 5.6): m.ball((.12, .1, .12), (.6 * math.cos(a), .08, .6 * math.sin(a)), '#5cb84a', lumps=.15)
m = Model('waves'); m.cyl(.42, .16, (0, .02, 0), '#f0c040', n=20); m.cyl(.3, .12, (0, .16, 0), '#f4f8f8', n=18); m.cyl(.05, .5, (0, .2, 0), '#56657a', n=8)
for i in range(3): a = i * 2 * math.pi / 3; m.ball((.05, .2, .025), (-.2 * math.sin(a), .7 + .2 * math.cos(a), .08), '#ffffff', r=(0, 0, math.degrees(a)), joint=turnz(0, .7, 2.6))
m.ball(.06, (0, .7, .08), '#e0503c'); [m.ball((.2, .09, .12), (.5 * k, .05, 0), '#3fa9e8', r=(0, 90, 0)) for k in (-1, 1)]
m = Model('hive'); m.cyl(.06, .3, (.26, 0, .1), '#8a5c36', n=8); m.cyl(.06, .3, (-.26, 0, .1), '#8a5c36', n=8); m.cyl(.06, .3, (0, 0, -.26), '#8a5c36', n=8)
m.lathe([(0, .26), (.34, .28), (.42, .42), (.4, .5), (.43, .58), (.37, .68), (.38, .76), (.28, .86), (.27, .93), (.1, 1.04), (0, 1.05)], (0, 0, 0), ('#d88a1e', '#ffd060'), n=18); m.ball((.11, .13, .05), (0, .46, .4), '#4a2c12')
m.ball((.16, .1, .04), (.12, .95, .25), '#ffe9a0', r=(-50, 0, 0), mat=SHINY)
m = Model('satellite', ground=False, ao=.7); m.box((.26, .36, .26), (0, -.18, 0), '#e8d28a', bevel=.04, mat=METAL); m.cyl(.03, .3, (0, .18, 0), '#c8d0d8', n=6); m.ball((.2, .1, .2), (0, .38, 0), '#f4f8f8', cut=-.1)
for k in (-1, 1): m.box((.56, .3, .03), (.5 * k, -.15, 0), '#2c62b8', bevel=.01, mat=SHINY); m.box((.14, .04, .04), (.18 * k, -.02, 0), '#c8d0d8', bevel=.01); [m.box((.012, .3, .036), (.5 * k + x, -.15, 0), '#bcd4f0', bevel=0) for x in (-.14, 0, .14)]
m = Model('rocket'); m.lathe([(0, 1.5), (.1, 1.36), (.2, 1.1), (.24, .75), (.2, .35), (.14, .24), (0, .24)], (0, 0, 0), '#f6f9fb', n=18); m.lathe([(0, 1.51), (.105, 1.36), (.203, 1.1), (0, 1.09)], (0, .005, 0), '#e0503c', n=18); m.ball((.09, .09, .05), (0, .88, .21), '#8fe6ff', mat=WINDOW); m.ring(.1, .025, (0, .88, .22), '#56657a', n=16, m=6)
for i in range(3): a = i * 120; m.box((.05, .4, .26), (.24 * math.sin(math.radians(a)), .06, .24 * math.cos(math.radians(a))), '#e0503c', r=(0, a, 0), taper=.5)
m = Model('flame', ground=False, ao=0); m.lathe([(0, 0), (.15, -.1), (.12, -.3), (0, -.75)], (0, 0, 0), ('#ff7a1a', '#ffe680'), n=10, mat=GLOW)
m = Model('dust', ground=False, ao=.7); m.ball(.3, (0, 0, 0), '#ffffff', lumps=.3, seed=5)
# ---- the two who look after the planet ----
def seedling(m): m.cyl(.08, .11, (.42, .5, .24), '#c8643c', top=.1, n=12, joint=HAND); m.ball((.12, .13, .12), (.42, .72, .24), '#6abf4b', n=2, joint=HAND)
def can(m): m.cyl(.1, .18, (.42, .3, .2), '#4a9ad8', n=12, joint=HAND); m.tube([(.42, .38, .28), (.42, .5, .44)], .02, '#4a9ad8', n=6, joint=HAND)
human('gardener', '#8a5432', '#1c1210', '#f0a030', '#eef2f4', 'curly', hold=seedling); human('ranger', '#f0c8a4', '#a84a20', '#4aa8e8', '#eef2f4', 'tail', hat='cap', hatc='#ffffff', hold=can)
save(HERE + '/../assets/models.bin')
