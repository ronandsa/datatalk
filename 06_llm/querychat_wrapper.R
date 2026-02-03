library(querychat)

create_querychat <- function(domain) {
  
  QueryChat$new(
    data_source = domain$con,
    table = domain$tabela
  )
}

