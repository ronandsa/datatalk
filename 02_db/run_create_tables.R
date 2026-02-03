
setwd("C:/Users/User/Desktop/datatalk/")



library(DBI)
library(RPostgres)
library(httr)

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


sql <- readLines("02_db/create_tables.sql")
DBI::dbExecute(con, paste(sql, collapse = "\n"))

DBI::dbDisconnect(con)

cat("Tabela criada com sucesso.\n")
