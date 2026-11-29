{
  # Crash dumps land in /var/lib, which persists and has no size limit by
  # default. Cap them the way journald.nix caps the journal.
  systemd.coredump.settings.Coredump = {
    MaxUse = "200M";
    KeepFree = "1G";
  };
}
