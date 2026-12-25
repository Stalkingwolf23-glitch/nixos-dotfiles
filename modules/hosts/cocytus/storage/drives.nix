{
  modules.nixos.cocytus.drives = {
    boot.zfs.extraPools = [ "backup" ];
    fileSystems."/mnt/osiris" = {
      device = "/dev/disk/by-uuid/6a743d8f-c790-4e6f-b78b-1e8b43a932f2";
      fsType = "btrfs";
      options = [
        "x-gvfs-show"
        "compress=zstd"
        "noatime"
        "nofail"
      ];
    };

    fileSystems."/mnt/wd_linux" = {
      device = "/dev/disk/by-uuid/f58af5bc-59e4-482d-ab77-7931a2e5e72e";
      fsType = "ext4";
      options = [
        "nofail"
        "x-gvfs-show"
      ];
    };

    boot.supportedFilesystems = [ "fuse.sshfs" ];

    fileSystems."/mnt/naraka" = {
      device = "stalkingwolf@naraka:/raurava/";
      fsType = "fuse.sshfs";
      options = [
        "_netdev"
        "x-systemd.automount"
        "x-gvfs-hide"
        "BatchMode=yes"
        "StrictHostKeyChecking=yes"
        "allow_other"
        "default_permissions"
        "uid=1000"
        "gid=100"
        "umask=0077"
      ];
    };
  };
}
