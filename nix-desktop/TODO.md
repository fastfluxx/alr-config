# TODO

Outstanding work on the `nix-desktop` tree. Paths are relative to this
directory. Completed items are removed rather than ticked -- `git log` is the
record of what was done and why.

Two decisions are settled and deliberately *not* listed here as work, because
each is documented at the code site that would otherwise invite redoing it:
alr-game's NVIDIA driver is pinned by hand for a Pascal card
(`alr-game/nixos/configuration.nix`), and store cleanup stays manual with no
`nix.gc` timer (`common/nixos/nix.nix`).

## Pending on the machines

None of this is a code change -- it is work the repo cannot do for itself.
State recorded 2026-08-20; re-checked on alr-work 2026-12-10 (now running a
nixpkgs 2026-12-06 generation). The lines about the other two hosts are carried
over and not re-checked.

- [ ] **Switch alr-home and alr-game.** alr-work is switched and current. As
  of 2026-08-20 the other two hosts had had nothing since the ssh migration;
  not re-checked since. `nixos-rebuild switch --flake .`

- [ ] **Remove `~/.gitconfig` on each host.** *Re-verified on alr-work
  2026-12-10*: `~/.config/git/config` exists, but `git config --show-origin
  --get user.email` still answers `file:/home/alr/.gitconfig`, and the same
  for `core.excludesFile`. The two files happen to hold identical
  values, so nothing looks wrong -- which is why this can sit indefinitely
  with the declarative identity inert.

- [ ] **Test hyprlock on alr-home before letting it lock by itself.** That
  switch turns the lock screen on for the first time, and hypridle will lock
  the session after 300s idle. If `security.pam.services.hyprlock` is not
  working on that host, a correct password will be refused on a session that
  is already running -- recoverable only by switching VT and killing hyprlock.
  Run `hyprlock` by hand from a terminal straight after switching and confirm
  it unlocks, before walking away.

- [ ] **Decide what happens to `/var/lib/unifi` on alr-game.** `services.unifi`
  was removed from the config, so switching stops the daemon and leaves the
  controller's state directory behind. Nothing deletes it -- keep it if the
  controller may come back elsewhere, otherwise remove it by hand.

- [ ] **Re-test `SUPER + SHIFT + S`.** The region grab was tried on 2026-08-20
  and captured nothing; the fix is in the tree, and alr-work has switched
  since, so it can be tried there now. It is still the one path never
  confirmed working by a human -- window and output modes have been.

- [ ] **Still to look at on alr-work,** now that it is switched. Verified from
  the config rather than by eye, so each still wants a glance:

  - The hyprlock clock should render in JetBrainsMono bold, matching the SDDM
    greeter. *The live `hyprlock.conf` has `font_family=JetBrainsMono Nerd
    Font Bold`*, so only the appearance is unconfirmed.
  - The hyprlock password field should read `Password...` with no visible
    `<i>` tags.
  - `SUPER + 0` should focus workspace 10. *Present in the running
    compositor's bind table*, not just in the generated file.

- [ ] **On alr-home, once switched:** `adb devices` should work. A phone shows
  as `unauthorized` until the "Allow USB debugging?" prompt is accepted on the
  handset; that is the phone's own key confirmation, not a permissions problem.

## Documentation and dead code

- [ ] **README calls alr-home a desktop.** `README.md:4` describes the three
  machines as a work laptop, "a home desktop (`alr-home`)", and a gaming box.
  alr-home drives `eDP-1`, sets `lidOutput = "eDP-1"`, keeps `battery` in its
  waybar modules, and boots LUKS-on-laptop -- it is a laptop. alr-game is the
  only desktop of the three.

- [ ] **`common/home-manager/base.nix` contradicts itself about syntax
  highlighting.** Line 92 sets `syntaxHighlighting.enable` for all three hosts,
  and the comment above it says so. The longer comment at line 118 then says
  highlighting "comes from `programs.zsh.syntaxHighlighting.enable`, which only
  alr-game sets" -- true before the option moved into this file, wrong now, and
  sitting twenty-six lines below the line that disproves it.

- [ ] **Delete `alr-work/nixos/hyprland-changes-configuration.txt`.** Fifty-five
  lines of scratch NixOS config from the Hyprland migration -- the graphics
  stack, SDDM, fonts and `NIXOS_OZONE_WL` block it proposes all shipped in
  `common/nixos/desktop.nix`. Nothing imports it (it is a `.txt`), and it
  contradicts the tree in places, e.g. proposing `plasma6.enable = false`.

## Stale or fragile

