####################################
# Auto-generated -- do not modify! #
####################################
{pkgs, ...}: {
  "claude-plugins-official-src" = builtins.fetchTarball {
    url = "https://github.com/anthropics/claude-plugins-official/archive/c9308d8f85c0dd11919e9c9620743e5246980241.tar.gz";
    sha256 = "0migzs4zmfk4qw2zrha6jvc2j20ikbnvq0n9xias22aa0qhb26si";
  };
  "cc-marketplace-src" = pkgs.fetchFromGitHub {
    owner = "samber";
    repo = "cc";
    rev = "798628ffea78a712f0bd51a372fa58baaa201c06";
    hash = "sha256-4Lp4oq2VsOlexC4fYF01ZHPCIcNmkMnZweavnat7j3A=";
  };
  "cc-skills-golang-src" = pkgs.fetchFromGitHub {
    owner = "samber";
    repo = "cc-skills-golang";
    rev = "545e9d9aaf00df6a5ac8ff6c7bb3f977a6621bbf";
    hash = "sha256-TN8QHFraNOhy33ukIRl1dWDl9b1wZrPES0UG0gV9nc0=";
  };
  "superpowers-src" = pkgs.fetchFromGitHub {
    owner = "obra";
    repo = "superpowers";
    rev = "522986dabe61efd8bee711a6ffe30df679cf6195";
    hash = "sha256-uAzQlxQtuWLyT1XQqm/NOSzkT5TXpQgWLH+tUWMiXSM=";
  };
  "karpathy-skills-src" = pkgs.fetchFromGitHub {
    owner = "multica-ai";
    repo = "andrej-karpathy-skills";
    rev = "2c606141936f1eeef17fa3043a72095b4765b9c2";
    hash = "sha256-4z/wRdYH7UXRzF8RJU0sw8xbpx0BW/7CBv5sVEC2knY=";
  };
  "agent-rules-skill-src" = pkgs.fetchFromGitHub {
    owner = "netresearch";
    repo = "agent-rules-skill";
    rev = "7e80f0d1e6c31f08870428d10d6f3e9059e37a5c";
    hash = "sha256-SMaVdPAiJNDnPwENKv9vwr6MhCv/ThbJUm1Vt0TwUJo=";
  };
  "anthropic-skills-src" = pkgs.fetchFromGitHub {
    owner = "anthropics";
    repo = "skills";
    rev = "719bc4d770751e89b8937629f83a2f87bcdef070";
    hash = "sha256-xpSuQcB2C81rJ4PZmTVooP7ZImtxVAbYtRzOsiNC2/I=";
  };
  "apollo-skills-src" = pkgs.fetchFromGitHub {
    owner = "apollographql";
    repo = "skills";
    rev = "7bb6475737811c4e20d6cee177d582b091ad44e0";
    hash = "sha256-VCE437s8g6/iilzAhYLsCCcQFtSBmlky80XmcN8pJro=";
  };
  "vercel-agent-skills-src" = pkgs.fetchFromGitHub {
    owner = "vercel-labs";
    repo = "agent-skills";
    rev = "18e8440f8e9eebe072fe1617bf19af957e942a97";
    hash = "sha256-Rb5i3wzD1HGmRdugEaF2CumdKrvGhL836EwHmWmFawQ=";
  };
  "trailofbits-skills-src" = pkgs.fetchFromGitHub {
    owner = "trailofbits";
    repo = "skills";
    rev = "c8b882174a4a67ef0ff56ea9eb1f02fd62e764e5";
    hash = "sha256-ew/kU7S/xbXe/7GNb1caiPRzaKhKahKYVgowDgnuzZI=";
  };
  "remotion-skills-src" = pkgs.fetchFromGitHub {
    owner = "remotion-dev";
    repo = "skills";
    rev = "2d814248b8204fd4ee081ec67a8d334f020a3b88";
    hash = "sha256-wZg9eFbwty6EHX3xzcmNnPocFCG93lLeBXi7D2Z/l54=";
  };
  "marketing-skills-src" = pkgs.fetchFromGitHub {
    owner = "coreyhaines31";
    repo = "marketingskills";
    rev = "52e78c716af775e50b80f72025413872aa0b09b5";
    hash = "sha256-BRvCSVklxa6rcq8IwlAZpbAPdPUCBP292KlNfepitaU=";
  };
  "variate-src" = pkgs.fetchFromGitHub {
    owner = "Nutlope";
    repo = "variate";
    rev = "3a82377d2e13160d879de18b40b323287f1636d9";
    hash = "sha256-aHRi2IUo9nfGSIrQKHAIAYBU6eo8VhOhMeWRXtdUVwc=";
  };
  "slavingia-skills-src" = pkgs.fetchFromGitHub {
    owner = "slavingia";
    repo = "skills";
    rev = "eb9f57fba03ddb0382ed3bfe6654d3d7df128c70";
    hash = "sha256-TwuhBL6EdM5+l0V/XK1xJ0bduyb15Fd5qe3O/ceEVdg=";
  };
  "matt-pocock-skills-src" = pkgs.fetchFromGitHub {
    owner = "mattpocock";
    repo = "skills";
    rev = "688f28b1fffc493a91d0d92f4a41ec1a8a853194";
    hash = "sha256-UxnLdzz4tYBNmHkEO561veiUpxpR4iMlgHQL5dLLuTw=";
  };
}
