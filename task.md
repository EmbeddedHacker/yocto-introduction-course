# Homework — The Linux Kernel

> **Lesson:** The Linux Kernel (L4) · **Board:** Raspberry Pi 4
> **Effort:** ~1 h of hands-on work + **15 min to 2 h of build time** (~120 min of CPU time, so it
> depends entirely on your core count). Start the build early and come back to it.

---

## The goal

> ## Build your own Linux kernel for the Raspberry Pi 4, boot it on the board, and prove the running kernel is the one *you* compiled.

That's it. **This document does not tell you the exact commands** — it tells you what has to be
true at the end, and points you at the places where the answers live. Finding your way there *is*
the exercise; the step-by-step walkthrough is published after the deadline.

**Your assigned kernel branch/tag:** `_______________` *(handed out with this assignment — everyone
gets a slightly different one, so no two kernels should be identical.)*

---

## Before you start

You will need:

- The **bootable SD card with your own U-Boot** from the bootloader homework. This exercise builds
  directly on it — you are replacing what U-Boot loads.
- A **serial console** on the RPi4 (USB-TTL adapter on the header pins). We covered this in the
  lesson: without it you cannot see the kernel boot, and you will be debugging blind.
- A prepared Linux host — cross-toolchain and kernel build dependencies.
  👉 **[`system-setup.md`](../system-setup.md)** *(do this first. The **course Docker image** described
  there already has everything; missing host packages are the single most common source of confusing
  failures)*. Kernel-specific notes: [mini-guide](./guide-host-setup.md).

---

## What to hand in

| # | Deliverable | Why we ask |
|---|---|---|
| 1 | Output of **`uname -a`** from the running board | Shows the kernel version *and* your personal marker (see checkpoint 3) |
| 2 | Output of **`cat /proc/version`** | Shows which **compiler** built it and **when** |
| 3 | Output of **`cat /proc/cmdline`** | Shows the command line that actually took effect |
| 4 | Your **serial boot log** — from the first line to the shell prompt | This is the evidence it really booted |
| 5 | **`sha256sum`** of your `Image` (attach the `Image` too if the platform allows) | Identifies your build |
| 6 | A short **`notes.md`**: which tree + commit you used, what you changed, what broke and how you fixed it | The most interesting part to us — see "How this is assessed" |

---

## The task, as checkpoints

Work through these in order. Each one is a *question to answer*, not a command to copy.

### 1. Get the right source

- Which kernel tree does a Raspberry Pi 4 need — **mainline** or the **vendor/downstream** tree? Why?
  *(Lesson slide: "Which kernel? Mainline vs vendor".)*
- Check out **your assigned branch/tag** from above.
- 💡 The Raspberry Pi documentation has a page on building the kernel. Find it. It is the single most
  useful page for this homework.

### 2. Configure it for *this* board

- There is a ready-made baseline config for the Pi 4 in `arch/arm64/configs/`. Which file is it, and
  what does `make <that>` actually produce?
- Open the configuration menu and **look around** — do not change things at random.
- ❓ How would you *verify* your configuration actually applied, before spending an hour compiling?

### 3. Make it identifiably **yours** 🔑

- There is a config symbol whose whole job is to **append a string to the kernel version**. Find it
  in the menu — remember `/` searches by symbol name and shows you help, dependencies and location.
- ⚠️ **It already has a value.** Look at what the defconfig put there before you touch it, and note
  that the symbol is a plain string — setting it *replaces* what's there rather than adding to it.
  Keep what was there and extend it, e.g. `…-yourname`.
- ✅ Done right, `uname -r` on the booted board ends with your string. **This is how we tell your
  kernel apart from everyone else's — the homework is not complete without it.**

### 4. Cross-compile

- Your laptop is x86; the Pi is arm64. Which **two variables** must `make` know about, and what are
  their values? *(Lesson slide: "Compiling: cross-compiling for the RPi4".)*
- One build produces **three** kinds of deliverable. What are they, and where does each land in the
  tree?
- ❓ How do you confirm the file you produced is an arm64 kernel and not an x86 one — *without*
  booting it? (Hint: one command, and it is in the lesson.)

### 5. Deploy to the card

- Your card has two partitions. Which artifact belongs on which, and **why** does the boot partition
  have to be FAT?
- The modules you just built also have to reach the root filesystem. There is a make target for
  that, and it takes a variable telling it *where* to install. Find both.
- ⚠️ Modules and kernel must come from the **same build** — mismatched modules refuse to load.

### 6. Boot it and capture the evidence

