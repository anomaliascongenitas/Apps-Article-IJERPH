############# Aba Série UF #############

aba_serie_uf <- tabItem(
  "serie_uf",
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
      "Série Temporal das Anomalias Congênitas por Unidade Federativa"
    ),
    fluidRow(
      box(
        title = "Filtros",
        h3("Selecione o(s) grupo(s) de CID(s):", style = "line-height:0"),
        br(),
        checkboxGroupInput(label = NULL,
                           "serie_uf_cid",
                           selected = 1,
                           choiceNames = cids_values2,
                           choiceValues = 1:9
        ),
        h3("Selecione a variável de interesse:"),
        radioButtons(label = NULL,
                     "serie_uf_variavel",
                     selected = variavel_opcoes2[3],
                     choiceNames = variavel_opcoes,
                     choiceValues = variavel_opcoes2
        ),
        h3("Digite as unidades federativas de interesse:"),
        selectizeInput("serie_uf",
                       label = "Escolha a(s) UF(s)",
                       choices = op_ufs,
                       multiple = T,
                       options = list(maxItems = 300, placeholder = 'Escolha a(s) UF(s)'),
                       selected = op_ufs[23]),
        
        background = "blue",
        width = 12
      )
    ),
    br(),
    fluidRow(
      mainPanel(
        plotlyOutput("aba_serie_ufs", height = "600px"),
        width = 12
      )
    ),
    br(),
    br()
  )
)
