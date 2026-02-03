## DataTalk - PoC

Aplicacao Shiny que permite conversar com dados usando linguagem natural.
O app organiza o acesso a multiplos dominios (transporte, saude, financas),
conecta em um Postgres e usa o pacote `querychat` para gerar o chat.

Atualmente o dashboard visual esta implementado apenas para o dominio
`transporte` (tabela `rides`).

## Estrutura do projeto

- `01_config/`
  - `domains.yml`: definicao de dominios, descricao, variavel de ambiente e tabela principal.
  - `.Renviron.example`: chaves das variaveis de ambiente.
- `02_db/`
  - `create_tables.sql`: cria a tabela `rides`.
  - `run_create_tables.R`: cria tabela no banco de transporte.
- `03_load_data/`
  - `load_transporte.R`: gera e carrega dados sinteticos para `rides`.
- `04_connections/`
  - `connect_generic.R`: funcao generica de conexao Postgres.
- `05_domain_router/`
  - `domain_router.R`: resolve dominio, valida e abre conexao.
- `06_llm/`
  - `querychat_wrapper.R`: cria o objeto `QueryChat`.
- `07_app/`
  - `app.R`: app Shiny com chat e dashboard de transporte.

## Requisitos

- R (4.2+ recomendado)
- Pacotes R:
  - `shiny`, `bslib`, `DBI`, `RPostgres`, `httr`, `yaml`, `querychat`
  - `dplyr`, `ggplot2`, `scales` (para dashboard)

## Configuracao

Defina as variaveis de ambiente (exemplo em `01_config/.Renviron.example`):

```
DB_TRANSPORTE_URL=
DB_SAUDE_URL=
DB_FINANCAS_URL=
OPENAI_API_KEY=
```

No Windows, voce pode colocar isso em um arquivo `.Renviron` pessoal
ou exportar na sessao antes de rodar o app.

## Preparar o banco de transporte

1. Criar a tabela `rides`:

```
R -e "source('02_db/run_create_tables.R')"
```

2. Carregar dados sinteticos:

```
R -e "source('03_load_data/load_transporte.R')"
```

## Rodar o app

No terminal:

```
R -e "shiny::runApp('07_app')"
```

Ou no console do R:

```
shiny::runApp('07_app')
```

## Docker (imagem unica)

Build da imagem:

```
docker build -t datatalk .
```

Rodar o container (defina as variaveis de ambiente do banco e da OpenAI):

```
docker run --rm -p 3838:3838 ^
  -e DB_TRANSPORTE_URL=... ^
  -e DB_SAUDE_URL=... ^
  -e DB_FINANCAS_URL=... ^
  -e OPENAI_API_KEY=... ^
  datatalk
```

Depois acesse: `http://localhost:3838/07_app`

## Observacoes

- O dashboard so aparece para o dominio `transporte`.
- Os dominios `saude` e `financas` ficam para uma proxima etapa. A ideia de
  inclui-los e demonstrar a possibilidade de agrupar schemas ou tabelas e
  permitir que o usuario mude de contexto quando quiser.

## Como o projeto foi criado

Esta PoC foi criada para validar a funcionalidade fim a fim. O foco foi usar
o pacote `querychat` (disponivel para R e Python) para gerar uma experiencia
de chat em cima de dados estruturados. Para viabilizar o teste rapidamente,
foi criado um banco sintetico no Postgres com dados de transporte, sem custo
real associado. Nesta etapa nao estamos discutindo governanca, acesso, LGPD,
seguranca ou controles organizacionais; a ideia foi avaliar a funcionalidade
em si e a viabilidade tecnica do fluxo.
