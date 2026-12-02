{ self, ... }: {
  flake.modules.nixos.hardening = {
    boot.kernel.sysctl = {
      "kernel.kptr_restrict" = 1;
      "kernel.yama.ptrace_scope" = 1;
      "kernel.unprivileged_bpf_disabled" = 1;
      # "kernel.modules_disabled" = 1;
    };

    security.auditd.enable = true;
    security.audit = {
      enable = "lock";
      rules = [
        "-w /etc/sudoers -p wa -k sudoers_changes"
        "-w /etc/ssh/sshd_config -p wa -k sshd_config"
        "-w /etc/passwd -p wa -k identity"
        "-w /etc/shadow -p wa -k identity"
      ];
      backlogLimit = 8192;
    };

    services.journald.settings.Journal = {
      SystemMaxUse = "200M";
      SystemMaxFiles = 5;
      RateLimitBurst = 500;
      RateLimitIntervalSec = "30s";
    };


    security.sudo-rs = {
      enable = true;
      execWheelOnly = true;
      extraConfig = ''
        Defaults pwfeedback
      '';
    };
  };

  flake.modules.nixos.security.imports = [
    self.modules.nixos.hardening
  ];
}
