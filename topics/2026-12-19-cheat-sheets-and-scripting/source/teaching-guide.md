# Lesson Plan: tldr, Personal Cheat Sheets, and Building a Script

Dec 19, 2026 · @Chris Leonard

## Assumptions and objectives

**Assumptions (check these):** 120-minute session, with the first 10 minutes for chat. Each student has their own Ubuntu Desktop 24.04 VM, sudo rights, and internet access through the ISEAGE proxy. Many students skipped the Dec 12 tealdeer homework, so expect a mix of VMs with and without a `tldr` command.

**How this was checked:** The final `filter-files.sh` (Appendix A) was run on Ubuntu 24.04 under WSL. The cheat download URL and the copy-on-edit behavior in Block 4 were tested there with cheat 5.1.0. The tldr install, cheat's first-run prompts, and anything through the ISEAGE proxy were **not** tested. Do the pre-class checklist on one VM before relying on them.

By the end, a student can:

1. Install the Python `tldr` client with `pipx` and look up a command with it.
2. Install `cheat`, read a community cheat sheet, and write a personal one.
3. Build a bash script in stages that uses `read`, `select`, `find`, `grep -o`, `sort -t -k`, `column`, and `mktemp`.
4. Add at least five commands from today to their personal cheat sheet.

## Pre-class checklist (5 min, on one student VM)

- [ ] `curl -sI https://github.com | head -1` shows `HTTP/... 200` (or 301/302). Both installs download from GitHub through the proxy.
- [ ] `sudo apt update` finishes with no errors.
- [ ] `python3 --version` shows 3.12.x, and `apt-cache policy pipx git` shows a Candidate for each.
- [ ] `type -a tldr` - note what it shows (see Block 1).
- [ ] Run the cheat download from Block 3 once. If the `releases/latest` URL fails, pin a version from https://github.com/cheat/cheat/releases.
- [ ] On the first `cheat` run, note the exact prompts so you can warn students.

## Agenda (120 min)

| Clock | Block | The one thing they type |
| --- | --- | --- |
| 0:00 | 0 - Chat, VMs booting | `sudo apt update` |
| 0:10 | 1 - Install tldr (Python) | `pipx install tldr` |
| 0:25 | 2 - tldr demo | `tldr find` |
| 0:35 | 3 - Install cheat | `cheat` (first run) |
| 0:45 | 4 - cheat demo + first personal sheet | `cheat -e cdc` |
| 1:00 | Break | - |
| 1:05 | 5 - Build filter-files.sh (6 stages) | `./filter-files.sh` |
| 1:50 | 6 - Wrap-up and exit check | 3 questions |

**If you run long:** Cut Stage 6 of the script (outer loop) and make it homework. Protect at least 35 minutes for the script.

**Room rules:** A broken VM pairs with a neighbor, and nobody debugs during class. The maven gets the stretch items marked **Stretch** in each block. As a helper, they answer only with a question or a command to try.

---

### Block 0 - Chat (0:00-0:10)

As they sit down, everyone runs `sudo apt update`. This clears the boot-time apt lock before Block 1 needs it.

### Block 1 - Install tldr, the Python client (0:10-0:25)

Say: "`man` pages are complete but long. **tldr** pages are short, example-first cheat sheets written by the community. There are several programs that read the same pages. The apt and snap versions on 24.04 are old and broken, so we're using the Python one."

**Step 1 - What do you already have?**

```bash
type -a tldr
```

| They see | Meaning | Do this |
| --- | --- | --- |
| `tldr not found` | Clean VM | Go to Step 2 |
| `/usr/bin/tldr` | Old apt version | `sudo apt remove -y tldr`, then Step 2 |
| `/snap/bin/tldr` | Old snap version | `sudo snap remove tldr`, then Step 2 |
| `~/.cargo/bin/tldr` | Tealdeer from Dec 12 | Run `tldr --version`. If it works, they can keep it and skip to Block 2. It reads the same pages. |

**Teaching moment for tealdeer users (2 min):** If they also install the Python client, `type -a tldr` will list two of them. Bash runs the **first one on PATH**. Dec 12's homework put `~/.cargo/bin` at the front, so tealdeer wins. Show it with `echo "$PATH" | tr ':' '\n'`.

**Step 2 - Install with pipx:**

```bash
sudo apt update          # refresh the package catalog first
sudo apt install -y pipx
pipx ensurepath          # adds ~/.local/bin to PATH in ~/.bashrc
exec bash                # reload the shell; type it on its own, not in a paste
pipx install tldr
type -a tldr             # should show /home/<you>/.local/bin/tldr
```

Say: "Why not plain `pip install tldr`? On Ubuntu 24.04, pip refuses to install into the system Python. Try it if you want to see the error (`externally-managed-environment`). **pipx** gives each tool its own private Python environment and puts just the command on your PATH. That's the right way to install Python *programs*."