- [ ] **alr-game's NVIDIA driver has exactly one source** — the pinned
  580.95.05 is not a version nixpkgs builds, so no binary cache carries it.
  *Verified*: `nix path-info --store https://cache.nixos.org` reports the src
  path as **not valid**; only NVIDIA's CDN has it, and it still answers 200.
  If that URL is retired, alr-game keeps running on the store path it has but
  can no longer rebuild the driver -- a reinstall, or a GC once the path is
  unreferenced, would leave it stranded.

  A hash-verified copy sits in `~/backup/NVIDIA-Linux-x86_64-580.95.05.run` on
  alr-work, which is a copy on one disk, not a backup. To close this: host the
  file somewhere durable and add it to the `fetchurl` call, which takes a
  `urls` list and tries them in order. Note `fetchurl` throws if given both
  `url` and `urls`, so it is a swap, not an addition. The hash is unchanged, so
  it rebuilds nothing.

- [ ] **`common/nixos/nix.nix` still describes Hyprland built from git.**
  `7c3fd62` dropped the `hyprland` flake input, so the compositor now comes
  from `nixpkgs` and is in cache.nixos.org. The comments (lines 6 and 17)
  still say the flake tracks hyprwm/Hyprland from git, and the file still
  adds `hyprland.cachix.org` to `extra-substituters` with its trusted key --
  a cache that should no longer hold anything this flake builds. Either
  remove the substituter and rewrite the comments, or record why it stays.

- [ ] **Rider is disabled on both hosts.** After the 2026-12 flake update,
  nixpkgs marks `rider-2026.2.4` insecure (CVE-2026-111497, CVE-2026-114938;
  NixOS/nixpkgs#590447), which fails `nix flake check`. `pkgs.rider` is
  commented out in both `alr-home/home-manager/home.nix` and
  `alr-work/home-manager/home.nix`, and alr-home also has `jetbrains.jdk`
  commented out. Re-enable once nixpkgs ships a fixed Rider.

- [ ] **The lock screen and greeter backgrounds are two defaults that must
  match.** `local.hyprlock.background` and `local.sddmTheme.background` each
  default to `../../wallpaper/LM-Backgrop.png` independently. The comments in
  both files describe them as deliberately the same file, but setting one on a
  host silently leaves the other behind, and nothing fails when they diverge.
  Either derive one from the other or assert they are equal. (The file itself
  is misspelled -- `Backgrop` for `Backdrop` -- if it is ever worth a rename.)

## Open questions

- [ ] `services.displayManager.defaultSession = "hyprland"` only decides what
  runs when nothing is remembered -- `SessionModel::selectDefaultSession()`
  checks `/var/lib/sddm/state.conf` first. Making it authoritative would mean
  resolving the session in the theme.

- [ ] `networking.nameservers = [ "1.1.1.1" ]` in `common/nixos/base.nix` pins
  one resolver, with no secondary, on all three hosts -- including two laptops
  that roam between networks, one of which carries internal-only names in
  `alr-work/nixos/hosts.nix`. Worth deciding whether that should be a fallback
  rather than an override, and whether a second address belongs alongside it.

- [ ] `waybar.nix` and `ghostty.nix` are the only modules in
  `common/home-manager/` with no `local.<name>.enable` gate -- importing them
  turns them on. Every other module there (hyprlock, hypridle, mako,
  screenshot, hyprland) takes an explicit enable. All three hosts want both
  today, so this costs nothing yet; the question is whether the pattern should
  be uniform.

- [ ] alr-game has no wireless radio and no bluetooth adapter, which is now
  reflected in the config (its waybar modules, and the applet/brightnessctl
  packages that moved to the two laptops). What is left is `networking`:
  `common/nixos/base.nix` enables NetworkManager on all three hosts, which on
  a wired-only box is a daemon and a D-Bus service to manage one static
  ethernet link. It works and it keeps `nmcli` uniform across hosts, so this
  is a question of taste rather than a defect -- but systemd-networkd or plain
  DHCP would be the smaller thing to run there.

- [ ] Dropping `bluetooth` from alr-game's `modulesRight` stops the module from
  running, but the shared `waybar.nix` still emits the `bluetooth` settings
  block for every host, and its `on-click` embeds `${pkgs.blueman}/bin/...` --
  so blueman stays in alr-game's closure through that string reference even
  though nothing on the host can use it. Gating the block on whether
  `bluetooth` appears in `modulesRight` would make the removal real; the cost
  is coupling the settings to the module list. Same applies to `battery`,
  which alr-game and every host still emit config for.
