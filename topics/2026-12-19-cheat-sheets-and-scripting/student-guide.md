# Student Guide: tldr, Personal Cheat Sheets, and Building a Script

Dec 19, 2026 · @Chris Leonard

## Before you start

- **Paste into the terminal** with Ctrl+Shift+V (not Ctrl+V). Then press Enter.
- **Anything after a `#` is a comment.** It explains the line. The terminal ignores it, so it is safe to paste.
- **`sudo` means "run this as the administrator".** It asks for your password. Nothing shows while you type it. That is normal.
- **Blocks marked "paste the whole block"** are safe to paste in one go.
- **Lines marked "type this one yourself"** ask you a question, open an editor, or restart your shell. Run them one at a time.
- If the screen looks stuck with a `:` at the bottom, you are in a pager. Press `q`.
- **📌 means "add this to your cheat sheet."** We set up the cheat sheet in Part 4.

Run this once now so the package catalog is fresh:

```bash
sudo apt update
```

## Part 1 - Install tldr

`man` pages are complete, but they are long. **tldr** pages are short cheat sheets, written by the community, that teach by example. Several programs can read the same tldr pages. The apt and snap versions on Ubuntu 24.04 are old and broken, so we are using the Python version.

### Step 1 - What do you already have?

```bash
type -a tldr
```

| You see | It means | Do this |
| --- | --- | --- |
| `tldr not found` | You don't have tldr yet | Go to Step 2 |
| `/usr/bin/tldr` | The old apt version | Run `sudo apt remove -y tldr`, then go to Step 2 |
| `/snap/bin/tldr` | The old snap version | Run `sudo snap remove tldr`, then go to Step 2 |
| `~/.cargo/bin/tldr` | Tealdeer, from the Dec 12 homework | Run `tldr --version`. If it works, you can keep it and skip to Part 2. It reads the same pages. |

**If you have tealdeer and install the Python version too,** `type -a tldr` will list both. Bash runs the **first one it finds on your PATH**. The Dec 12 homework put `~/.cargo/bin` at the front, so tealdeer wins. To see your PATH one folder per line:

```bash
echo "$PATH" | tr ':' '\n'
```

### Step 2 - Install with pipx

Why not plain `pip install tldr`? On Ubuntu 24.04, pip refuses to install into the system's Python. (Try it if you want to see the `externally-managed-environment` error.) **pipx** gives each Python program its own private environment and puts just the command on your PATH. That is the right way to install Python *programs*.

Paste the whole block:

```bash
sudo apt update          # refresh the package catalog first
sudo apt install -y pipx
pipx ensurepath          # adds ~/.local/bin to PATH in ~/.bashrc
```

Type this one yourself. It restarts your shell so the new PATH takes effect. (Closing and reopening the terminal works too.)

```bash
exec bash
```

Paste the whole block:

```bash
pipx install tldr
type -a tldr             # should show /home/<you>/.local/bin/tldr
tldr --version
```

If `tldr --version` doesn't print a version, ask a neighbor or Coach Chris before moving on.

## Part 2 - Try tldr

Paste these one at a time and read each page:

```bash
tldr --update            # download the pages (your first lookup does this too)
tldr tar                 # the classic "I can never remember tar" command
tldr find                # we'll use find in our script later
tldr sort
tldr column
tldr -p windows ipconfig # pages for other platforms
tldr --list | wc -l      # how many pages are there?
```

Tips for reading tldr pages:

- **Read it like a recipe.** Each example shows one trick. You often need to **combine** tricks from two examples. We did that on Dec 12 with `find -type f` and `-name`.
- **Text in `{{double braces}}` is a placeholder.** Replace it, braces and all.
- **tldr doesn't replace `man`.** When tldr doesn't show an option, run `man find`, then type `/` and the option name to search for it.

**Challenge (optional):** Compare `tldr sort` with `man sort`. What does `-k2,2n` mean? (We use it in Part 5, Stage 4.)

## Part 3 - Install cheat

tldr is someone else's cheat sheet, and you can't add your own notes to it. **cheat** has community sheets too, and it also lets you write **personal** sheets with your own commands in your own words. Those are the ones you'll remember during a competition.

`cheat` isn't in Ubuntu's apt repos. It's a single program file that we download from GitHub.

Paste the whole block:

```bash
sudo apt install -y git          # cheat uses git to get the community sheets

cd /tmp
wget https://github.com/cheat/cheat/releases/latest/download/cheat-linux-amd64.gz
gunzip cheat-linux-amd64.gz
chmod +x cheat-linux-amd64
sudo mv cheat-linux-amd64 /usr/local/bin/cheat
cd ~

echo 'export EDITOR=nano' >> ~/.bashrc   # cheat opens sheets in $EDITOR
```

