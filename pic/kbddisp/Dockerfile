#Global Vars
ARG XC8_VERSION=3.10
ARG DFP_VERSION=1.3.42

# Build stage
FROM ubuntu:22.04 AS builder
RUN apt-get update && apt-get install -y \
    wget \
    unzip \
    && rm -rf /var/lib/apt/lists/*
ARG XC8_VERSION
ARG DFP_VERSION
ENV XC8_VERSION=${XC8_VERSION}
ENV DFP_VERSION=${DFP_VERSION}
ENV MICROCHiP_BASE_URL=https://ww1.microchip.com/downloads/aemDocuments/documents/DEV/ProductDocuments/SoftwareTools
RUN wget ${MICROCHiP_BASE_URL}/xc8-v${XC8_VERSION}-full-install-linux-x64-installer.run
RUN chmod +x xc8-v${XC8_VERSION}-full-install-linux-x64-installer.run
RUN ./xc8-v${XC8_VERSION}-full-install-linux-x64-installer.run --mode unattended --netservername "localhost" --prefix /opt/microchip/xc8
RUN rm xc8-v${XC8_VERSION}-full-install-linux-x64-installer.run
RUN wget https://packs.download.microchip.com/Microchip.PIC16Fxxx_DFP.${DFP_VERSION}.atpack
RUN mkdir -p /opt/microchip/xc8/v${XC8_VERSION}/dfp/Microchip/PIC16Fxxx_DFP/${DFP_VERSION}
RUN unzip Microchip.PIC16Fxxx_DFP.${DFP_VERSION}.atpack -d /opt/microchip/xc8/v${XC8_VERSION}/dfp/Microchip/PIC16Fxxx_DFP/${DFP_VERSION}
RUN ls -l /opt/microchip/xc8/pic-as/bin | grep pic-as || echo "ERROR: pic-as not found in /opt/microchip/xc8/bin"
RUN ls -l /opt/microchip/xc8/v${XC8_VERSION}/pic/include/proc | grep p16f720.inc || echo "ERROR: p16f720.inc not found"
RUN ls -l /opt/microchip/xc8/pic/include | grep xc.inc || echo "ERROR: xc.inc not found"
RUN ls -l /opt/microchip/xc8/v${XC8_VERSION}/dfp/Microchip/PIC16Fxxx_DFP/${DFP_VERSION} || echo "ERROR: DFP directory not found"

# Final stage
FROM ubuntu:22.04
RUN apt-get update && apt-get install -y make nano && rm -rf /var/lib/apt/lists/*
COPY --from=builder /opt/microchip/xc8 /opt/microchip/xc8
ARG XC8_VERSION
ARG DFP_VERSION
ENV XC8_VERSION=${XC8_VERSION}
ENV DFP_VERSION=${DFP_VERSION}
ENV PATH="/opt/microchip/xc8/bin:/opt/microchip/xc8/pic/bin:/opt/microchip/xc8/pic-as/bin:${PATH}"
ENV XC8_INCLUDE="/opt/microchip/xc8/pic/include"
WORKDIR /app
COPY main.s uart.inc macros.inc Makefile ./
RUN which pic-as || echo "ERROR: pic-as not found in PATH"
RUN ls -l /opt/microchip/xc8/pic/include | grep xc.inc || echo "ERROR: xc.inc not found"
CMD ["make"]

