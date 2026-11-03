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

## Handy commands
| Command | What it does |
|---|---|
| `lesson` | list all missions |
| `lesson 3` | read mission 3 |
| `bash ~/tools/check.sh 3` | check your work on mission 3 |
| `bash ~/tools/submit.sh part1` | package your work for your instructor (you'll need your class code) |

## The course
- **Part 1 — Foundations**: Missions 1–6 and Boss 1
- **Part 2 — Operations & Defense**: released later; you'll run `sudo bash start.sh part2`

Questions? Ask your instructor.
