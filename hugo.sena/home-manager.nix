{ pkgs, lib, ... }:
let
  lock = builtins.fromJSON (builtins.readFile ../flake.lock);
  user = "hugo.sena";
  # Formato do allowed_signers: "<principal> <chave pública>". A chave sai do .pub copiado para
  # este diretório, para que `git verify-commit` valide assinaturas SSH sem config manual.
  allowedSigners = pkgs.writeText "allowed_signers" "${user}@totvs.com.br ${
    lib.removeSuffix "\n" (builtins.readFile ./id_tpm_github_SPON010131739.pub)
  }\n";
in
{
  home.username     = user;
  home.homeDirectory= "/home/${user}";
  home.stateVersion = "26.05";
  home.shell.enableFishIntegration = true;
  home.packages = [
    pkgs.age
    pkgs.age-plugin-tpm
    pkgs.devenv
    pkgs.direnv
    pkgs.docker-compose
    pkgs.fish
    pkgs.gh
    pkgs.git
    pkgs.htop
    pkgs.kubectl
  ];

  # nixpkgs, so they stay version-compatible.
  home.file.".docker/cli-plugins/docker-compose".source =
    "${pkgs.docker-compose}/bin/docker-compose";


  # OSC 52 clipboard provider for NvChad's Neovim (0.10+ built-in).
  # Replaces per-op wl-copy spawns with a terminal escape sequence; also works
  # over SSH. terminology supports OSC 52 read+write, so paste works too.
  # nix4nvchad owns ~/.config/nvim and needs it writable (it copies, not
  # symlinks), so we append idempotently in an activation hook rather than
  # placing a read-only store symlink there. The Lua lives in a store file so
  # Nix '' indentation stripping cannot corrupt a shell here-doc delimiter.
  home.activation.nvchadOsc52 = let osc52Lua = pkgs.writeText "nvchad-osc52.lua" ''
      -- OSC 52 system clipboard (managed by home-manager)
      vim.g.clipboard = {
        name = "osc52",
        copy = {
          ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
          ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
        },
        paste = {
          ["+"] = require("vim.ui.clipboard.osc52").paste("+"),
          ["*"] = require("vim.ui.clipboard.osc52").paste("*"),
        },
      }
    '';
  in
  lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    opts="$HOME/.config/nvim/lua/options.lua"
    if [ -f "$opts" ] && ! grep -q 'name = "osc52"' "$opts"; then
      cat ${osc52Lua} >> "$opts"
    fi
  '';


  # ~/.ssh/config vira link para o store, cujo dono nesta máquina é `nobody`, e o ssh recusa
  # o arquivo ("Bad owner or permissions"). `force` deixa o HM recriar o link a cada switch; a
  # ativação então troca o link por cópia do usuário com modo 600, que o ssh aceita.
  home.file.".ssh/config".force = true;
  home.activation.sshConfigOwner = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    f="$HOME/.ssh/config"
    if [ -L "$f" ]; then
      src=$(readlink -f "$f")
      rm -f "$f"
      install -m 600 "$src" "$f"
    fi
  '';

  editorconfig.enable = true;
  editorconfig.settings."*" = {
    charset                   = "utf-8";
    end_of_line               = "lf";
    indent_size               = 4;
    indent_style              = "space";
    insert_final_newline      = true;
    max_line_width            = 78;
    trim_trailing_whitespace  = true;
  };

  nix.registry.nixpkgs.from.id   = "nixpkgs";
  nix.registry.nixpkgs.from.type = "indirect";
  nix.registry.nixpkgs.to.owner  = "NixOS";
  nix.registry.nixpkgs.to.ref    = lock.nodes.nixpkgs.locked.rev;
  nix.registry.nixpkgs.to.repo   = "nixpkgs";
  nix.registry.nixpkgs.to.type   = "github";
  nixpkgs.config.allowUnfree     = true;
  targets.genericLinux.enable    = true;
  # CapsLock → Esc. Neste box o desktop é GNOME em Wayland: o compositor não
  # lê /etc/X11/xorg.conf.d (via systemd-localed), então o canal é o xkb-options
  # do dconf — vale para sessões Wayland e Xorg do mesmo usuário.
  dconf.settings."org.gnome.desktop.input-sources" = {
    xkb-options = [ "caps:esc" ];
  };
  programs.direnv.config.global.hide_env_diff = true;
  programs.direnv.enable             = true;
  programs.bash.enable               = true;
  programs.fish.enable               = true;
  programs.htop.enable               = true;
  programs.jq.enable                 = true;
  programs.gh.enable                 = true;
  programs.gh.settings.git_protocol  = "ssh";
  programs.git.enable                = true;
  programs.git.settings.user.name    = user;
  programs.git.settings.user.email   = "${user}@totvs.com.br";

  programs.git.signing.format        = "ssh";
  programs.git.signing.key           = "~/.ssh/id_tpm_github.pub";
  programs.git.signing.signByDefault = true;
  #programs.git.settings.gpg.ssh.allowedSignersFile = "${allowedSigners}";
  programs.ssh.enable                = true;
  programs.ssh.enableDefaultConfig   = false;
  # generate key by yourself https://dev.classmethod.jp/en/articles/dafujii-tpm2-pkcs11-github-ssh/
  programs.ssh.settings."github.com" = {
    PKCS11Provider = "${pkgs.tpm2-pkcs11}/lib/libtpm2_pkcs11.so";
    IdentityFile   =  "~/.ssh/id_tpm_github.pub";
    IdentitiesOnly = "yes";
  };
}
