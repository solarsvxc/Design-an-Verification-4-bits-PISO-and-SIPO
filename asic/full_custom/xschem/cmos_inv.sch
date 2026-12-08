v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 180 -200 260 -200 {lab=A}
N 260 -300 260 -100 {lab=A}
N 260 -300 280 -300 {lab=A}
N 260 -100 280 -100 {lab=A}
N 320 -270 320 -130 {lab=Y}
N 320 -200 400 -200 {lab=Y}
N 320 -350 320 -330 {lab=VPWR}
N 320 -300 350 -300 {lab=VPWR}
N 350 -350 350 -300 {lab=VPWR}
N 320 -350 350 -350 {lab=VPWR}
N 320 -70 320 -50 {lab=VGND}
N 320 -100 350 -100 {lab=VGND}
N 350 -100 350 -50 {lab=VGND}
N 320 -50 350 -50 {lab=VGND}
C {devices/ipin.sym} 180 -200 0 0 {name=p1 lab=A}
C {devices/opin.sym} 400 -200 0 0 {name=p2 lab=Y}
C {devices/iopin.sym} 320 -350 0 0 {name=p3 lab=VPWR}
C {devices/iopin.sym} 320 -50 0 0 {name=p4 lab=VGND}
C {sky130_fd_pr/pfet_01v8.sym} 300 -300 0 0 {name=M0
L=0.15
W=1.00
nf=1
mult=1
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8.sym} 300 -100 0 0 {name=M1
L=0.15
W=0.50
nf=1
mult=1
model=nfet_01v8
spiceprefix=X
}
