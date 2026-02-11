FROM debian:bookworm-slim

RUN dpkg --add-architecture i386 \
    && apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl lib32gcc-s1 lib32stdc++6 \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /opt/steam \
    && curl -sSL "https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz" | tar zxvf - -C /opt/steam

RUN mkdir -p /opt/hlds /root/.steam && ln -sf /opt/hlds /root/.steam/sdk32
RUN ln -sf /opt/steam /opt/hlds/steamcmd

COPY steamcmd_hlds.txt /tmp/steamcmd_hlds.txt

RUN /opt/steam/steamcmd.sh +runscript /tmp/steamcmd_hlds.txt
RUN if [ -d /opt/hlds/Half-Life ]; then cp -a /opt/hlds/Half-Life/. /opt/hlds/ && rm -rf /opt/hlds/Half-Life; fi
RUN test -f /opt/hlds/hlds_run || (echo "HLDS download failed" && exit 1)

COPY assets/steam_appid.txt /opt/hlds/steam_appid.txt

RUN mkdir -p /opt/hlds/cstrike/cfg
COPY assets/server.cfg /opt/hlds/cstrike/cfg/server.cfg
COPY assets/mapcycle.txt /opt/hlds/cstrike/cfg/mapcycle.txt

COPY hlds_run.sh /bin/hlds_run.sh
RUN chmod +x /bin/hlds_run.sh

WORKDIR /opt/hlds

EXPOSE 27015/udp 27015/tcp 27020/udp

ENTRYPOINT ["/bin/hlds_run.sh"]
