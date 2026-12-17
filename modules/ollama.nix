{ pkgs, ... }:

{
  # Local language models, for Zephy's local backend and for its glances at
  # the screen (see home/programs/zephy.nix). Built with CUDA so models run on
  # the NVIDIA GPU; it has 4 GiB, which fits one model of about 4B parameters.
  # A model is unloaded after five idle minutes, letting the GPU sleep again.
  # Listens on 127.0.0.1:11434 only. Models live in /var/lib/ollama; fetch
  # one with `ollama pull qwen3-vl:4b`.
  services.ollama = {
    enable = true;
    package = pkgs.ollama-cuda;
  };
}
