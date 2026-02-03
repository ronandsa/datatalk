library(DBI)
library(RPostgres)
library(httr)
library(readr)

setwd("C:/Users/User/Desktop/datatalk/")
# conexão
url <- Sys.getenv("DB_TRANSPORTE_URL")
parsed <- httr::parse_url(url)

con <- DBI::dbConnect(
  RPostgres::Postgres(),
  host = parsed$hostname,
  port = parsed$port,
  user = parsed$user,
  password = parsed$password,
  dbname = sub("^/", "", parsed$path),
  sslmode = "require"
)

# exemplo: dados sintéticos
set.seed(123)
n <- 1000

df <- data.frame(
  pickup_datetime = Sys.time() - runif(n, 0, 60*60*24*30),
  dropoff_datetime = Sys.time(),
  passenger_count = sample(1:4, n, TRUE),
  trip_distance = round(runif(n, 1, 20), 2),
  fare_amount = round(runif(n, 5, 60), 2),
  tip_amount = round(runif(n, 0, 15), 2),
  total_amount = round(runif(n, 10, 80), 2),
  pickup_borough = sample(c("Belo Horizonte","Sao Paulo","Rio de Janeiro"), n, TRUE),
  dropoff_borough = sample(c("Belo Horizonte","Sao Paulo","Rio de Janeiro"), n, TRUE)
)

DBI::dbWriteTable(con, "rides", df, append = TRUE)

DBI::dbDisconnect(con)

cat("Dados carregados com sucesso.\n")