Type this one yourself. It restarts your shell so `EDITOR` takes effect:

```bash
exec bash
```

Type this one yourself. It's cheat's first run, and it asks two questions:

```bash
cheat
```

- "A config file was not found. Would you like to create one now? [Y/n]" → type **Y**
- "Would you like to download the community cheatsheets? [Y/n]" → type **Y**

Now check that it worked. Paste the whole block:

```bash
# List the cheatpaths (community and personal):
cheat -d
# This should say nano:
grep '^editor' ~/.config/cheat/conf.yml
```

If the `editor` line doesn't say `nano`, open the file with `nano ~/.config/cheat/conf.yml` and change it.

**Think about it:** We just installed software by downloading a file from the internet and running it with sudo. In November we learned that apt checks signatures. This download had no signature check. That's a trade-off, so only do it with a project you trust.

## Part 4 - Use cheat and write your own sheet

### Read some sheets

Paste these one at a time:

```bash
cheat tar                # a community sheet
cheat -l | head          # list sheets: name, file, tags
cheat -s column          # search inside every sheet for "column"
cheat -c find            # -c adds color
```

### Your first personal sheet

Type this one yourself. It creates a new sheet named `cdc` and opens it in nano:

```bash
cheat -e cdc             # creates ~/.config/cheat/cheatsheets/personal/cdc
```

Type this into nano, then save (Ctrl+O, Enter) and exit (Ctrl+X):

```text
---
syntax: bash
tags: [ cdc ]
---
# Install a Python program the Ubuntu 24.04 way:
pipx install <program>

# Which copy of a command will run? (first one on PATH wins)
type -a <command>

# Show PATH one directory per line:
echo "$PATH" | tr ':' '\n'
```

Read it back. Paste the whole block:

```bash
cheat cdc                # show your sheet
cheat -t cdc             # list sheets with the cdc tag
```

**For the rest of today, whenever you see 📌, add that command to your `cdc` sheet** with `cheat -e cdc`.

### Adding notes to a community sheet

If you `cheat -e` a **community** sheet, cheat copies it into your personal folder and opens the copy, with all the community content still in it. From then on, `cheat find` shows only *your* copy.

Type this one yourself. Add a note at the top (below the `---` header block, if the sheet starts with one), then save and exit:

```bash
cheat -e find
```

Paste the whole block:

```bash
cheat find                   # shows your copy
cheat -p community find      # the original is still there
cheat -l | grep '^find'      # both files are listed
```

**How to edit a copied sheet:**

- **Keep the community content.** If you delete it, plain `cheat find` won't show it anymore.
- **Put your notes at the top** under a marker like `# ---- my notes ----`. Your own lines are the ones you'll want first, and the marker shows later which lines are yours. If the sheet starts with a `---` header block, put your notes *below* it. That block has to stay at the very top.
- **Trim lines you'll never use.** A sheet is most useful when it's short and in your words. You can always see the original with `cheat -p community find`.
- **Your copy is a snapshot.** If the community sheet gets updated later, your copy won't change. To start over from the newer version, save your notes, delete your copy, and run `cheat -e find` again.

**Another way to do it (optional):** Leave the community sheets alone, and keep all your own notes in separate sheets like `cdc` or `find-notes`. The community sheets stay up to date, and `cheat -s find` searches across all of them.

**Challenge (optional):** Install **navi** (an interactive cheat sheet tool with fill-in-the-blank variables), or try tealdeer's custom pages. Which one would you use in a competition?

## Part 5 - Build filter-files.sh

Our script will ask for a filter string, ask how to sort, and then show the matching files along with each name's length and vowel count. We'll build it in six stages and run it after every stage. Professionals build scripts the same way: in small steps, testing each one.

### Setup: a sandbox with test files

Paste the whole block:

```bash
mkdir -p ~/filter-lab && cd ~/filter-lab
touch apple.txt banana.md cherry.sh queue.txt xyz.log Zebra.TXT \
      "my notes.txt" aeiou-aeiou.txt rhythm.txt .hidden-file.txt
mkdir folder.txt         # a DIRECTORY with a file-like name
```

Each test file is there for a reason. `"my notes.txt"` has a space, `rhythm.txt` has 0 vowels, `Zebra.TXT` tests upper case, `.hidden-file.txt` is hidden, and `folder.txt` isn't a file at all.

Type this one yourself. It opens the editor:

```bash
nano filter-files.sh
```

### Stage 1 - Skeleton

Type this into nano, then save and exit:

```bash
#!/bin/bash

echo ""
echo "Welcome to $(basename "$0")! Thanks for stopping by."
echo ""
```

Make it executable and run it:

```bash
chmod +x filter-files.sh
./filter-files.sh
```

