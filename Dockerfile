FROM rocker/verse
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      libudunits2-dev \
      libudunits2-0 \
      libproj25 \
      libproj-dev \
      libgdal-dev \
      libgeos-dev \
      libsqlite3-dev && \
    rm -rf /var/lib/apt/lists/*
    
RUN R -e "install.packages(c('units', 'sf'))"