- Interrupt U-Boot, load your kernel and your device tree, set the kernel command line so the kernel
  knows **where the console is** and **where the root filesystem is**, and boot.
- Capture the whole serial log.
- Then, on the running board, collect the outputs listed in **What to hand in**.

---

## Stretch goal (optional, recommended)

**Make the boot measurably slower, then explain why.**

Change the **baud rate** of the console in your kernel command line to `9600` (remember to change
your terminal program to match, or you will just see garbage). Reboot and time it against `115200`.

- How much slower was it? Why should the *console* speed affect *boot* time at all?
- What would you do about it on a production device that must keep its logs?

---

## How you'll know it worked

- `uname -r` ends with **your** marker string from checkpoint 3.
- `/proc/version` shows **your** build date and the cross-compiler you used.
- The board reaches a shell over the serial console.
- `dmesg | head` shows the command line you set.

---

## Common pitfalls

| Symptom | Likely cause |
|---|---|
| Weird, unrelated compile errors early on | **Missing host packages.** The build often fails somewhere random instead of saying what's absent → see [`system-setup.md`](../system-setup.md) §6 |
| Build succeeds but the result won't boot | You built for the **wrong architecture** — the two `make` variables were not set (check with `file`) |
| Nothing at all on the serial console | Baud mismatch, TX/RX not crossed, or the Pi's Bluetooth is holding the good UART — all covered in the lesson |
| Boots, then `Kernel panic: VFS: Unable to mount root fs` | `root=` points at the wrong partition, or you forgot `rootwait` — **on QEMU it usually just means you passed no rootfs or initramfs at all** |
| Modules won't load: "version magic" / "invalid module format" | Modules are from a **different build** than the running kernel |
| `modprobe` on the board: module not found (but `insmod` works) | `depmod` never ran — the host was missing `kmod`, and `modules_install` **exited 0 anyway**. See [`system-setup.md`](../system-setup.md) |
| `uname -r` has no personal marker | Checkpoint 3 was skipped, or the config was regenerated afterwards and overwrote it |
| `uname -r` lost its `-v8` | `CONFIG_LOCALVERSION` **replaces**, it doesn't append — you overwrote the `-v8` the defconfig set |

---

## No Raspberry Pi 4 on hand?

You can still do most of this, and you do **not** need a second kernel — the `bcm2711_defconfig`
kernel you build in checkpoint 4 boots fine under `qemu-system-aarch64` on the **`virt`** machine.
Stay on the one tree; the modules lesson will need it.

⚠️ **Use `virt`, not `raspi4b`, even though you built a Pi kernel.** QEMU does have a `raspi4b`
machine, and your kernel boots on it — but its console is **output-only**: nothing you type reaches
the guest, so you can never run `uname -a` for checkpoint 6. `virt` takes input. (Measured, on QEMU
11.0.3 and 11.1.0.)

Two things to work out, because they are not obvious:

- **`-kernel` on its own is not enough.** With no root filesystem the kernel panics before userspace,
  and checkpoint 6 wants `uname -a` / `/proc/version` / `/proc/cmdline` from a *running* system. What
  is the smallest thing you can give it to run? *(Hint: it is a single `-` option, and the answer
  starts with a statically-linked busybox.)*
- **Which console?** `virt` is not a Pi, so the device-tree alias you'd use on the board doesn't
  exist there.

Don't fight `-M raspi4b`. It exists, but QEMU disables PCIe, the RNG, the thermal sensor and the
ethernet, the SD controller doesn't come up, and getting any output at all needs an `earlycon` plus a
UART that isn't the one you'd expect. `virt` reaches the same place with none of it.

⚠️ **The stretch goal is hardware-only.** QEMU doesn't emulate UART baud timing, so 9600 and 115200
boot in exactly the same time. Reason it out on paper instead and say so.

You still practise *configure → cross-compile → boot → prove it's yours*, and checkpoints 1–4 and 6
all apply. Say so in your `notes.md` — you are not penalised for it. What you will miss is the
Pi-specific DTB and deployment path (checkpoint 5).

---

## How this is assessed

We are **not** grading you on whether the compile succeeded on the first try. We are looking at:

- Did the kernel boot, and is it demonstrably **yours**?
- **Your `notes.md`** — what you tried, what broke, how you worked it out. A build that fought you
  and that you understood is worth more than a clean one you copied.

If you follow the lesson and the pointers here, this is doable. **If you get properly stuck, bring
the question to the next session** — we open with exactly these, and the full walkthrough is
published afterwards so you can compare it against what you did.
