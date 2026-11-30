{ lib, ... }: {
  vim = {
    autocomplete.blink-cmp = {
      enable = true;
      setupOpts = {
        keymap = {
          preset = "default";
          "<Tab>" = lib.mkForce [ "select_and_accept" "fallback" ];
          "<CR>" = lib.mkForce [ "select_and_accept" "fallback" ];
          "<C-n>" = lib.mkForce [ "select_next" "fallback" ];
          "<C-p>" = lib.mkForce [ "select_prev" "fallback" ];
        };
        cmdline = {
          enabled = true;
          keymap = {
            "<Tab>" = lib.mkForce [ "select_and_accept" "fallback" ];
            "<C-n>" = lib.mkForce [ "select_next" "fallback" ];
            "<C-p>" = lib.mkForce [ "select_prev" "fallback" ];
          };
        };

        completion.list.selection = {
          preselect = true;
          auto_insert = false;
        };

        signature = {
          enabled = true;
          trigger.enabled = true;
          trigger.show_on_insert = true;
          window = {
            show_documentation = false;
            border = "rounded";
            direction_priority = [ "s" "n" ];
          };
        };

        completion.menu.draw.components = lib.generators.mkLuaInline ''
          (function()
            local function get_icon(ctx)
              local icons = require("mini.icons")
              if ctx.source_id == "path" then
                local category = ctx.kind == "Folder" and "directory" or "file"
                return icons.get(category, ctx.label)
              end
              return icons.get("lsp", ctx.kind)
            end

            return {
              kind_icon = {
                text = function(ctx)
                  local icon = get_icon(ctx)
                  return icon .. ctx.icon_gap
                end,
                highlight = function(ctx)
                  local _, hl = get_icon(ctx)
                  return hl
                end,
              },
              kind = {
                highlight = function(ctx)
                  local _, hl = get_icon(ctx)
                  return hl
                end,
              },
            }
          end)()
        '';
      };
    };
  };
}
