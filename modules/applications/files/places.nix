{
  modules.home.applications.places = {user, ...}: {
    gtk.gtk3.bookmarks = [
      "sftp://${user}@naraka/raurava Raurava"
      "file:///mnt/wd_linux/Stuff/Soulseek Soulseek"
      "file:///home/${user}/Documents/sync sync"
    ];
  };
}
