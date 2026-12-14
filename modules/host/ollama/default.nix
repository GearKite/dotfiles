{
  lib,
  unstable,
  ...
}:
{
  services.ollama = {
    enable = true;
    package = lib.mkDefault unstable.ollama-cuda;
    environmentVariables = {
      OLLAMA_CONTEXT_LENGTH = "256000";
    };
  };

  allowed-unfree = [
    "cuda_cudart"
    "libcublas"
    "cuda_cccl"
    "cuda_nvcc"
    "libnvvm"
    "cccl"
    "cuda_crt"
  ];
}
