{ ... }:
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    # ~/.ssh/config.host is a hand-editable, non-Nix-managed file.
    # It is included first so host-specific overrides take priority.
    includes = [ "~/.ssh/config.host" ];

    settings = {
      "jce.github.com" = {
        HostName = "github.com";
        User = "git";
        IdentityFile = "~/.ssh/ssh-jcekstrom.pub";
        IdentitiesOnly = true;
        ForwardAgent = false;
      };

      "xc.github.com" = {
        HostName = "github.com";
        User = "git";
        IdentityFile = "~/.ssh/ssh-xumo-ghec.pub";
        IdentitiesOnly = true;
        ForwardAgent = false;
      };

      "xumo.github.com github.com" = {
        HostName = "github.com";
        User = "git";
        IdentityFile = "~/.ssh/ssh-xumo-ed25519.pub";
        IdentitiesOnly = true;
        ForwardAgent = false;
      };

      "xumo jekxumo" = {
        HostName = "RESML-CT2334DN6X.local";
        User = "jekstr928@cable.comcast.com";
        IdentityFile = "~/.ssh/ssh-xumo-ed25519.pub";
        ForwardAgent = true;
      };

      "homeassistant" = {
        HostName = "homeassistant.local";
        User = "root";
        ForwardAgent = true;
      };

      "dev" = {
        HostName = "dev.local";
        User = "jce";
        IdentityFile = "~/.ssh/ssh-xumo.pub";
        ForwardAgent = true;
        DynamicForward = [{ port = 60777; }];
      };

      "xumo-dev" = {
        HostName = "54.226.42.189";
        User = "admin";
        IdentityFile = "~/.ssh/ssh-xumo-dev.pub";
        ForwardAgent = true;
      };

      "xumo-aws" = {
        HostName = "54.84.220.240";
        User = "jce";
        IdentityFile = "~/.ssh/ssh-xumo.pub";
        ForwardAgent = true;
        LocalForward = [{ bind.port = 8888; host.address = "127.0.0.1"; host.port = 8888; }];
      };

      "centos" = {
        HostName = "35.245.91.209";
        User = "jce";
        IdentityFile = "~/.ssh/ssh-xumo.pub";
        ForwardAgent = true;
      };

      "storage storage.local synology synology.local" = {
        User = "jce";
        IdentityFile = "~/.ssh/ssh-personal.pub";
        ForwardAgent = true;
      };

      "x1vm" = {
        User = "jce";
        IdentityFile = "~/.ssh/ssh-personal.pub";
        ForwardAgent = true;
      };

      "ekstech" = {
        HostName = "git.ekstech.net";
        Port = 922;
        User = "jce";
        IdentityFile = "~/.ssh/ssh-xumo.pub";
        ForwardAgent = true;
        DynamicForward = [{ port = 60777; }];
      };

      "hahaw" = {
        HostName = "hahaw.tailf53a98.ts.net";
        User = "jce";
        IdentityFile = "~/.ssh/ssh-xumo.pub";
        ForwardAgent = true;
      };

      "route" = {
        HostName = "route.tailf53a98.ts.net";
        User = "jce";
        IdentityFile = "~/.ssh/ssh-jcekstrom.pub";
        ForwardAgent = true;
      };

      "honu honu.ekstech.net" = {
        HostName = "ha.haw.eksfam.org";
        Port = 60777;
        User = "jce";
        IdentityFile = "~/.ssh/ssh-xumo.pub";
        ForwardAgent = true;
      };

      "ha.local" = {
        User = "root";
        IdentityFile = "~/.ssh/ssh-jcekstrom.pub";
        ForwardAgent = true;
      };

      "ha-ekstech-net" = {
        User = "root";
        IdentityFile = "~/.ssh/ssh-personal.pub";
        ForwardAgent = true;
      };

      "captions" = {
        HostName = "18.144.49.139";
        User = "ubuntu";
        IdentityFile = "~/.ssh/ssh-captions.pub";
        ForwardAgent = true;
      };

      "*" = {
        ForwardAgent = true;
        ServerAliveInterval = 0;
        ServerAliveCountMax = 3;
        Compression = false;
        AddKeysToAgent = "yes";
        HashKnownHosts = false;
        UserKnownHostsFile = "~/.ssh/known_hosts";
        ControlMaster = "no";
        ControlPath = "~/.ssh/master-%r@%n:%p";
        ControlPersist = "no";
      };
    };
  };

  # Public keys only — private keys live in Bitwarden, served by rbw SSH agent.
  # These are not secret and are committed to the repo for portability.
  home.file = {
    ".ssh/ssh-personal.pub" = {
      text = "ssh-rsa AAAAB3NzaC1yc2EAAAABJQAAAQEA0loh9QOQWw+W6Wd8JunoL0oLkhN4ld74lIt/hI+L7TYLccBQnU8oVG2QVwP0w2Z7T3SJkNfko86k6i2TKwGEaGyXGIoH94XEXQDPkLz9tv8CsKxBcnRTFD0A4fvr5DLcMp4I3OSm1mpQafdk8nIaD0rAEcZRoIqSV28ssuYute27CaPGq4S8VplwhHVr8bdDPugAqZ7h6hGzIVu1a4DSo40ZLsLSXl5H/ktqEohoBsF4MOyq4p/8RERlhMUOMBLR8F9+vIqHNxlD8fz8Pp4MMoAu/g+tey/GxDW+T8GDI62ICPag3e9Pw+XD1dyRhS5kFmKVEqO2uhz+4K2w2tzDQw== rsa-key-20180308";
    };
    ".ssh/ssh-jcekstrom.pub" = {
      text = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBxqEzbfyPllMyPEmTqS0HwhL6ir8f599kgdXlF6ianz jce@ora";
    };
    ".ssh/ssh-xumo.pub" = {
      text = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQCxw8qTx+Z0JD79OZRKaUw04m2YhjdXesDotArv+jDrp1gc5/guB5HCkJMNBI3CWcLMpG4fBCokAzv4qNVwr7ZDhyYPXOnAlWflFw3sWVgFGTL83W70tu6gyGB0QnHkBgQsKODCzI/K8qDeBEwysa6Wb0s0GLfi85H+pmj24uC9kaVrMoxhjU8oYjvFRXkPEYvlhIdmLM3JLdPD3IpoxVzruj4cJee3eYNWNccJNYJky6exeZHId+BNGcl9+qdEBBY7Z4DQZp7rUZBSmrv5lMrXs2LMpyanjOyCKXgcC+kpKdd3Pp8z8C0QCrm/7nuYpMPMeFIZuESmbgPlP1R5NDK5 jce@X1";
    };
    ".ssh/ssh-xumo-ed25519.pub" = {
      text = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMWQmx8q0nKgKdexINtzoXWktd0XBVIZ+UJYKNfmaqkS jekstr328@cable.comcast.com@RESML-9553086";
    };
    ".ssh/ssh-xumo-ghec.pub" = {
      text = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA1u/fupDD419FlZWoCjT/avWmE30wruAvdc3oywhPF1 jekstr928@cable.comcast.com@RESML-CT2334DN6X";
    };
    ".ssh/ssh-xumo-dev.pub" = {
      text = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA3+6b2JwqkrUnAXCZKO5o9fLuFneuftojWaRFjcNitW";
    };
    ".ssh/ssh-captions.pub" = {
      text = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOT128uRuLUbaeTcDH3OUbhMkhdFJ8zhiSwlzoyKqQXg";
    };
  };
}
