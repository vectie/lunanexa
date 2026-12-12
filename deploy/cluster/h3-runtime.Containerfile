# The approved H3 media image supplies its own entrypoint for port 8080
# and reads the assignment at /var/lib/lunanexa/model/model. There is no
# default media provider. Build with a reviewed SHA-256 manifest digest.
ARG H3_RUNTIME_SHA256
FROM lunanexa-registry.lunanexa-registry.svc.cluster.local:5000/moon/h3-runtime@sha256:${H3_RUNTIME_SHA256}

ENV HOME=/tmp \
    HF_HOME=/tmp/huggingface \
    HF_HUB_OFFLINE=1
USER 65532:65532
EXPOSE 8080
