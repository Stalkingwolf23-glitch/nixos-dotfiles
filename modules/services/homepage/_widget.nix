{
  services.homepage-dashboard.widgets = [
    {
      resources = {
        cpu = true;
        memory = true;
        uptime = true;
        expanded = false;
        label = "Naraka";
      };
    }
    {
      resources = {
        disk = "/nix";
        expanded = true;
        label = "Nix Store";
      };
    }
    {
      resources = {
        disk = "/raurava/images";
        expanded = true;
        label = "Images";
      };
    }
    {
      resources = {
        disk = "/raurava/music";
        expanded = true;
        label = "Music";
      };
    }
    {
      resources = {
        disk = "/raurava/novels";
        expanded = true;
        label = "Novels";
      };
    }
    {
      datetime = {
        text_size = "xl";
        locale = "en-SG";
        format = {
          dateStyle = "short";
          timeStyle = "short";
          hourCycle = "h23";
          timeZone = "Asia/Singapore";
        };
      };
    }
  ];
}
