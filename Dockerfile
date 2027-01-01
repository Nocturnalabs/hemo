# hemo with everything it needs to turn a film folder into an MP4.
FROM debian:trixie-slim AS body
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates clang curl ffmpeg fonts-dejavu-core git lld \
 && rm -rf /var/lib/apt/lists/*
ARG BLOOD=0.0.30
ARG BLOOD_SHA256=634709a5df3dcea0b6922ad6d48c426cfe92987f1457c4a13e678ab4915cf1ab
RUN curl -fsSL -o /tmp/blood.tar.gz "https://github.com/anomalyco/blood/releases/download/v${BLOOD}/blood-${BLOOD}-linux-x86_64.tar.gz" \
 && echo "${BLOOD_SHA256}  /tmp/blood.tar.gz" | sha256sum -c - \
 && mkdir -p /opt/blood \
 && tar -xzf /tmp/blood.tar.gz -C /opt/blood \
 && rm /tmp/blood.tar.gz
ENV PATH="/opt/blood:${PATH}"
# Blood clones its whole repository to get its packages. Give it a copy of just this version;
# package.lock still checks the commit and the hash of every package.
RUN git -c http.version=HTTP/1.1 clone -q --bare --depth 1 -b "v${BLOOD}" https://github.com/anomalyco/blood.git /opt/blood-packages \
 && git config --global url."file:///opt/blood-packages".insteadOf https://github.com/anomalyco/blood.git
WORKDIR /hemo
# Packages are fetched in their own layer, which is reused until their list changes.
COPY workspace.blood package.lock ./
COPY engine/package.blood engine/
COPY films/dress-up/package.blood films/dress-up/
RUN blood pkg fetch
COPY engine engine
COPY films films

# `docker build --target test .` runs every check; the two halves run side by side.
FROM body AS tes
RUN blood check && blood test --engine native && touch /lolos

FROM body AS render
RUN mkdir -p out \
 && blood build dress_up.main -o out/dress-up \
 && out/dress-up -o out/dress-up.mp4 \
 && test "$(ffprobe -v error -count_packets -select_streams v:0 -show_entries stream=nb_read_packets -of csv=p=0 out/dress-up.mp4)" = 456

FROM scratch AS test
COPY --from=tes /lolos /
COPY --from=render /hemo/out/dress-up.mp4 /

FROM body
LABEL org.opencontainers.image.source="https://github.com/Nocturnalabs/hemo" \
      org.opencontainers.image.description="A video engine with organs: code goes in, MP4 comes out." \
      org.opencontainers.image.licenses="MIT"
COPY LICENSE ./
COPY docker/hemo /usr/local/bin/hemo
# Do not compile here: some versions of Docker cannot move folders out of an image, and Blood then refuses to
# build with the cache that this leaves behind.
RUN chmod +x /usr/local/bin/hemo
ENTRYPOINT ["hemo"]
