#!/bin/bash
# colors
source scripts/helpers.sh

# a2s shennanigans
export STEAM_GAMESERVER_RATE_LIMIT_200MS=25
export STEAM_GAMESERVER_PACKET_HANDLER_NO_IPC=1

# crashes dump ~1GB cores into the server dir, which counts against the panel disk limit
ulimit -c 0
find . -maxdepth 1 -type f -regextype posix-extended -regex '\./core(\.[0-9]+)?' -print -delete
# client uploads (sprays etc), clients just reupload them
find ./tf/download -type f -mtime +7 -delete 2>/dev/null
# also run by pull.sh in CI, this catches servers CI skips
[[ -f ./scripts/prunemaps.sh ]] && bash ./scripts/prunemaps.sh

steamcmd/steamcmd.sh +force_install_dir "${PWD}" +login anonymous +app_update 232250 +exit

./srcds_run "$*"

#startdate=$(date +%Y_%m_%d__%H_%M_%S)
#mkdir ./perf || echo "perf dir already exists"
#find ./perf -mmin +1440 -exec rm -v {} \;
#perf record --output ./perf/"${startdate}"_perf.data \
#    ./srcds_run "$*"; \
#perf inject --jit --input ./perf/"${startdate}"_perf.data --output ./perf/"${startdate}"_perf.jit.data; \
#perf archive ./perf/"${startdate}"_perf.jit.data;


