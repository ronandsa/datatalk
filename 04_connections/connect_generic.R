library(DBI)
library(RPostgres)
library(httr)

connect_db <- function(db_url) {
  
  parsed <- httr::parse_url(db_url)
  
  DBI::dbConnect(
    RPostgres::Postgres(),
    host = parsed$hostname,
    port = parsed$port,
    user = parsed$user,
    password = parsed$password,
    dbname = sub("^/", "", parsed$path),
    sslmode = "require"
  )
}