**Catch-up gate:** `tldr --version` prints a version. Anyone stuck pairs up.

### Block 2 - tldr demo (0:25-0:35)

```bash
tldr --update            # download the page cache (first lookup does this too)
tldr tar                 # the classic "I can never remember tar" command
tldr find                # we'll use find in the script later
tldr sort
tldr column
tldr -p windows ipconfig # pages for other platforms
tldr --list | wc -l      # how many pages are there?
```

Say these as you go:

- "Read `tldr find` the way you'd read a recipe. Each example shows one trick. You often have to **combine** tricks from two examples. We did that on Dec 12 with `-type f` and `-name`."
- "Text in `{{double braces}}` is a placeholder. Replace it, braces and all."
- "tldr doesn't replace `man`. When tldr doesn't show an option, use `man find`, then type `/` and the option to search."

**Stretch:** Have the maven compare `tldr sort` with `man sort` and find what `-k2,2n` means. They'll explain it in Block 5, Stage 4.

### Block 3 - Install cheat (0:35-0:45)

Say: "tldr is someone else's cheat sheet. You can't add your own notes to it. **cheat** has community sheets too, and it also lets you write **personal** sheets: your own commands, in your own words. Personal sheets are the ones you'll remember during a competition."

`cheat` isn't in Ubuntu's apt repos. It's a single program file from GitHub:

```bash
sudo apt install -y git          # cheat uses git to get the community sheets

cd /tmp
wget https://github.com/cheat/cheat/releases/latest/download/cheat-linux-amd64.gz
gunzip cheat-linux-amd64.gz
chmod +x cheat-linux-amd64
sudo mv cheat-linux-amd64 /usr/local/bin/cheat
cd ~

echo 'export EDITOR=nano' >> ~/.bashrc   # cheat opens sheets in $EDITOR
exec bash                        # type it on its own, not in a paste

cheat                            # first run: answer Y to both prompts
```

Expected prompts on the first run (confirm the wording in the pre-class check):

- "A config file was not found. Would you like to create one now? [Y/n]" → **Y**
- "Would you like to download the community cheatsheets? [Y/n]" → **Y**

Then check:

```bash
# List the cheatpaths (community and personal):
cheat -d
# This should say nano. If it doesn't, fix it with nano:
grep '^editor' ~/.config/cheat/conf.yml
```

**Talking point (1 min):** "We just installed software by downloading a file from the internet and running it with sudo. In November we learned apt checks signatures. This download had no signature check. That's a trade-off, so do it only from a project you trust."

### Block 4 - cheat demo and your first personal sheet (0:45-1:00)

```bash
cheat tar                # a community sheet
cheat -l | head          # list sheets: name, file, tags
cheat -s column          # search inside every sheet for "column"
cheat -c find            # -c adds color
```

**Your first personal sheet:**

```bash
cheat -e cdc             # creates your personal cdc sheet and opens nano
```

Have them type this, then save (Ctrl+O, Enter) and exit (Ctrl+X):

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

```bash
cheat cdc                # read it back
cheat -t cdc             # list sheets with the cdc tag
```

Say: "If you `cheat -e` a **community** sheet, like `cheat -e find`, cheat copies it into your personal folder and opens the copy, with all the community content still in it. From then on `cheat find` shows only *your* copy. So you can add notes to anyone's sheet. For the rest of today, whenever you see the 📌 pin, add that command to your `cdc` sheet."

Demo it:

```bash
cheat -e find                # add a note below any --- header, save, exit
cheat find                   # shows your copy
cheat -p community find      # the original is still there
cheat -l | grep '^find'      # both files are listed
```

**How to edit a copied sheet:**

- **Keep the community content.** If you delete it, plain `cheat find` won't show it anymore.
- **Put your notes at the top** under a marker like `# ---- my notes ----`. Your own lines are the ones you'll want first, and the marker shows later which lines are yours. If the sheet starts with a `---` header block, put your notes *below* it. That block has to stay at the very top.
- **Trim lines you'll never use.** A sheet is most useful when it's short and in your words. You can always see the original with `cheat -p community find`.
- **Your copy is a snapshot.** If the community sheet gets updated later, your copy won't change. To start over from the newer version, save your notes, delete your copy, and run `cheat -e find` again.

**Stretch alternative:** Leave the community sheets alone and keep all your own notes in separate sheets like `cdc` or `find-notes`. The community sheets stay up to date, and `cheat -s find` searches across all of them.

(Tested with cheat 5.1.0 on Ubuntu 24.04: `-e` on a read-only sheet copies it to the personal path, and the personal copy shadows the community one.)

**Stretch:** Have the maven install **navi** (interactive, fzf-based, with fill-in-the-blank variables) or try tealdeer's custom pages. Have them report back next week on which one they'd use in a competition.

