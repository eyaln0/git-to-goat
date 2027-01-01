# 🐐 git-to-goat

**Replace git with goat.** Same commands, more attitude: 9 moods, 11 ranks, zero commits lost.

```text
$ goat commit -m "Fix login"
🐐 goat · Chewed, swallowed, saved
[main 4f1c2ab] Fix login

$ git status
🐐 Psst. It's `goat status` now.
On branch main
nothing to commit, working tree clean
```

`goat` runs the real git with exactly the same options. If you type `git` out of habit, it still works, but the goat has something to say about it.

## Why goat?

**Because 2027 is the Year of the Goat.** In the Chinese zodiac it starts on February 6, 2027. Some people translate it as the Year of the Sheep. We don't talk to those people.

It was also time for a better name:

- In British slang, a **git** is an annoying, foolish person.
- A **GOAT** is the Greatest Of All Time.

You type this word about 20 times a day. Which one would you rather call for help?

And goats are natural developers. They climb trees, jump between branches, eat everything in the repo and never admit they are stuck.

So our team made a New Year's resolution: in 2027, we goat. Old habits are strong, so the goat reminds us. Politely, at first.

## Install

You need Linux, git and bash 4.3 or newer.

```bash
git clone https://github.com/eyaln0/git-to-goat.git
cd git-to-goat
./install.sh
```

Open a new terminal and type `goat status`. That was your last `git` command. Probably.

| Command | What it does |
|---|---|
| `./install.sh` | Installs it only for you, no root needed |
| `sudo ./install.sh --system` | Installs it for every user on the computer |
| `./install.sh --no-reminder` | Only the `goat` command; a typed `git` stays silent |
| `./install.sh --uninstall` | Removes it (add `--system` if you installed it that way) |

## The moods

The more you type `git` in one day, the less polite the goat gets. It forgives you every morning.

| `git` typed today | The goat is |
|---|---|
| 1 | Polite |
| 2–3 | Pretending not to hear |
| 4–6 | Suspicious |
| 7–10 | Hungry |
| 11–15 | Hurt |
| 16–20 | Stubborn |
| 21–30 | Dramatic |
| 31–45 | Official |
| 46+ | At peace |

Some commands have their own jokes. Try `git blame`.

## The ranks

Every `goat` command you type counts. At about 20 commands a day, the top takes a year.

<details>
<summary>Show all 11 ranks (spoilers)</summary>

| `goat` commands | Rank |
|---|---|
| 1 | Newborn Kid |
| 25 | Goatling |
| 100 | Pygmy Goat |
| 250 | Fainting Goat |
| 500 | Tree Goat |
| 900 | Alpine Goat |
| 1,400 | Mountain Goat |
| 2,000 | Ibex |
| 2,800 | Markhor |
| 3,800 | Capricorn |
| 5,000 | **G.O.A.T.** |

Every further 5,000 commands add a ⭐.

</details>

## Make your own goat

All the lines live in one text file. Copy [goat.conf](share/git-to-goat/goat.conf) to `~/.goat/goat.conf` and change what you like:

```text
[ranks]
# number of goat commands | name | message
1    | Intern Goat | Your badge is edible.
1000 | Chief Goat  | The mountain is yours.

[moods]
# up to this many typed git commands a day | what the goat says
5    | Arr! It be `@CMD` now.
5    | Walk the plank, or type goat.
max  | @N times? To the sharks!

[jokes]
# typed git command | joke, shown instead of the mood about 1 time in 3
push --force | Brave. Very brave.

[replies]
# goat command | the line above its result
commit       | Chewed, swallowed, saved
default      | Meeeh
```

- **Keep only the sections you change.** The others stay built-in.
- **Repeat a number or a command** to give it more lines. The goat picks one at random.
- **`@CMD` and `@N`** become the command and today's count, in moods and jokes.
- **A change works from the next command.** Lines with a mistake are skipped.
- **The highest rank gives a ⭐** each time you type that many commands again, if it is 100 or more.

For the whole team, put the file in `/etc/git-to-goat/goat.conf`. A section in your own file wins over the team's.

Made a good one? Send a pull request with your theme. Pirate goats are welcome.

## Is it safe?

- **Your git is not changed.** goat only calls it.
- **Scripts, cron jobs, pipes and editors** get plain git with no goat lines.
- **Exit codes and options** pass through unchanged.
- **Nothing is sent anywhere.** Two small counters live in `~/.goat`, and your `goat.conf` is only read as text, never run.
- **Root** sees no reminder and collects no ranks. Root has enough problems.

The installer adds one line to your `~/.bashrc` (or the system bashrc with `--system`), keeps a copy of the file next to it, and removes the line again on uninstall.

Need some quiet? Put `export GOAT_QUIET=1` in your `~/.bashrc`.

## Good to know

- Tested on Debian 11 with bash 5.1. Other Linux systems should work; please open an issue if yours doesn't.
- On a Mac, the built-in bash is too old and zsh is not supported yet. Pull requests are welcome.
- Other tools are also called `goat`. If you have one, the installer stops and changes nothing.

## Tests

```bash
bash test/test.sh
```

The tests run in a temporary home folder and need the `script` command (package `util-linux` or `bsdutils`).

## License

[MIT](LICENSE). Made by Eyal for MindCRM 🐐

This is a joke project, not connected to the Git project. We love git. The goat doesn't.
