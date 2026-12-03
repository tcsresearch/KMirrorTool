#!/bin/env bash
# shellcheck source=/dev/null

# KMirrorTool-v3.sh
#

### Specify Folders ###

ConfDir="$(pwd)/config"
FuncDir="$(pwd)/functions"

### Perform Sanity Checks ###

# Config #

if [ ! -f "$ConfDir" ]; then
	echo "ERROR: config folder not found."
fi

if [ ! -f "$FuncDir" ]; then
	echo "ERROR: functions folder not found."
fi

### Source our configs ###
SourceConfigs() {
    local conf_dir="${ConfDir:?ConfDir is not set or empty}"

    # Ensure the directory actually exists
    if [[ ! -d "$conf_dir" ]]; then
        echo "Error: Config directory '$conf_dir' does not exist." >&2
        return 1
    fi

    # Prevent literal '*.conf' from running if the directory is empty
    shopt -s nullglob
    local configs=("$conf_dir"/*.conf)
    shopt -u nullglob

    for conf in "${configs[@]}"; do
        # shellcheck source=/dev/null
        if ! source "$conf"; then
            echo "Error: Failed to source '$conf'." >&2
            return 1
        fi
    done

    echo "Loaded ${#configs[@]} config file(s) from $conf_dir."
}


### Next, we source our functions ###

SourceFunctions() {
    # Ensure FuncDir is set and exists before attempting to cd
    if [ -z "$FuncDir" ] || [ ! -d "$FuncDir" ]; then
        echo "Error: FuncDir is not set or does not exist." >&2
        return 1
    fi

    cd "$FuncDir" || return # Fixes SC2164
    pwd

    # Enable nullglob so the loop doesn't run if no .bfunc files exist
    shopt -s nullglob
    for func in *.bfunc; do
        # Source the individual loop variable, not the wildcard
        # shellcheck source=/dev/null
        source "./$func"
    done
    shopt -u nullglob

    cd - >/dev/null || return # Fixes SC2164 and silences directory printout
    echo "Functions Loaded."
}


### BLING Integration ###

### Cecho Integration ###

### Main Program ###
### TODO: How do we call all these functions without creating a mess of code here?
#	  Should each component have its own folder?  Then we call each folder with a for loop?
#

# SourceConfigs
# SourceFunctions

sh PreLoaderTest.sh

GetLatestKernelSources

DuplicateKernels
ExpiredKernels
RCKernels

