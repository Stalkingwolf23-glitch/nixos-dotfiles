{
  programs.zen-browser.profiles."default" = {
    spacesForce = false;
    pinsForce = true;
    pinsForceAction = "remove";

    spaces = {
      "General" = {
        position = 1000;
        pins = {
          "Fallen London" = {
            url = "https://www.fallenlondon.com/";
            position = 100;
          };
          "Whatsapp" = {
            url = "https://web.whatsapp.com/";
            position = 101;
          };
        };
      };

      "Reddit" = {
        position = 2000;
        pins."Reddit" = {
          url = "https://www.reddit.com/";
          position = 200;
        };
      };

      "Extras" = {
        position = 3000;
      };

      "Kemono" = {
        position = 4000;
        pins."Kemono" = {
          url = "https://pawchive.pw/artists";
          position = 400;
        };
      };
    };
  };
}
