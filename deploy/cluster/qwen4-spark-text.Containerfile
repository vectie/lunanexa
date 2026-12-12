# vLLM Qwen 4 release image, linux/arm64. An offline builder can load this
# exact base first and use its local tag after verifying the manifest and image.
ARG BASE_IMAGE=vllm/vllm-openai@sha256:d835af2c76ac370346ada7d8e8e61152fbf0a401b03f7732be3039fb49951d67
FROM ${BASE_IMAGE}

RUN groupadd --gid 65532 lunanexa && \
    useradd --uid 65532 --gid 65532 --no-create-home --home-dir /tmp lunanexa

ENV HOME=/tmp \
    HF_HOME=/tmp/huggingface \
    HF_HUB_OFFLINE=1 \
    VLLM_WORKER_MULTIPROC_METHOD=spawn \
    FLASHINFER_DISABLE_VERSION_CHECK=1 \
    PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True

USER 65532:65532
EXPOSE 8080
ENTRYPOINT ["vllm", "serve", "/var/lib/lunanexa/model/model", "--host", "0.0.0.0", "--port", "8080", "--served-model-name", "qwen4-35b-a3b", "--trust-remote-code", "--language-model-only", "--tensor-parallel-size", "1", "--max-model-len", "524288", "--max-num-seqs", "1", "--max-num-batched-tokens", "2048", "--gpu-memory-utilization", "0.52", "--kv-cache-dtype", "fp8", "--attention-config.indexer_kv_dtype", "fp8", "--engram-config", "{\"disk_offload\":true}", "--disable-flashinfer-autotune", "--enforce-eager", "--enable-auto-tool-choice", "--tool-call-parser", "qwen4", "--reasoning-parser", "qwen4", "--default-chat-template-kwargs", "{\"enable_thinking\":false}", "--speculative-config", "{\"method\":\"mtp\",\"num_speculative_tokens\":3,\"index_share_for_mtp_iteration\":true}"]
