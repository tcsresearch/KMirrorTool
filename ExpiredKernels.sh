#!/usr/bin/env bash

# Last Updated: Thu Dec 3, 2026.

# find is the common tool for this kind of task :

## TODO: Update to use SplitConfig in next version.

### Define Variables ###
ExpiryFolder="$(pwd)/_Kernels" # TESTING!
ExpiryTime="30" # Specify in days

### Functions ###

function DisplayLine() {
	echo "__________________________________________________________________________________________"
}

function NewLine() {
	echo " "
}

function DisplayBanner() {
	DisplayLine
	NewLine
	echo "Kernel Mirror Expiry Tool - v0.2 - (c) TCS Research. All Rights Rserved."
	NewLine
	# echo "ExpiryFolder: $ExpiryFolder"
	# DisplayLine
	# NewLine
	echo "ExpiryTime ( # of days ): $ExpiryTime"
	NewLine
	DisplayLine
}

function EnterKDir() {
	NewLine
        echo "Entering Kernels Directory..."
        # cd _Kernels || return
        cd "$ExpiryFolder" || return # New Testing May 2026.
		pwd
}

function ExitKDir() {
	NewLine
        echo "Reverting to Main User Folder..."
        cd - || return
        ## pwd
}


function SanityCheck_ExpiryFolderExists() {
	if [ ! -d "$ExpiryFolder" ]; then
		echo "ERROR: $ExpiryFolder not found...exiting."
		#exit 1
		return # Using 'return instead of 'exit'
	fi
}

SanityCheck_ExpiryFolderExists2() {
    # Optional: allow passing the folder as an argument, defaulting to $ExpiryFolder
    local target_folder="${1:-$ExpiryFolder}"

    if [ -z "$target_folder" ]; then
        echo "ERROR: ExpiryFolder path is empty or unset." >&2
        return 1
    fi

    if [ ! -d "$target_folder" ]; then
        echo "WARNING: $target_folder not found - creating..."
        if ! mkdir -p "$target_folder"; then
            echo "ERROR: Failed to create $target_folder." >&2
            return 1
        fi
    fi

    return 0
}


#########################################################################################################################################
# Find Expired Files #																													#
#########################################################################################################################################

FindExpiredKFiles() {
    # Validate required variables and files first
    if [[ ! -f "repos.list" ]]; then
        echo "Error: repos.list not found." >&2
        return 1
    fi

    if [[ -z "$ExpiryTime" ]]; then
        echo "Error: ExpiryTime is not set." >&2
        return 1
    fi

    local repo
    while IFS= read -r repo || [[ -n "$repo" ]]; do
        # Skip empty lines and comments
        [[ -z "$repo" || "$repo" == \#* ]] && continue

        if [[ ! -d "$repo" ]]; then
            echo "Warning: Repo directory '$repo' does not exist. Skipping." >&2
            continue
        fi

        printf "\n#####     Generating List Of Expired Kernels From Repo: %s...    #####\n\n" "$repo"

        # Search directly inside $repo (or "$repo/$ExpiryFolder" if applicable)
        find "$repo" -type f -mtime +"$ExpiryTime" -name "*.src.rpm" > "$repo/ExpiredKernels.list"

        cat "$repo/ExpiredKernels.list"
        echo ""
    done < "repos.list"
}


#########################################################################################################################################
# Pre-Deletion Confirmation #																											#
#########################################################################################################################################

## Added Confirmation Y/N Function
ConfirmYN() {
    while true; do
        read -rp "$1 [y/n]: " yn
        case $yn in
            [Yy]* ) return 0;; # Success
            [Nn]* ) return 1;; # Failure/No
            * ) echo "Please answer yes or no.";;
        esac
    done
}

# Usage:
if ConfirmYN "Do you wish to delete expired kernels now?"; then
    echo "Proceeding..."  ### TODO: Make this run the correct function.
	DoExpiryDeletion4
else
    echo "Aborted."  ## TODO: Ensure this correctly aborts.
    return # Using 'return' rather than 'exit'.
fi



#########################################################################################################################################
# Expiry Deletion #																														#
#########################################################################################################################################

## TODO: Are DoExpiryDeletion() and DoExpiryDeletion2() the same?
##			They appear to be the same.

function DoExpiryDeletion() {
	# Use repos.list ?

	### Original Working Code Concept
	# find ./my_dir -mtime +10 -type f -delete

        # for i in "$(cat repos.list)";  do
		while IFS= read -r repo; do
                # for kernel in updates updates-testing rawhide do; {
                echo " "
                echo "#####     Preparing To Purge Expired Kernels From Repo: ${i}...    #####"
                cd "$i" > /dev/null || return # Added double pipe return to fix SC2164
		# find $i -mtime +$ExpiryTime -type f -delete
		### find -mtime +$ExpiryTime -type f | grep .src.rpm > ExpiredKernels.list
		echo "Displaying List Of Expired Kernels Before Deletion:"
		cat ExpiredKernels.list
		echo "Do you wish to delete expired kernels now?"
		# TODO: Insert wait command with input request here.
		rm -v "$(cat ExpiredKernels.list)"
		echo "#####     Sucessfully Purged Expired Kernels From Repo: ${i}.     #####"
                cd - > /dev/null || return # Added double pipe return to fix SC2164
                echo " "
        done < repos.list
}

function DoExpiryDeletion2() {
        # Use repos.list ?

        ### Original Working Code Concept
        # find ./my_dir -mtime +10 -type f -delete

        # for i in "$(cat repos.list)";  do
		while IFS= read -r repo; do
                # for kernel in updates updates-testing rawhide do; {
                echo " "
                echo "#####     Purging Expired Kernels From Repo: ${i}...    #####"
                cd "$i" > /dev/null || return # Added double pipe return to fix SC2164
                # find $i -mtime +$ExpiryTime -type f -delete
                # find -mtime +$ExpiryTime -type f | grep .src.rpm > ExpiredKernels.list
                echo "Displaying List Of Expired Kernels Before Deletion:"
                cat ExpiredKernels.list
                echo "Do you wish to delete expired kernels now?"
                # TODO: Insert wait command with input request here.
                rm -v "$(cat ExpiredKernels.list)"
                echo "#####     Sucessfully Purged Expired Kernels From Repo: ${i}.     #####"
		rm -f ExpiredKernels.list
                cd - > /dev/null || return # Added double pipe return to fix SC2164
                echo " "
        done < repos.list
}


	function DoExpiryDeletetion4() {
				rm -iv "$(cat ExpiredKernels.list)" # Added -iv vs -v for added sanity checking during testing.
                echo "#####     Sucessfully Purged Expired Kernels From Repo: ${i}.     #####"
				rm -f ExpiredKernels.list
                cd - > /dev/null || return # Added double pipe return to fix SC2164
                echo " "
        }

#############################################################################################################
#### README ###																								#
#############################################################################################################
# EXPLANATIONS #

#    ./my_dir your directory (replace with your own)
#    -mtime +10 older than 10 days
#    -type f only files
#    -delete no surprise. Remove it to test your find filter before executing the whole command

# And take care that ./my_dir exists to avoid bad surprises !


#### Main Program ###

DisplayBanner
## SanityCheck_ExpiryFolderExists2
EnterKDir
FindExpiredKFiles
### TAKE CAUTION Running Below Function!!!
#
ConfirmYN
## DoExpiryDeletion4
#
ExitKDir

