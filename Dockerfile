FROM rocker/shiny:4.3.3

RUN apt-get update && apt-get install -y \
    libssl-dev \
    libcurl4-openssl-dev \
    libpq-dev \
  && rm -rf /var/lib/apt/lists/*

RUN R -e "install.packages(c('shiny','bslib','dplyr','ggplot2','scales','DBI','RPostgres','httr','yaml','querychat'), repos='https://cloud.r-project.org')"

WORKDIR /srv/shiny-server
COPY . /srv/shiny-server

EXPOSE 3838
