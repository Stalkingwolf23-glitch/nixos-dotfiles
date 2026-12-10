{ user, ... }: {
  modules.nixos.build.builder = { config, pkgs, inputs, ... }:
    let
      builder = pkgs.writeShellApplication {
        name = "nightly-build";
        runtimeInputs = with pkgs; [
          config.nix.package
          (callPackage "${inputs.pnix}/package.nix" {})
          nix-fast-build
          wakeonlan
          coreutils
          git
          rsync
          openssh
          curl
          jq
          bash
          systemd
          iproute2
        ];
        text = ''
          #!/usr/bin/env bash
          set -euo pipefail
          umask 077

          state=''${STATE_DIRECTORY:?Run through nightly-build.service}
          : "''${CREDENTIALS_DIRECTORY:?Missing service credentials}"
          : "''${GIT_SSH_COMMAND:?Missing Git SSH configuration}"
          [[ $state == /* && $state != / ]]
          [[ -r $CREDENTIALS_DIRECTORY/ssh ]]
          [[ -r $CREDENTIALS_DIRECTORY/discord_webapp ]]
          broadcast=$(ip -j -4 addr show dev enp3s0 |
          jq -er '.[].addr_info[] | select(.scope == "global") | .broadcast')

          source_dir=$state/source
          results=$state/results.json
          started=$(date --iso-8601=seconds)
          stage=sync
          pins_before=

          notify() {
              local rc=$1 outcome=SUCCESS failures=none updated_pins='not refreshed' excerpt="" payload webhook
              if ((rc != 0)); then
              outcome=FAILED
              excerpt=$(journalctl --quiet --no-pager --output=cat --lines=20 \
                  --unit=nightly-build.service --since="$started" 2>/dev/null) || excerpt='Journal unavailable'
              excerpt=''${excerpt:-No journal output available}
              if ((''${#excerpt} > 800)); then
              excerpt=''${excerpt: -800}
              fi
              fi
              if [[ -s $results ]]; then
              failures=$(jq -r '[.results[] | select(.success == false) | .attr] | unique | join(", ")' "$results") || failures=unknown
              failures=''${failures:-none}
              fi
              if [[ -n $pins_before ]]; then
              updated_pins=$(jq -r --argjson before "$pins_before" '
                  .pins as $after
                  | [($before + $after | keys[]) | select($before[.] != $after[.])]
                  | join(", ")' "$source_dir/.pnix/pins.lock.json") || updated_pins=null
              updated_pins=''${updated_pins:-none}
              fi

              payload=$(jq -cn --arg outcome "$outcome" --argjson rc "$rc" \
                  --arg stage "$stage" --arg pins "$updated_pins" --arg failures "$failures" \
                  --arg started "$started" --arg finished "$(date --iso-8601=seconds)" \
                  --arg excerpt "$excerpt" \
                  --arg logs "journalctl -u nightly-build.service --since '$started'" '
                  {content: "", allowed_mentions: {parse: []}, embeds: [{
                      title: ("Nightly builds: " + $outcome),
                      color: (if $rc == 0 then 5763719 else 15548997 end),
                      fields: ([
                          {name: "Stage", value: ($stage + " (exit " + ($rc | tostring) + ")"), inline: true},
                          {name: "Failed targets", value: $failures[:200], inline: true},
                          {name: "Updated pins", value: $pins[:600], inline: false},
                          {name: "Started", value: $started, inline: true},
                          {name: "Finished", value: $finished, inline: true}
                      ] + (if $rc == 0 then [] else [
                          {name: "Error log (last lines)", value: ("```\n" + ($excerpt | gsub("```"; "~~~")) + "\n```"), inline: false}
                      ] end) + [
                          {name: "Full logs on Naraka", value: ("```\n" + $logs + "\n```"), inline: false}
                      ]),
                      footer: {text: "Naraka • nightly-build.service"},
                      timestamp: $finished
                  }]}' ) || return 1
              webhook=$(< "$CREDENTIALS_DIRECTORY/discord_webapp")

              if [[ ! $webhook =~ ^https://(discord\.com|discordapp\.com)/api/webhooks/[0-9]+/[A-Za-z0-9._-]+$ ]]; then
              printf 'Discord credential is not a standard webhook URL\n' >&2
              return 1
              fi

              printf 'url = "%s"\n' "$webhook" |
              curl --config - --silent --fail --output /dev/null \
                  --connect-timeout 10 --max-time 30 \
                  --header 'Content-Type: application/json' --data-binary "$payload"
          }

          publish_report() {
              local rc=$1 status=Succeeded failures=none tmp updated_pins=null

              if ((rc != 0)); then
                  status=Failed
              fi

              if [[ $stage == build || $stage == complete ]]; then
                  if [[ -s $results ]]; then
                      failures=$(jq -r '
                          [.results[] | select(.success == false) | .attr]
                          | unique | join(", ")
                      ' "$results") || failures=unknown
                      failures=''${failures:-none}
                  else
                      failures=unknown
                  fi
              else
                  failures='build not reached'
              fi

              if [[ -n $pins_before ]]; then
                  updated_pins=$(jq -c --argjson before "$pins_before" '
                      .pins as $after
                      | [($before + $after | keys[]) | select($before[.] != $after[.])]
                  ' "$source_dir/.pnix/pins.lock.json") || updated_pins=null
              fi

              tmp=$(mktemp /var/lib/build-report/.report.XXXXXX) || return 1
              if ! jq -n \
                  --arg status "$status" \
                  --arg stage "$stage" \
                  --argjson pins "$updated_pins" \
                  --arg failures "$failures" \
                  --arg started "$started" \
                  --arg finished "$(date --iso-8601=seconds)" \
                  '{
                      status: $status,
                      stage: $stage,
                      pins: $pins,
                      failedTargets: $failures,
                      started: $started,
                      finished: $finished
                  }' > "$tmp" \
                  || ! chmod 0644 "$tmp" \
                  || ! mv -f -- "$tmp" /var/lib/build-report/report.json
              then
                  rm -f -- "$tmp"
                  return 1
              fi
          }

          finish() {
            local rc=$?
            trap - EXIT

            printf 'Nightly build finished: stage=%s exit=%s\n' "$stage" "$rc"

            if ! publish_report "$rc"; then
              printf 'Dashboard report failed; original job exit status is %s\n' "$rc" >&2
            fi

            if ! notify "$rc"; then
              printf 'Discord delivery failed; original job exit status is %s\n' "$rc" >&2
            fi

            exit "$rc"
          }
          trap finish EXIT

          printf 'Nightly build started: %s\n' "$started"
          [[ ! -L $source_dir ]]
          mkdir -p "$source_dir"
          rm -f -- "$results"
          stage=wake
          wakeonlan -i "$broadcast" 30:c5:99:7a:06:4e

          stage=wait-for-cocytus
          timeout 180 bash -c '
              until ssh -n \
              -o BatchMode=yes \
              -o ConnectTimeout=5 \
              -o ConnectionAttempts=1 \
              ${user}@cocytus true
              do
              sleep 5
              done
          '

          stage=sync

          rsync -rlt --delete --safe-links --timeout=120 \
              -e 'ssh -o BatchMode=yes -o ConnectTimeout=15 -o ConnectionAttempts=1' \
              --exclude='.git/' --exclude='.direnv/' --exclude='.ssh/' \
              --exclude='.env' --exclude='.env.*' --exclude='node_modules/' \
              --exclude='/result*' \
              ${user}@cocytus:/home/${user}/local/nixos/ "$source_dir/"

          stage=pin-refresh
          pins_before=$(jq -c '.pins' "$source_dir/.pnix/pins.lock.json")
          pnix --project "$source_dir" update --refresh

          stage=build
          nix-fast-build \
              --nix "$(command -v nix)" --nix-build "$(command -v nix-build)" \
              --flake "path:$source_dir#nixosConfigurations" \
              --systems x86_64-linux --max-jobs 1 --eval-workers 1 \
              --no-nom --result-file "$results" \
              --select 'configs: builtins.mapAttrs (_: c: c.config.system.build.toplevel) { inherit (configs) cocytus naraka; }'

          stage=complete
        '';
      };
    in {
      systemd.services.nightly-build = {
        description = "Refresh pins and build hosts";
        wants = [ "network-online.target" ];
        after = [
          "network-online.target"
          "tailscaled.service"
        ];

        environment.GIT_SSH_COMMAND =
          "${pkgs.openssh}/bin/ssh"
          + " -i \"$CREDENTIALS_DIRECTORY/ssh\""
          + " -o IdentitiesOnly=yes"
          + " -o BatchMode=yes";

        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${builder}/bin/nightly-build";
          User = "${user}";
          Group = "users";
          StateDirectory = "nightly-builds";
          StateDirectoryMode = "0700";
          WorkingDirectory = "/var/lib/nightly-builds";
          UMask = "0077";
          TimeoutStartSec = "infinity";
          LoadCredential = [
            "ssh:${config.security.nix-secrets.secrets.ssh.path}"
            "discord_webapp:${config.security.nix-secrets.secrets.discord_webapp.path}"
          ];
        };
      };

      systemd.tmpfiles.rules = [ "d /var/lib/build-report 0755 ${user} users -" ];

      systemd.timers.nightly-build = {
        description = "Nightly builds at 05:00";
        wantedBy = [ "timers.target" ];

        timerConfig = {
          OnCalendar = "*-*-* 05:00:00 Asia/Singapore";
          AccuracySec = "1min";
          RandomizedDelaySec = 0;
          Persistent = false;
          Unit = "nightly-build.service";
        };
      };
      programs.ssh.knownHosts."github.com".publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
    };

  modules.nixos.naraka-secrets.builder-secrets = {
    security.nix-secrets.secrets = {
      discord_webapp.recipients = [ "naraka" ];
      ssh.recipients = [ "naraka" ];
    };
  };
}