### Break (1:00-1:05)

---

### Block 5 - Build filter-files.sh (1:05-1:50)

Say: "Today we're writing a script that asks for a filter string, asks how to sort, and then shows the matching files with each name's length and vowel count. We'll build it in six stages and run it after every stage. Professionals build scripts the same way: small steps, and test every one."

**Setup: a sandbox with test files (2 min)**

```bash
mkdir -p ~/filter-lab && cd ~/filter-lab
touch apple.txt banana.md cherry.sh queue.txt xyz.log Zebra.TXT \
      "my notes.txt" aeiou-aeiou.txt rhythm.txt .hidden-file.txt
mkdir folder.txt         # a DIRECTORY with a file-like name
nano filter-files.sh
```

Each test file is there for a reason. `"my notes.txt"` has a space, `rhythm.txt` has 0 vowels, `Zebra.TXT` tests upper case, `.hidden-file.txt` is hidden, and `folder.txt` isn't a file at all.

#### Stage 1 - Skeleton (5 min)

```bash
#!/bin/bash

echo ""
echo "Welcome to $(basename "$0")! Thanks for stopping by."
echo ""
```

```bash
chmod +x filter-files.sh
./filter-files.sh
```

- `#!/bin/bash` (the "shebang") tells Linux which program runs this file.
- `$0` is how the script was called (`./filter-files.sh`). `basename` strips the folder part.
- 📌 `chmod +x file` makes a file executable. `./file` runs a program from the current folder.

#### Stage 2 - Ask for a filter and find matching files (7 min)

**Say it out loud here:** "From now on, every stage is: `nano filter-files.sh`, make the change, save, exit, then `./filter-files.sh`." Otherwise beginners paste snippets at the `$` prompt. A pasted `read` waits for input, and a pasted `select` opens a live menu.

Add this below the welcome:

```bash
read -r -p "What string should be used to filter the files? " response
filter="*${response}*"
find . -maxdepth 1 -type f -iname "$filter"
```

Have them try `txt`, `TXT`, `an`, and just Enter.

- `-maxdepth 1` means this folder only, not subfolders. `-type f` means files only, so `folder.txt` disappears. `-iname` matches the name without caring about case.
- Notice that `find` shows `.hidden-file.txt`, which `ls` would hide.
- **Quoting demo:** Remove the quotes around `$filter` and search for `txt`. Bash expands `*txt*` into the matching filenames *before* `find` runs, and `find` complains. Put the quotes back. Rule: **always quote your variables.**
- **Discussion:** Pressing Enter gives the filter `**`, so every file matches. Is that a bug or a feature? (The original spec listed it as a bug. Let the class decide what it *should* do.)
- 📌 `find . -maxdepth 1 -type f -iname "*text*"`
- 📌 `read -r -p "Prompt: " var`

#### Stage 3 - Information about each file (8 min)

Replace the `find` line with:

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

Build the vowel counter at the prompt first, one pipe at a time:

```bash
echo "banana" | grep -io '[aeiou]'           # one vowel per line
echo "banana" | grep -io '[aeiou]' | wc -l   # count the lines: 3
```

- `$( ... )` runs a command and captures its output.
- `[[ -n "$files" ]]` asks whether the variable is **n**ot empty.
- `while read -r file` reads one line at a time. It handles `my notes.txt` correctly, which a `for` loop wouldn't.
- 📌 `grep -o` prints only the matching part, one match per line. `grep -i` ignores case.
- 📌 `wc -l` counts lines.
- 📌 `${#var}` gives the length of a variable.

#### Stage 4 - A temp file, sorting, and neat columns (8 min)

Add at the **top** (under the shebang):

```bash
tmpfile="$(mktemp)"
trap 'rm -f "$tmpfile"' EXIT    # delete the temp file however the script ends
# The one printable character a filename can't contain:
delimiter='/'
```

Replace the loop's `echo` line **and the `done` under it** with this. Students who replace only the `echo` line end up with two `done`s and a syntax error:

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

- **Why `/` as the delimiter?** `/` is the one printable character a filename can't contain, so it can never be confused with part of a name. That's also why `my notes.txt` doesn't get split at the space.
- **Why a temp file instead of a variable?** Show this at the prompt:

  ```bash
  count=0
  printf 'a\nb\nc\n' | while read -r x; do count=$((count+1)); done
  echo $count
  ```

  It prints **0**. The part after a `|` runs in a **subshell**, a copy of bash, so changes to variables inside the loop disappear when it ends. A file outlives the subshell.
