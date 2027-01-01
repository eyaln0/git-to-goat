![A white goat with round glasses stands on a mountain of keyboards and screens, and chews a page of code while the sheep watch](assets/goat.webp)

# 🐐 git-to-goat

**Your git, but with horns.** Same commands, more attitude: 9 moods, 11 ranks, zero commits eaten. So far.

```text
$ goat commit -m "Fix login"
🐐 goat · Chewed, swallowed, saved
[main 4f1c2ab] Fix login

$ git status
🐐 Psst. It's `goat status` now.
On branch main
nothing to commit, working tree clean

$ git status
🐐 Git? Never heard of it.
```

`goat` runs the real git with exactly the same options. If you type `git` out of habit, it still works. The goat just has feelings about it.

## Why?

**Because 2027 is the Year of the Goat.** It starts on February 6, and it's a Fire Goat, which comes only once in 60 years. Some people translate it as the Year of the Sheep. We don't talk to those people.

Also, look at the facts:

| | git | goat |
|---|---|---|
| Meaning | An annoying, foolish person (British slang) | Greatest Of All Time |
| Climbs trees | No | [Yes, really](https://en.wikipedia.org/wiki/Argania) |
| Jumps between branches | Only if you committed first | Always |
| Cares about you | No | No, but loudly |
| Eats your homework | `git reset --hard` | Also yes |

You type this word about 20 times a day. Choose who you want to spend your life with.

## Install

You need git, bash 4.3 or newer, and a fence.

```bash
git clone https://github.com/eyaln0/git-to-goat.git
cd git-to-goat
./install.sh
```

Open a new terminal and type `goat status`. That `git clone` was the last time you typed git. (It wasn't. The goat will count.)

| Command | What it does |
|---|---|
| `./install.sh` | One goat, only for you. No root needed |
| `sudo ./install.sh --system` | A goat for every user on the computer. Tell them first, or enjoy the questions |
| `./install.sh --no-reminder` | A shy goat: you get `goat`, and a typed `git` stays silent |
| `./install.sh --uninstall` | The goat leaves. It will remember this (add `--system` if you installed it that way) |

## The moods

Every time you type `git`, the goat takes it personally. It forgives you every morning, because goats have a short memory and a long day.

| `git` typed today | The goat is | For example |
|---|---|---|
| 1 | Polite | Good morning! You meant `goat status`, right? |
| 2–3 | Pretending not to hear | That's a funny way to spell goat. |
| 4–6 | Suspicious | I'm watching your keyboard. |
| 7–10 | Hungry | I ate your TODO list. You're welcome. |
| 11–15 | Hurt | I'm not crying. It's the hay. |
| 16–20 | Stubborn | I'm not moving until you say goat. |
| 21–30 | Dramatic | Tell my kids I tried. |
| 31–45 | Official | HR (Herd Resources) would like a word. |
| 46+ | At peace | You'll see. We hope you won't. |

Some commands have their own jokes. Try `git blame`. You already know who did it.

## The ranks

Every `goat` command you type counts. Everybody starts as a **Newborn Kid**, also the CTO. At about 20 commands a day, it takes a year to become the **G.O.A.T.**

```text
🐐 Promoted to Tree Goat! You climb branches now. Real ones and git ones. (next: Alpine Goat at 900)
```

<details>
<summary>Show all 11 ranks (spoilers! A real goat would climb there alone)</summary>

| `goat` commands | Rank | In the office, you are |
|---|---|---|
| 1 | Newborn Kid | Looking for the coffee machine |
| 25 | Goatling | Able to exit vim |
| 100 | Pygmy Goat | Small, but already in every meeting |
| 250 | Fainting Goat | Fine until somebody says "merge conflict" |
| 500 | Tree Goat | On 14 branches at the same time |
| 900 | Alpine Goat | Above all this |
| 1,400 | Mountain Goat | Rebasing on Friday at 16:55 |
| 2,000 | Ibex | Walking up walls. On purpose |
| 2,800 | Markhor | The one they call when it's on fire |
| 3,800 | Capricorn | Mostly a legend |
| 5,000 | **G.O.A.T.** | Allowed to say "works on my mountain" |

Every further 5,000 commands add a ⭐. At that point, please go outside and touch some grass. Then eat it.

</details>

The same command twice within 10 seconds counts once. We know what you were going to do with the ↑ key.

## Raise your own goat

Don't like our jokes? Neither does the goat. Every line it says is in one text file: [goat.conf](share/git-to-goat/goat.conf). Copy it to `~/.goat/goat.conf` and change what you like.

Here is a pirate goat:

```text
[ranks]
# number of goat commands | name | message
1    | Deck Goat    | Start scrubbing.
1000 | Captain Goat | The ship is yours. Most of it is eaten.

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
commit       | Buried with the treasure
default      | Arr-meeeh
```

The rules of the farm:

- **Keep only the sections you change.** The others stay as they are.
- **Repeat a number or a command** to give it more lines. The goat picks one at random and never says the same mood twice in a row, unless it has only one.
- **`@CMD` and `@N`** become the command and today's count, in moods and jokes.
- **Changes work from the next command.** No restart, no build, no YAML.
- **A line with a mistake is skipped.** We assume somebody ate it.
- **The highest rank gives the ⭐,** if it is 100 or more.

For a whole team, put the file in `/etc/git-to-goat/goat.conf`. If you also have your own, yours wins. Goats don't do hierarchy.

Made a good one? Send a pull request with your theme. Wanted: office goat, Shakespeare goat, goat who just discovered Rust.

## Is it safe?

Yes. This is the only part of the README where the goat is not allowed to speak.

- **Your git is not changed.** goat only calls it, once per command. This is tested, because a double `push` is not funny.
- **Scripts, cron jobs, pipes and editors** get plain git with no goat lines.
- **Exit codes and options** pass through unchanged.
- **Nothing is sent anywhere.** Two small counters live in `~/.goat`, and your `goat.conf` is only read as text, never run.
- **Root** sees no reminder and collects no ranks. Root has enough problems.
- **It's quick.** It adds about 0.01 seconds to a command.

The installer adds one line to your `~/.bashrc` (or the system bashrc with `--system`), keeps a copy of the file next to it, and removes the line again on uninstall.

The goat is allowed to speak again. 🐐 *Meeeh.*

## Questions people ask the goat

### 🙋 Can I make it stop?

🐐 Put `export GOAT_QUIET=1` in your `~/.bashrc`. I will look at you in silence. That's worse.

### 🙋 Does `goat push --force` work?

🐐 Yes. That's the problem with it.

### 🙋 Does it work on my computer?

🐐 If it has git and bash 4.3 or newer, it should. I live almost anywhere:

- **Linux:** yes, this is my natural habitat.
- **Mac:** install a newer bash first. The built-in one is older than my grandfather.
- **zsh, fish and other shells:** `goat` works, but I can't hear you type `git` there yet.

### 🙋 Something is broken. What do I do?

🐐 It wasn't me. Open an issue, and please describe my face when it happened. Pull requests are welcome too.

### 🙋 I already have another tool called `goat`. What now?

🐐 There are several of us. The installer will find it, stop and change nothing. Two goats, one bridge.

### 🙋 Is there AI in it?

🐐 No. I'm about 150 lines of bash and a list of jokes. Like most things.

### 🙋 Should I use this at work?

🐐 They do. Nobody has been fired yet.

## Reviews

> ⭐⭐⭐⭐⭐ Ate the manual. Would eat again.
> 
> — *A goat*

> ⭐ Not enough sheep.
> 
> — *A sheep*

> ⭐⭐⭐⭐⭐ He typed "goat" 5,000 times. He doesn't call anymore, but he's so proud.
> 
> — *Somebody's mother, also a goat*

## Tests

```bash
bash test/test.sh
```

The tests run in a temporary home folder and need the `script` command (package `util-linux` or `bsdutils`). No goats were harmed. One was promoted 11 times and is now impossible to talk to.

## License

[MIT](LICENSE). Do what you want with it. The goat will.

Made by Eyal for MindCRM 🐐

This is a joke project, not connected to the Git project. We love git. The goat doesn't.
