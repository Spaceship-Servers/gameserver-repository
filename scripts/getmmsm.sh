#!/bin/bash

# newest 1.12 tag on github, e.g. 1.12.0.7255. not using releases/latest, that'd jump to 2.0 / 1.13 once they go stable
latest_tag() {
    git ls-remote --tags --refs "https://github.com/alliedmodders/$1" 'refs/tags/1.12.0.*' | sed 's|.*/||' | sort -V | tail -n1
}

mm_tag=$(latest_tag metamod-source)
sm_tag=$(latest_tag sourcemod)

latestMM="mmsource-1.12.0-git${mm_tag##*.}-linux.tar.gz"
latestSM="sourcemod-1.12.0-git${sm_tag##*.}-linux.tar.gz"

mm_url="https://github.com/alliedmodders/metamod-source/releases/download/${mm_tag}/${latestMM}"
sm_url="https://github.com/alliedmodders/sourcemod/releases/download/${sm_tag}/${latestSM}"

if [[ -z ${mm_tag} ]]; then
    echo "mm url is not fine; ${mm_url}"
    exit 1
fi

if [[ -z ${sm_tag} ]]; then
    echo "sm url is not fine; ${sm_url}"
    exit 1
fi

echo ${mm_url}
echo ${sm_url}

export destfolder="mmsm_xtracted"





echo "rming tempfolder"
rm -rfv /tmp/${destfolder}
echo "mkdiring new destfolder"
mkdir /tmp/${destfolder}
echo "cding to destfolder"
cd /tmp/$destfolder

echo "Curling Metamod Source"
curl -fL "$mm_url" --output "${latestMM}" --limit-rate 4M || exit 1


echo "Curling SourceMod"
curl -fL "$sm_url" --output "${latestSM}" --limit-rate 4M || exit 1

echo "Untarring Metamod Source"
tar xfv "${latestMM}" # -C "$destfolder"
echo "Untarring Metamod Source"
tar xfv "${latestSM}" # -C "$destfolder"

echo "rming tgz"
rm -fv -- "${latestMM}" "${latestSM}"


echo "rming junk"
rm ./cfg                                    -rfv
rm ./addons/sourcemod/plugins               -rfv
rm ./addons/sourcemod/scripting             -rfv
rm ./addons/sourcemod/configs               -rfv
# this gets linux64 folder too lmao
# find . -name "*x64*"            -exec rm {} -rfv    \;
find . -name "*blade.so"        -exec rm {} -fv     \;
find . -name "*bms.so"          -exec rm {} -fv     \;
find . -name "*css.so"          -exec rm {} -fv     \;
find . -name "*csgo.so"         -exec rm {} -fv     \;
find . -name "*dods.so"         -exec rm {} -fv     \;
find . -name "*doi.so"          -exec rm {} -fv     \;
find . -name "*ep1.so"          -exec rm {} -fv     \;
find . -name "*ep2.so"          -exec rm {} -fv     \;
find . -name "*hl2dm.so"        -exec rm {} -fv     \;
find . -name "*insurgency.so"   -exec rm {} -fv     \;
find . -name "*l4d*.so"         -exec rm {} -fv     \;
find . -name "*nd.so"           -exec rm {} -fv     \;
find . -name "*sdk2013.so"      -exec rm {} -fv     \;
find . -name "*pvkii.so"          -exec rm {} -fv     \;

echo "DONE"
