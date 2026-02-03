library(yaml)
library(DBI)

# raiz do projeto = pasta acima do app
PROJECT_ROOT <- normalizePath("..")

source(file.path(PROJECT_ROOT, "04_connections", "connect_generic.R"))

get_domain <- function(domain_key) {
  
  domains <- yaml::read_yaml(
    file.path(PROJECT_ROOT, "01_config", "domains.yml")
  )
  
  if (!domain_key %in% names(domains)) {
    stop("Domínio inválido.")
  }
  
  d <- domains[[domain_key]]
  
  db_url <- Sys.getenv(d$env_var)
  if (db_url == "") stop("Variavel de ambiente nao encontrada.")
  
  con <- connect_db(db_url)
  
  list(
    key = domain_key,
    nome = d$nome,
    descricao = d$descricao,
    tabela = d$tabela_principal,
    con = con
  )
}
