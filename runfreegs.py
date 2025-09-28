
# Gather data
isoflux = []
for e in lcfs_locs:
    isoflux.append((e[0], e[1], *lcfs_locs[0]))

def EASTokamak():
    # EAST Coils
    coils = [
                ("CS", freegs.machine.Solenoid(0.62866, -0.25, 0.25, 100)), # CS coils if needed
                ("PF1", freegs.machine.Coil(0.62866, 0.25132)),
                ("PF2", freegs.machine.Coil(0.62866, -0.25132)),
                ("PF3", freegs.machine.Coil(0.62866, 0.75396)),
                ("PF4", freegs.machine.Coil(0.62866, -0.75396)),
                ("PF5", freegs.machine.Coil(0.62866, 1.2566)),
                ("PF6", freegs.machine.Coil(0.62866, -1.2566)),

                ("PF7", freegs.machine.Coil(1.07217, 1.75370)),
                ("PF8", freegs.machine.Coil(1.07217, -1.75370)),
                ("PF9", freegs.machine.Coil(1.13679, 1.94092)),
                ("PF10", freegs.machine.Coil(1.13679, -1.94092)),
                ("PF11", freegs.machine.Coil(2.94558, 1.59073)),
                ("PF12", freegs.machine.Coil(2.94558, -1.59073)),
                ("PF13", freegs.machine.Coil(3.26980, 0.90419)),
                ("PF14", freegs.machine.Coil(3.26980, -0.90419)),
                ]
    
    # EAST wall coordinates
    wall = freegs.machine.Wall(
            [1.35838,1.35838,1.35838,1.3631365,1.437104,1.4372096,1.4416445,
            1.4297014,1.3916861,1.3915137,1.3792936,1.399,1.4362292,1.4591901,
            1.477906,1.5449423,1.612041,1.6350613,1.660537,1.66519,1.6955,1.7066846,
            1.7138828,1.7139953,1.73649,1.7632352,1.8019896,1.8023714,1.9397201,
            1.970626,2.074954,2.177103,2.279253,2.35,2.35,2.35,2.279253,2.177103,
            2.074954,1.972804,1.970626,1.8063,1.7733,1.7615,1.7615,1.665,1.6629,
            1.6431,1.6002,1.5448,1.4488,1.396,1.361,1.361,1.361,1.361,1.363531,
            1.35838,1.35838,1.35838,1.35838], #R

            [0,0.227,0.454,0.4557347,0.798332,0.7988207,0.8381949,0.9089077,
            1.0142577,1.014728,1.0485905,1.0394643,1.0256029,1.0209536,1.0251372,
            1.0545388,1.0839404,1.0958619,1.1139974,1.1176454,1.1418324,1.1621086,
            1.1309287,1.1304415,1.0330044,0.9698324,0.9256698,0.9253469,0.8092228,
            0.783389,0.68838,0.58904,0.4897,0.49,0,-0.49,-0.4897,-0.58904,-0.68838,
            -0.78772,-0.783389,-0.8827,-0.9234,-0.9745,-1.1,-1.1,-1.0444,-1.0186,
            -0.9786,-0.965,-0.965,-1.004,-1.004,-0.9795,-0.805,-0.755,-0.455981,
            -0.454,-0.227,0,0]
            ) #Z

    # Machine
    try:
        tokamak = freegs.machine.Machine(coils, wall=wall,R0=1.85)
    except:
        tokamak = freegs.machine.Machine(coils, wall=wall)

    return tokamak

tokamak=EASTokamak()
for i in range(len(pf_currents)):
    tokamak.coils[i+1][1].current = pf_currents[i]

# Get Eq
eq = freegs.Equilibrium(
    tokamak=tokamak,
    Rmin=1.2, Rmax=2.6,
    Zmin=-1.2, Zmax=1.2,
    nx=129, ny=129,
    # boundary=freegs.boundary.freeBoundaryHagenow,
    boundary=freegs.boundary.freeBoundary,
    current=Ip,
    )

# Get profiles
profiles = freegs.jtor.ConstrainBetapIp(
    eq,
    betap,
    Ip,
    Bt*Rc,
    Raxis=Rc,
)

# Get Constrain
constrain = freegs.control.constrain(isoflux=isoflux)

# Solve
freegs.solve(
    eq,
    profiles,
    constrain,
    show=show,
)

# Print result
tokamak.printCurrents()
print("Done!")
print("Plasma current: %e Amps" % (eq.plasmaCurrent()))
print("Plasma pressure on axis: %e Pascals" % (eq.pressure(0.0)))
print("Poloidal beta: %e" % (eq.poloidalBeta()))

# Save to G-EQDSK file
gfile = os.path.join(gfile_dir, f'freegs_g{shot}.{time}')
print(f'Writing G-file: "{gfile}" ...')
with open(gfile, "w") as fh:
    geqdsk.write(eq, fh)

