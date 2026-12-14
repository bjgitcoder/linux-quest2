# 🐧 Linux Quest — PenguinForge Inc.

You've just been hired as a junior sysadmin at a scrappy open-source startup. The servers are a mess, the old admin quit, and the CEO needs everything running by Friday. Learn Linux by doing real jobs on a real Ubuntu machine.

## What you need
- An **Ubuntu 22.04 LTS** virtual machine (VirtualBox, VMware, UTM, or similar) with internet access
- About 2 GB of free disk space

> ⚠️ **Use a disposable VM, never your everyday computer.** The lab creates users, changes system files and, in the boss missions, simulates a break-in.

## Get started (3 steps)

Inside your Ubuntu VM, open a terminal and run:

```bash
git clone https://github.com/bjgitcoder/linux-quest2.git
cd linux-quest2
sudo bash start.sh
```
*(No `git`? Run `sudo apt install -y git` first — or download the ZIP from the green **Code** button, unzip it, and run `sudo bash start.sh` inside the folder.)*

When it finishes, follow the box it prints:

```bash
su - student          # password: penguin2026
lesson 1              # your first mission
```

That's it. Everything else is in the lessons.

## Starting Part 2
Part 2 is a separate lab. In your VM terminal:

```bash
cd linux-quest2        # the folder you cloned earlier (clone it again if you no longer have it)
git pull               # get the Part 2 files
sudo bash start.sh part2
su - student           # password: penguin2026
lesson 7               # Part 2 starts at Mission 7
```
You do **not** need to have finished Part 1. If your Part 1 work is on this VM and you submitted it, Part 2 keeps it. If not, Part 2 builds the correct starting point for you automatically. When you're done: `bash ~/tools/submit.sh part2` and upload the file it creates.


## How to work through a mission
1. `lesson 1` opens the mission in a reader (arrow keys / space bar to scroll).
2. Press **`q`** to close it. You can't type commands while it is open.
3. Do the tasks, running the commands the mission describes.
4. Run `lesson 1` again any time to re-read it.
5. Run `bash ~/tools/check.sh 1` to check your work. ✔ means done, ✘ means not yet. Fix and re-run as often as you like; it never costs points.

**Tip:** keep the lesson open in one terminal window or tab and work in a second one. Or run `lesson 1 | cat` to print the whole mission.

## Handy commands
| Command | What it does |
|---|---|
| `lesson` | list all missions |
| `lesson 3` | read mission 3 |
| `bash ~/tools/check.sh 3` | check your work on mission 3 |
| `bash ~/tools/submit.sh part1` | package your work for your instructor (you'll need your class code) |

## The course
- **Part 1 — Foundations**: Missions 1–6 and Boss 1
- **Part 2 — Operations & Defense**: run `sudo bash start.sh part2` when your instructor says it's time. You do not have to finish Part 1 first. Part 2 builds the correct starting point for you.

Questions? Ask your instructor.
