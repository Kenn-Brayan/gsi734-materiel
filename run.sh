#!/bin/bash
# Lance la simulation materielle (Verilog + C++ via XSI)
set -e
source /home/ubuntu/Bureau/Vivado/2024.2/settings64.sh
cd "$(dirname "$0")"
[ -f image.txt ] || cp ../image.txt .
unset LD_LIBRARY_PATH

xelab work.top -prj top.prj -dll -s top -debug wave
g++ -I$XILINX_VIVADO/data/xsim/include -O3 -c -o xsi_loader.o xsi_loader.cpp
g++ -I$XILINX_VIVADO/data/xsim/include -O3 -c -o tb.o tb.cpp
g++ -o run_sim tb.o xsi_loader.o -ldl -lrt

LD_LIBRARY_PATH=$XILINX_VIVADO/lib/lnx64.o:$XILINX_VIVADO/lib/lnx64.o/Default \
LD_PRELOAD=/usr/lib/x86_64-linux-gnu/libstdc++.so.6 ./run_sim
echo "Fin : resultat.txt est cree"