- `#!/bin/bash` (the "shebang") tells Linux which program runs this file.
- `$0` is how the script was called (`./filter-files.sh`). `basename` strips off the folder part.
- 📌 `chmod +x file` makes a file executable. `./file` runs a program from the current folder.

### How every stage from here works

1. Open the script: `nano filter-files.sh`
2. Make the change the stage describes.
3. Save (Ctrl+O, Enter) and exit (Ctrl+X).
4. Run it: `./filter-files.sh`

**Script code goes in nano, not at the `$` prompt.** If you paste it at the prompt, it runs right away and does strange things.

### Stage 2 - Ask for a filter and find matching files

Add this below the welcome lines:

```bash
read -r -p "What string should be used to filter the files? " response
filter="*${response}*"
find . -maxdepth 1 -type f -iname "$filter"
```

Run `./filter-files.sh` four times. Enter `txt`, then `TXT`, then `an`, then just press Enter.

- `-maxdepth 1` means this folder only, not subfolders. `-type f` means files only, which is why `folder.txt` disappears. `-iname` matches names without caring about upper or lower case.
- Notice that `find` shows `.hidden-file.txt`. `ls` would hide it.
- **Try this:** Remove the quotes around `$filter`, and filter on `txt`. Bash turns `*txt*` into the list of matching filenames *before* `find` runs, and `find` complains. Put the quotes back. Rule: **always quote your variables.**
- **Think about it:** If you just press Enter, the filter is `**`, so every file matches. Is that a bug or a feature? What *should* it do?
- 📌 `find . -maxdepth 1 -type f -iname "*text*"`
- 📌 `read -r -p "Prompt: " var`

### Stage 3 - Information about each file

First, build the vowel counter at the prompt, one pipe at a time:

```bash
echo "banana" | grep -io '[aeiou]'           # one vowel per line
echo "banana" | grep -io '[aeiou]' | wc -l   # count the lines: 3
```

Now, in the script, replace the `find` line with this:

```bash
files=$(find . -maxdepth 1 -type f -iname "$filter")

if [[ -n "$files" ]]; then
    echo "$files" | while read -r file; do
        basename=$(basename "$file")
        basename_length=${#basename}
        vowel_count=$(echo "$basename" | grep -io '[aeiou]' | wc -l)
        echo "$basename / $basename_length / $vowel_count"
    done
else
    echo "No matching files found."
fi
```

Run it.

- `$( ... )` runs a command and captures its output.
- `[[ -n "$files" ]]` asks whether the variable is **n**ot empty.
- `while read -r file` reads one line at a time. It handles `my notes.txt` correctly, which a `for` loop wouldn't.
- 📌 `grep -o` prints only the matching part, one match per line. `grep -i` ignores case.
- 📌 `wc -l` counts lines.
- 📌 `${#var}` gives the length of a variable.

### Stage 4 - A temp file, sorting, and neat columns

Add these lines at the **top**, just under `#!/bin/bash`:

```bash
tmpfile="$(mktemp)"
trap 'rm -f "$tmpfile"' EXIT    # delete the temp file however the script ends
# The one printable character a filename can't contain:
delimiter='/'
```

