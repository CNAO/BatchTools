#!/bin/bash

# the script uses sshpass
# sshpass can be installed on Ubuntu with:
# $ sudo apt update
# $ sudo apt install sshpass

ExeFolder="${PWD}"
# myMachines=(
# )
myMachines=( `condor_status -af Machine` )
myDomain=
makeCommand="
cd ${ExeFolder}
export FLUPRO=/usr/local/FLUKA/EU/2025.1.4
export FLUKA=${FLUPRO}
export FLUFOR=gfortran
#
make clean
make source_SOBP
make exe
ls -ltrh --color=auto
"

# prompt for the password securely and store it in SSHPASS
read -s -p "Enter the ssh password for all machines: " SSHPASS
echo "" # just to add a newline after the invisible input
export SSHPASS

# keep track of IP address, to see if the current machine should be skipped or not
localCompile=false

echo "preparing FLUKA exe(s)..."
for myMachine in ${myMachines[@]} ; do
    echo "...machine: ${myMachine};"
    echo "...user: ${USER};"
    echo "...path: ${ExeFolder};"
    if [ "${myMachine}" == "${HOSTNAME}" ] ; then
        echo "...skipping this machine for local compilation (later)..."
        localCompile=true
    else
        echo "   ...preparing folder (including cleaning existing files away)..."
        sshpass -e ssh -o StrictHostKeyChecking=no ${USER}@${myMachine}.${myDomain} "rm -rf ${ExeFolder}; mkdir -p ${ExeFolder}"
        echo "   ...scp-ing source files..."
        sshpass -e scp -r -o StrictHostKeyChecking=no ${ExeFolder}/* ${USER}@${myMachine}.${myDomain}:${ExeFolder}
        echo "   ...actually compiling..."
        sshpass -e ssh -t -o StrictHostKeyChecking=no ${USER}@${myMachine}.${myDomain} "${makeCommand}"
    fi
done

if ${localCompile} ; then
    echo "...local compilation:"
    eval "${makeCommand}"
else
    echo "NO local compilation."
fi

echo "...done."
