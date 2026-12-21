{
  modules.home.applications.places = {user, ...}: {
    gtk.gtk3.bookmarks = [
      "sftp://${user}@naraka/raurava Raurava"
      "file:///home/${user}/local/Songs Songs-DL"
      "file:///home/${user}/Documents/sync sync"
    ];
  };
}
