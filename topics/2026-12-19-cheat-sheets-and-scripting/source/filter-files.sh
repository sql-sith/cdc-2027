#!/bin/bash
# filter-files.sh - show a filtered, sorted list of the files in the current directory.

tmpfile="$(mktemp)"
trap 'rm -f "$tmpfile"' EXIT    # delete the temp file however the script ends
delimiter='/'                   # the one printable character a filename can't contain
PS3="Enter the number next to your choice: "

echo ""
echo "Welcome to $(basename "$0")! Thanks for stopping by."
echo ""

while true; do
    read -r -p "What string should be used to filter the files? " response
    filter="*${response}*"

    echo ""
    echo "Which field should be used to sort the files?"
    select opt in "Filename" "Filename Length" "Filename Vowel Count"; do
        if [[ -n "$opt" ]]; then
            break
        fi
        echo "Invalid choice. Please enter the number shown next to the option you choose."
    done
    echo ""

    case "$opt" in
        "Filename")             sort_key="1,1"  ;;
        "Filename Length")      sort_key="2,2n" ;;
        "Filename Vowel Count") sort_key="3,3n" ;;
    esac

    files=$(find . -maxdepth 1 -type f -iname "$filter")

    if [[ -n "$files" ]]; then
        : > "$tmpfile"    # empty the temp file so it doesn't grow on each pass
        echo "$files" | while read -r file; do
            basename=$(basename "$file")
            basename_length=${#basename}
            vowel_count=$(echo "$basename" | grep -io '[aeiou]' | wc -l)
            echo "${basename}${delimiter}${basename_length}${delimiter}${vowel_count}" >> "$tmpfile"
        done

        (
            echo "Filename${delimiter}FilenameLength${delimiter}FilenameVowelCount"
            echo "--------${delimiter}--------------${delimiter}------------------"
            sort -t "$delimiter" -k "$sort_key" "$tmpfile"
        ) | column -t -s "$delimiter"
    else
        echo "No matching files found."
    fi

    echo ""
    echo "Would you like to run the program again?"
    select again in "Yes" "No"; do
        case "$again" in
            "Yes") break ;;
            "No")  exit 0 ;;
            *)     echo "Invalid choice. Please enter the number shown next to the option you choose." ;;
        esac
    done
    echo ""
done
