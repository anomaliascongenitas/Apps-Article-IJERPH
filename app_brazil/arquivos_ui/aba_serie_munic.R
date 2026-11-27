############# Aba Série Municípios #############

aba_serie_munic <- tabItem(
  "serie_munic",
  fluidPage(
    fluidRow(
      column(
        width = 12,
        tags$img(
          src = "todos_logos_projeto.png",
          style = "width: 100%; height: auto; display: block;"
        )
      )
    ),
    
    titlePanel(
      "Série Temporal das Anomalias Congênitas por Município"
    ),
    fluidRow(
      box(
        title = "Filtros",
        h3("Selecione o(s) grupo(s) de CID(s):", style = "line-height:0"),
        br(),
        checkboxGroupInput(label = NULL,
                           "serie_munic_cid",
                           selected = 1,
                           choiceNames = cids_values2,
                           choiceValues = 1:9
        ),

        h3("Selecione a variável de interesse:"),
        radioButtons(label = NULL,
                     "serie_munic_variavel",
                     selected = variavel_opcoes2[3],
                     choiceNames = variavel_opcoes,
                     choiceValues = variavel_opcoes2
        ),
        h3("Digite os municípios de interesse:"),
        selectizeInput("serie_munic",
                       label = "Escolha a(s) Município(s)",
                       choices = nomes_munic,
                       multiple = T,
                       options = list(maxItems = 100, placeholder = 'Escolha a(s) Município(s)'),
                       selected = nomes_munic[2616]),
        
        background = "blue",
        width = 12
      )
    ),
    br(),
    fluidRow(
      mainPanel(
        uiOutput("teste2"),
        plotlyOutput("aba_serie_munic", height = "600px"),
        width = 12
      )
    ),
    br(),
    br()

  )
)