- **`sort -t / -k2,2n`** (have the maven explain it): `-t /` splits fields on `/`, and `-k2,2n` sorts on field 2 *only*, as a number. Without `n`, `10` sorts before `9`. *Note:* the original script used `-k 2h`, which means "from field 2 to the end of the line, human-numeric". That works by luck, because number parsing stops at the next `/`. `-k2,2n` says what we mean.
- `( ... ) | column` groups three commands so one pipe takes all their output, header included.
- `line+="..."` adds text to the end of a variable. We build the line in two pieces so no line of code is wider than 80 characters, which is the limit in Google's shell style guide.
- 📌 `sort -t ',' -k2,2n file`: sort a CSV by column 2 as numbers.
- 📌 `column -t -s ','` lines text up into a table.
- 📌 `mktemp` makes a safe temp file. `trap '...' EXIT` runs cleanup when the script exits.
- 📌 `var+="more text"` appends to a variable.

#### Stage 5 - A sort menu with select (7 min)

Add this after the `filter=` line, and change `-k2,2n` in the `sort` line to `-k "$sort_key"`:

```bash
PS3="Enter the number next to your choice: "    # (move this line to the top)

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

- `select` builds a numbered menu for you. `PS3` is its prompt. A bad number leaves `$opt` empty, which is how we spot it.
- `select` loops forever until `break`.
- **Sorting surprise:** Sort by Filename and look where `Zebra.TXT` lands. The order depends on the **locale**. Try `LC_ALL=C ./filter-files.sh`: in the C locale, capital letters sort before lowercase.
- 📌 `select x in "A" "B"; do ...; break; done` makes a quick menu.
- 📌 `case "$x" in pattern) ... ;; esac`

#### Stage 6 - Run again? (5 min; cut first if short on time)

Wrap everything from `read` **through the `fi`** that ends the if/else in `while true; do ... done`, and indent the inside 4 spaces. (Stopping the wrap at the end of the table, before `else`, is a syntax error.) Inside it, empty the temp file just before the `while read` loop, and add the "run again" menu just before the final `done`:

```bash
    : > "$tmpfile"    # empty the temp file so it doesn't grow on each pass
```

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

- `: > file` empties a file. Without it, the second run would show the first run's files too.
- `break` inside the `case` leaves the `select`, not the `while`. `exit 0` ends the whole script, and the `trap` still cleans up.
- **Gotcha demo:** The original used `while [[ true ]]`. Try `[[ false ]] && echo "false is true?!"`. It prints! `[[ word ]]` only asks "is this string non-empty?" Use `while true` instead, which runs the `true` command.
- 📌 `[[ false ]]` is TRUE (a non-empty string). Use `while true; do`.

**Stretch (maven):**

- Filenames can legally contain a newline. Break the script with `touch $'two\nlines.txt'`, then fix it with `find -print0` and `while IFS= read -r -d '' file`.
- Add a "Reverse order" option (`sort -r`).
- Accept the filter as a command-line argument (`$1`) and only prompt if it's missing.

### Block 6 - Wrap-up (1:50-2:00)

Have them run `cheat cdc` and count their 📌 entries. Five or more is the goal.

**Exit check (answers out loud or in chat):**

1. What does `tldr` give you that `man` doesn't? What does `man` give you that `tldr` doesn't?
2. Where do your personal cheat sheets live, and how do you make a new one?
3. Why does `filter-files.sh` write to a temp file instead of saving the results in a variable inside the `while` loop?

**Homework:**

- Add 5 more commands you use often to your `cdc` sheet.
- Finish Stage 6 if we didn't get to it. Then decide what an empty filter *should* do, and make the script do it.

---

## Appendix A - Finished filter-files.sh

This version was tested on Ubuntu 24.04 (WSL). It's also saved as `source/filter-files.sh`.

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

## Appendix B - What changed from your filter-files.sh

| Original | Now | Why |
| --- | --- | --- |
| `sort -k 2h` / `3h` | `-k2,2n` / `3,3n` | Says "this field only, as a number". `2h` worked by luck. |
| `sort -k 1` | `-k1,1` | Same idea, for the filename field. |
| `while [[ true ]]` | `while true` | `[[ false ]]` is also true. |
| `=~ (Filename\|...)` check | `[[ -n "$opt" ]]` | A bad choice leaves `$opt` empty. Simpler. |
| `if/elif` + `fortune` fallback | `case` | `fortune` isn't installed by default. `case` is a good cheat-sheet item. |
| `rm -f $tmpfile` each pass | `: > "$tmpfile"` + `trap ... EXIT` | Empties the file instead of deleting it, and cleans up when the script exits. |
| `echo $sort_key "<<<----"`, `echo "$opt"` | removed | Leftover debug output. |
| Long `echo` lines, `FilenameLength`/`FilenameVowelCount` headers | Line built in two pieces with `+=`, headers `Length`/`Vowels`, shorter error message | Keeps every line within 80 characters (Google shell style guide). |
| `echo -e "$files"`, `read -p`, `$(basename ${0})` | `echo`, `read -r -p`, `"$0"` | No `-e` needed. `-r` keeps backslashes. Always quote. |
