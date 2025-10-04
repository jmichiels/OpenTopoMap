#!/usr/bin/env bash

set -e

# Output file suffix
OUTPUT_SUFFIX="quebec"

# Adjust region
PBF_LOCATION="https://download.geofabrik.de/north-america/canada/"
PBF_FILENAME="quebec-latest.osm.pbf"

# Adjust to latest version (see www.mkgmap.org.uk)
MKGMAP="mkgmap-r4923"
SPLITTER="splitter-r654"

if [ ! -d tools ]; then
    mkdir tools
fi
pushd tools > /dev/null

if [ ! -d "${MKGMAP}" ]; then
    wget "http://www.mkgmap.org.uk/download/${MKGMAP}.zip"
    unzip "${MKGMAP}.zip"
fi
MKGMAPJAR="$(pwd)/${MKGMAP}/mkgmap.jar"

if [ ! -d "${SPLITTER}" ]; then
    wget "http://www.mkgmap.org.uk/download/${SPLITTER}.zip"
    unzip "${SPLITTER}.zip"
fi
SPLITTERJAR="$(pwd)/${SPLITTER}/splitter.jar"

popd > /dev/null

if stat --printf='' bounds/bounds_*.bnd 2> /dev/null; then
    echo "bounds already downloaded"
else
    echo "downloading bounds"
    rm -f bounds-latest.zip  # just in case
    wget "http://www.thkukuk.de/osm/data/bounds-latest.zip"
    unzip "bounds-latest.zip" -d bounds
fi

BOUNDS="$(pwd)/bounds"

if stat --printf='' sea/sea_*.pbf 2> /dev/null; then
    echo "sea already downloaded"
else
    echo "downloading sea"
    rm -f sea-latest.zip  # just in case
    wget "http://www.thkukuk.de/osm/data/sea-latest.zip"
    unzip "sea-latest.zip" -d sea
    mv sea/sea/* sea/
    rmdir sea/sea
fi

SEA="$(pwd)/sea"

if [ ! -d data ]; then
   mkdir data
fi
pushd data > /dev/null

#rm -f "$PBF_FILENAME"
#wget "$PBF_LOCATION$PBF_FILENAME"

#rm -rf splitter
#java -jar $SPLITTERJAR --precomp-sea=$SEA --output-dir="$(pwd)/splitter" "$(pwd)/$PBF_FILENAME"
DATA="$(pwd)/splitter/*.pbf"

popd > /dev/null

OPTIONS="$(pwd)/opentopomap_options"
STYLEFILE="$(pwd)/style/opentopomap"

pushd style/typ > /dev/null

java -jar $MKGMAPJAR --family-id=35 opentopomap.txt
TYPFILE="$(pwd)/opentopomap.typ"

popd > /dev/null

java -jar $MKGMAPJAR -c $OPTIONS --style-file=$STYLEFILE \
    --precomp-sea=$SEA \
    --output-dir=output --bounds=$BOUNDS $DATA $TYPFILE

# optional: give map a useful name:
mv output/gmapsupp.img output/gmapsupp-opentopomap-$OUTPUT_SUFFIX.img
