library(shiny)
library(bslib)
library(dplyr)
library(ggplot2)
library(scales)

PROJECT_ROOT <- normalizePath("..")

source(file.path(PROJECT_ROOT, "05_domain_router", "domain_router.R"))
source(file.path(PROJECT_ROOT, "06_llm", "querychat_wrapper.R"))

ui <- fluidPage(
  theme = bs_theme(
    version = 5,
    bootswatch = "flatly"
  ),
  
  div(
    class = "p-4",
    h2("DataTalk - PoC"),
    p("Converse com dados reais usando linguagem natural."),
    hr()
  ),
  
  sidebarLayout(
    sidebarPanel(
      selectInput(
        "dominio",
        "Escolha o dominio:",
        choices = c("transporte", "saude", "financas")
      ),
      uiOutput("domain_info"),
      hr(),
      h5("Exemplos de perguntas"),
      uiOutput("examples")
    ),
    
    mainPanel(
      tabsetPanel(
        tabPanel("Chat", uiOutput("chat_ui")),
        tabPanel("Dashboard", uiOutput("dashboard_ui"))
      )
    )
  )
)

server <- function(input, output, session) {
  
  domain <- reactive({
    get_domain(input$dominio)
  })
  
  output$domain_info <- renderUI({
    d <- domain()
    tagList(
      strong(d$nome),
      p(d$descricao)
    )
  })
  
  output$examples <- renderUI({
    if (input$dominio == "transporte") {
      tags$ul(
        tags$li("Qual cidade tem mais corridas?"),
        tags$li("Qual a media de gorjeta por cidade?"),
        tags$li("Qual o faturamento medio?")
      )
    } else if (input$dominio == "saude") {
      tags$ul(
        tags$li("Quais doencas mais frequentes?"),
        tags$li("Qual estado tem mais internacoes?"),
        tags$li("Como evoluiu ao longo dos anos?")
      )
    } else if (input$dominio == "financas") {
      tags$ul(
        tags$li("Qual secretaria mais gasta?"),
        tags$li("Como evoluiu o orcamento?"),
        tags$li("Quais areas cresceram mais?")
      )
    }
  })
  
  qc <- reactive({
    create_querychat(domain())
  })
  
  output$chat_ui <- renderUI({
    qc()$ui()
  })
  
  observe({
    qc()$server()
  })

  rides_data <- reactive({
    if (input$dominio != "transporte") return(NULL)
    con <- domain()$con
    table_name <- DBI::dbQuoteIdentifier(con, domain()$tabela)
    sql <- paste0("SELECT * FROM ", table_name)
    DBI::dbGetQuery(con, sql)
  })

  output$dashboard_ui <- renderUI({
    if (input$dominio != "transporte") return(NULL)
    tagList(
      hr(),
      h4("Dashboard - Transporte"),
      layout_columns(
        fill = FALSE,
        value_box(
          title = "Total de Corridas",
          value = textOutput("rides_count")
        ),
        value_box(
          title = "Tarifa Media",
          value = textOutput("avg_fare")
        ),
        value_box(
          title = "Gorjeta Media",
          value = textOutput("avg_tip")
        )
      ),
      layout_columns(
        min_height = "350px",
        card(
          full_screen = TRUE,
          card_header("Corridas por Cidade (Pickup)"),
          plotOutput("rides_by_city")
        ),
        card(
          full_screen = TRUE,
          card_header("Distribuicao de Tarifas por Cidade"),
          plotOutput("fare_boxplot")
        )
      )
    )
  })

  output$rides_count <- renderText({
    df <- rides_data()
    validate(need(!is.null(df) && nrow(df) > 0, "N/A"))
    comma(nrow(df))
  })

  output$avg_fare <- renderText({
    df <- rides_data()
    validate(need(!is.null(df) && nrow(df) > 0, "N/A"))
    dollar(mean(df$fare_amount, na.rm = TRUE))
  })

  output$avg_tip <- renderText({
    df <- rides_data()
    validate(need(!is.null(df) && nrow(df) > 0, "N/A"))
    dollar(mean(df$tip_amount, na.rm = TRUE))
  })

  output$rides_by_city <- renderPlot({
    df <- rides_data()
    validate(need(!is.null(df) && nrow(df) > 0, "Sem dados."))
    df |>
      count(pickup_borough) |>
      mutate(pickup_borough = forcats::fct_reorder(pickup_borough, n)) |>
      ggplot(aes(x = n, y = pickup_borough)) +
      geom_col(fill = "#2c7fb8") +
      labs(x = "Numero de corridas", y = NULL)
  })

  output$fare_boxplot <- renderPlot({
    df <- rides_data()
    validate(need(!is.null(df) && nrow(df) > 0, "Sem dados."))
    df |>
      ggplot(aes(x = pickup_borough, y = fare_amount)) +
      geom_boxplot(color = "#2c7fb8") +
      labs(x = NULL, y = "Tarifa") +
      coord_flip()
  })
}

shinyApp(ui, server)
