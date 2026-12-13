{ user, self, ... }: {
  modules.nixos.build.builder = { config, pkgs, inputs, ... }:
    let
      builder = pkgs.writeShellApplication {
        name = "nightly-build";
        runtimeInputs = with pkgs; [
          config.nix.package
          (callPackage "${inputs.pnix}/package.nix" {})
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
          log_dir=$state/logs
          started=$(date --iso-8601=seconds)
          stage=sync
          pins_before=

          build_host() {
              local host=$1 host_rc=0
              local -a pipeline_status

              printf 'Building %s\n' "$host"
              if nix build --no-link --print-build-logs --max-jobs 1 --log-format raw-with-logs \
                  "path:$source_dir#nixosConfigurations.$host.config.system.build.toplevel" \
                  2>&1 | tee "$log_dir/$host.log"
              then
                  host_rc=0
              else
                  pipeline_status=("''${PIPESTATUS[@]}")
                  host_rc=''${pipeline_status[0]}
                  if ((host_rc == 0)); then
                      host_rc=''${pipeline_status[1]}
                  fi
              fi

              jq --arg host "$host" --argjson rc "$host_rc" \
                  --arg log "$log_dir/$host.log" '
                  .results += [{attr: $host, success: ($rc == 0), exitCode: $rc, log: $log}]
              ' "$results" > "$results.tmp"
              mv -f -- "$results.tmp" "$results"
              printf 'Build finished: host=%s exit=%s\n' "$host" "$host_rc"
          }

          send_discord() {
              local payload=$1 attachment=''${2:-} webhook
              webhook=$(< "$CREDENTIALS_DIRECTORY/discord_webapp")

              if [[ ! $webhook =~ ^https://(discord\.com|discordapp\.com)/api/webhooks/[0-9]+/[A-Za-z0-9._-]+$ ]]; then
                  printf 'Discord credential is not a standard webhook URL\n' >&2
                  return 1
              fi

              if [[ -n $attachment ]]; then
                  printf 'url = "%s?wait=true"\n' "$webhook" |
                      curl --config - --silent --fail --output /dev/null \
                          --connect-timeout 10 --max-time 60 \
                          --form-string "payload_json=$payload" \
                          --form "files[0]=@$attachment;type=text/plain"
              else
                  printf 'url = "%s?wait=true"\n' "$webhook" |
                      curl --config - --silent --fail --output /dev/null \
                          --connect-timeout 10 --max-time 30 \
                          --header 'Content-Type: application/json' --data-binary "$payload"
              fi
          }

          failure_excerpt() {
                  jq -Rrs '
                    def noise:
                      test("warning:|dependencies of derivation|dependency .* failed|ERROR:nix_fast_build|Nightly build finished:|Main process exited|Failed with result|Failed to start|failed after"; "i");
                    def root_error:
                      (noise | not) and
                      test("(^|[ >:])(error(\\[[^]]+\\])?|fatal|panic):|builder for .*failed|FAILED:|timed out|Connection refused|Could not resolve|Permission denied|command not found|No space left|out of memory|Killed|Traceback"; "i");
                    split("\n")
                    | map(gsub("\u001b\\[[0-?]*[ -/]*[@-~]"; "")
                        | gsub("\u001b\\][^\u0007\u001b]*(\u0007|\u001b\\\\)"; "")
                        | gsub("[\u0000-\u001f\u007f]"; "") | sub("^[▶⏵✘✓✔[:space:]]+"; ""))
                    | map(select(length > 0)) as $lines
                    | [range(0; $lines | length) | select($lines[.] | root_error)] as $errors
                    | (if ($errors | length) > 0 then
                        [$lines[] | select(test("failed after"; "i"))][:2] +
                        [ $errors[] as $i
                          | range($i; ([($i + 3), ($lines | length)] | min))
                          | $lines[.] | select(noise | not) ]
                      else
                        [$lines[] | select(test("warning:|dependencies of derivation|dependency .* failed"; "i") | not)
                          | select(test("failed after|ERROR:nix_fast_build|timed out|failed|error:"; "i"))]
                        | if length > 0 then
                            ["Root error unavailable in captured output; failure summary:"] + .[:5]
                          else ["No recognized error; recent output:"] + $lines[-6:] end
                      end)
                    | reduce .[] as $line ([]; if index($line) == null then . + [$line] else . end)
                    | .[:8] | map(if length > 300 then .[:297] + "..." else . end)
                    | reduce .[] as $line
                        (""; if (length + ($line | length) + 1) <= 950
                              then . + (if length > 0 then "\n" else "" end) + $line else . end)
                    | if length == 0 then "No journal output available" else . end
                  ' "$1"
          }

          notify() {
              local rc=$1 outcome=SUCCESS updated_pins='not refreshed' host_status='build not reached'
              local payload host host_rc excerpt attachment delivery_rc=0
              if ((rc != 0)); then
                  outcome=FAILED
              fi
              if [[ -s $results ]]; then
                  host_status=$(jq -r '
                      [.results[] | .attr + ": " +
                        (if .success then "SUCCESS" else "FAILED (exit " + (.exitCode | tostring) + ")" end)]
                      | if length == 0 then "build not reached" else join("\n") end
                  ' "$results") || host_status=unknown
              fi
              if [[ -n $pins_before ]]; then
                  updated_pins=$(jq -r --argjson before "$pins_before" '
                      .pins as $after
                      | [($before + $after | keys[]) | select($before[.] != $after[.])]
                      | join(", ")' "$source_dir/.pnix/pins.lock.json") || updated_pins=unknown
                  updated_pins=''${updated_pins:-none}
              fi

              payload=$(jq -cn --arg outcome "$outcome" --argjson rc "$rc" \
                  --arg stage "$stage" --arg pins "$updated_pins" --arg hosts "$host_status" \
                  --arg started "$started" --arg finished "$(date --iso-8601=seconds)" \
                  --arg logs "journalctl -u nightly-build.service --since '$started'" '
                  {content: "", allowed_mentions: {parse: []}, embeds: [{
                      title: ("Nightly builds: " + $outcome),
                      color: (if $rc == 0 then 5763719 else 15548997 end),
                      fields: [
                          {name: "Stage", value: ($stage + " (exit " + ($rc | tostring) + ")"), inline: true},
                          {name: "Hosts", value: $hosts[:600], inline: false},
                          {name: "Updated pins", value: $pins[:600], inline: false},
                          {name: "Started", value: $started, inline: true},
                          {name: "Finished", value: $finished, inline: true},
                          {name: "Full service logs on Naraka", value: ("```\n" + $logs + "\n```"), inline: false}
                      ],
                      footer: {text: "Naraka • nightly-build.service"},
                      timestamp: $finished
                  }]}' ) || return 1
              send_discord "$payload" || delivery_rc=1

              for host in cocytus naraka; do
                  [[ -s $results ]] || continue
                  host_rc=$(jq -r --arg host "$host" '
                      .results[] | select(.attr == $host and .success == false) | .exitCode
                  ' "$results") || return 1
                  [[ -n $host_rc ]] || continue

                  attachment=$log_dir/$host.txt
                  if ! jq -Rr '
                      gsub("\u001b\\[[0-?]*[ -/]*[@-~]"; "")
                      | gsub("\u001b\\][^\u0007\u001b]*(\u0007|\u001b\\\\)"; "")
                      | gsub("[\u0000-\u0008\u000b-\u001f\u007f]"; "")
                  ' "$log_dir/$host.log" > "$attachment"; then
                      excerpt='Host log unavailable; consult the service journal.'
                      attachment=
                  else
                      excerpt=$(failure_excerpt "$attachment") || excerpt='Could not extract error; see full log.'
                      # Stay below Discord upload limits; oversized logs remain on Naraka.
                      if (( $(stat -c %s "$attachment") > 8000000 )); then
                          attachment=
                      fi
                  fi
                  payload=$(jq -cn --arg host "$host" --argjson rc "$host_rc" \
                      --arg excerpt "$excerpt" --arg log "$log_dir/$host.log" \
                      --arg attached "$attachment" --arg started "$started" '
                      {content: "", allowed_mentions: {parse: []}, embeds: [{
                          title: ($host + ": build FAILED (exit " + ($rc | tostring) + ")"),
                          color: 15548997,
                          description: ("```\n" + ($excerpt | gsub("```"; "~~~")) + "\n```"),
                          fields: [{name: "Full host log", inline: false,
                              value: (if $attached != "" then "Attached (ANSI formatting removed). " else "Not attached. " end)
                                + "On Naraka: `" + $log + "`"}],
                          footer: {text: ("Run started " + $started)}
                      }]}' ) || return 1
                  send_discord "$payload" "$attachment" || delivery_rc=1
              done
              return "$delivery_rc"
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
          mkdir -p "$source_dir" "$log_dir"
          printf '{"results": []}\n' > "$results"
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
          for host in cocytus naraka; do
              build_host "$host"
          done
          if jq -e '.results | any(.success == false)' "$results" > /dev/null; then
              exit 1
          fi

          stage=complete
        '';
      };
    in {
      # Imported for the builder to be able to access the cache
      imports = [ self.modules.nixos.cache.cachy-cache ];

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