Inside the loop, replace the `echo` line **and the `done` under it** with this. It has a new `echo` that writes to the temp file, the same `done`, and then the table. (If you keep your old `done` too, you'll have two, and bash will report a syntax error.)

```bash
        line="${basename}${delimiter}${basename_length}"
        line+="${delimiter}${vowel_count}"
        echo "$line" >> "$tmpfile"
    done

    (
        echo "Filename${delimiter}Length${delimiter}Vowels"
        echo "--------${delimiter}------${delimiter}------"
        sort -t "$delimiter" -k2,2n "$tmpfile"
    ) | column -t -s "$delimiter"
```

Run it.

- **Why `/` as the delimiter?** `/` is the one printable character a filename can't contain, so it can never be mistaken for part of a name. That's also why `my notes.txt` doesn't get split at the space.
- **Why a temp file instead of a variable?** Paste this at the prompt:

  ```bash
  count=0
  printf 'a\nb\nc\n' | while read -r x; do count=$((count+1)); done
  echo $count
  ```

  It prints **0**! The part after a `|` runs in a **subshell**, which is a copy of bash. Changes to variables inside the loop disappear when the loop ends. A file outlives the subshell.
- **`sort -t / -k2,2n`:** `-t /` splits each line into fields at `/`. `-k2,2n` sorts on field 2 *only*, as a number. Without the `n`, `10` would sort before `9`.
- `( ... ) | column` groups three commands so one pipe takes all their output, header included.
- `line+="..."` adds text to the end of a variable. We build the line in two pieces so no line of code is wider than 80 characters, which is the limit in Google's shell style guide.
- 📌 `sort -t ',' -k2,2n file` sorts a CSV by column 2 as numbers.
- 📌 `column -t -s ','` lines text up into a table.
- 📌 `mktemp` makes a safe temp file. `trap '...' EXIT` runs cleanup when the script exits.
- 📌 `var+="more text"` appends to a variable.

### Stage 5 - A sort menu with select

Add this line at the **top**, with the other setup lines:

```bash
PS3="Enter the number next to your choice: "
```

Add this after the `filter=` line:

```bash
echo ""
echo "Which field should be used to sort the files?"
select opt in "Filename" "Filename Length" "Filename Vowel Count"; do
    if [[ -n "$opt" ]]; then
        break
    fi
    echo "Invalid choice. Please enter one of the numbers shown."
done
echo ""

case "$opt" in
    "Filename")             sort_key="1,1"  ;;
    "Filename Length")      sort_key="2,2n" ;;
    "Filename Vowel Count") sort_key="3,3n" ;;
esac
```

In the `sort` line, change `-k2,2n` to `-k "$sort_key"`. Run it and try each menu choice. Then try a wrong number.

- `select` builds a numbered menu for you, and `PS3` is its prompt. A wrong number leaves `$opt` empty, which is how we spot it.
- `select` keeps looping until it reaches `break`.
- **Sorting surprise:** Sort by Filename and look where `Zebra.TXT` lands. The order depends on your **locale**. Try `LC_ALL=C ./filter-files.sh`: in the C locale, capital letters sort before lowercase ones.
- 📌 `select x in "A" "B"; do ...; break; done` makes a quick menu.
- 📌 `case "$x" in pattern) ... ;; esac`

### Stage 6 - Run again?

Put `while true; do` on the line before `read`. Put `done` on a new line after the `fi` that ends the if/else. (Not right after the table: that's in the middle of the if/else, and bash will report a syntax error.) Indent everything in between by 4 spaces so it's easy to read.

Just before the `while read` loop, add this line:

```bash
    : > "$tmpfile"    # empty the temp file so it doesn't grow on each pass
```

At the bottom, just before the final `done`, add the "run again" menu:

```bash
    echo ""
    echo "Would you like to run the program again?"
    select again in "Yes" "No"; do
        case "$again" in
            "Yes") break ;;
            "No")  exit 0 ;;
            *)
                echo "Invalid choice. Please enter one of the numbers shown."
                ;;
        esac
    done
    echo ""
```

Run it a few times in a row with different filters.

- `: > file` empties a file. Without it, the second run would also show the first run's files.
- `break` inside the `case` leaves the `select`, not the `while`. `exit 0` ends the whole script, and the `trap` still cleans up.
- **Gotcha:** You might see `while [[ true ]]` in other scripts. Try this:

  ```bash
  [[ false ]] && echo "false is true?!"
  ```

  It prints! `[[ word ]]` only asks "is this string non-empty?" Use `while true` instead. That runs the `true` command.
- 📌 `[[ false ]]` is TRUE (a non-empty string). Use `while true; do`.

If your script gets tangled, compare it with the finished version at the end of this guide. That version has a couple of extra comments, but the code is the same.

**Challenges (optional):**

- Filenames can legally contain a newline. Break the script with `touch $'two\nlines.txt'`, then fix it with `find -print0` and `while IFS= read -r -d '' file`.
- Add a "Reverse order" menu choice (`sort -r`).
- Accept the filter as a command-line argument (`$1`), and only ask for it when it's missing.

## Check your understanding

Run `cheat cdc` and count your 📌 entries. Try for five or more.

1. What does `tldr` give you that `man` doesn't? What does `man` give you that `tldr` doesn't?
2. Where do your personal cheat sheets live, and how do you make a new one?
3. Why does `filter-files.sh` write to a temp file instead of saving the results in a variable inside the `while` loop?

## Homework

- Add 5 more commands you use often to your `cdc` sheet.
- Finish Stage 6 if we didn't get to it. Then decide what an empty filter *should* do, and make the script do it.

## The finished filter-files.sh

```bash
#!/bin/bash
# filter-files.sh - show a filtered, sorted list of the files in this folder.

tmpfile="$(mktemp)"
trap 'rm -f "$tmpfile"' EXIT    # delete the temp file however the script ends
# The one printable character a filename can't contain:
delimiter='/'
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
        echo "Invalid choice. Please enter one of the numbers shown."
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
            line="${basename}${delimiter}${basename_length}"
            line+="${delimiter}${vowel_count}"
            echo "$line" >> "$tmpfile"
        done

        (
            echo "Filename${delimiter}Length${delimiter}Vowels"
            echo "--------${delimiter}------${delimiter}------"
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
            *)
                echo "Invalid choice. Please enter one of the numbers shown."
                ;;
        esac
    done
    echo ""
done
```
