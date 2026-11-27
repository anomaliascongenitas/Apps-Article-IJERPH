############# Aba Mapa UFs #############

aba_mapa_uf = tabItem(
  "mapa_uf",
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
    br(),
    fluidRow(
      tags$div("Aplicativo atualizado em 30 de abril de 2026", 
               style =  "color: #b30000; font-weight: bold; font-size: 18px; margin-left: 15px;")
    ),
    titlePanel(
      "Mapa e Gráficos das Anomalias Congêntitas das Unidades Federativas"
    ),

    
    fluidRow(
      box(
        title = "Filtros",
        h3("Selecione o(s) grupo(s) de CID(s):", style = "line-height:0"),
        br(),
        checkboxGroupInput(label = NULL,
                           "mapa_uf_cid",
                           selected = 1,
                           choiceNames = cids_values2,
                           choiceValues = 1:9
        ),
        
        h3("Escolha o(s) ano(s) a ser(em) considerado(s):"),
        selectizeInput(
          "mapa_uf_ano",
          label = NULL,
          choices = anos[order(anos,decreasing = T)],
          selected = max(anos),
          multiple = TRUE
        ),
        h3("Selecione a variável de interesse:"),
        radioButtons(label = NULL,
                     "mapa_uf_variavel",
                     selected = 3,
                     choiceNames = variavel_opcoes,
                     choiceValues = 1:3
        ),
        
     
        
        background = "blue",
        width = 12
      )
    ),
    
    fluidRow(
      valueBoxOutput("box_populacao_uf", width = 4),
      valueBoxOutput("box_numero_casos_uf", width = 4),
      valueBoxOutput("box_prevalencia_uf", width = 4)
    ),
    #br(),
    fluidRow(
      box(
        title = "Mapa pela variável de interesse considerando os grupos de CIDs e anos selecionados",
        background = "blue",
        width = 12,
        leafletOutput("grafico_mapa_uf", height = "700px"),
        collapsible = TRUE
      )
    ),
    fluidRow(
      box(
        title = "Gráfico de barras da variável de interesse considerando os grupos de CIDs e anos selecionados",
        width = 6,
        background = "blue",
        plotlyOutput("grafico_barras_uf"),
        collapsible = TRUE
        
      ),
      box(
        title = "Serie temporal da variável de interesse considerando os grupos de CIDs e anos selecionados",
        width = 6,
        background =  "blue",
        plotlyOutput("grafico_serie_uf"),
        collapsible = TRUE
      )
    ), 
    fluidRow(
      box(
        title = "Gráfico de densidade da variável de interesse ao longo dos anos considerando os grupos de CIDs selecionados",
        background = "blue",
        #uiOutput("gerar_limite_dots_cid_uf"),
        plotlyOutput("plot_dots_uf"),
        width = 12,
        collapsible = TRUE
      )
    ), 
    fluidRow(
      box(
        title = "Gráfico da evolução da variável de interesse considerando os grupos de CIDs selecionados",
        background = "blue",
        selectizeInput("input_quadradinhos_uf",
                       label = "Escolha a(s) UF(s)",
                       choices = op_ufs,
                       multiple = T,
                       options = list(maxItems = 300, placeholder = 'Escolha a(s) UF(s)'),
                       selected = op_ufs),
        #uiOutput("teste"),
        plotlyOutput("plot_quadradinhos_uf"),
        width = 12,
        collapsible = TRUE
      )
    ), 
    fluidRow(
      column(
        width = 12,
        h2("Tabela de prevalência ao nascimento agrupada por cada grupo de CID de saúde selecionadas"),
        dataTableOutput("tabela_uf_1"),
        br(),
        downloadButton("downloadData_uf_1", "Download Tabela de dados")
      )
    ),
    
    hr(),
    
    fluidRow(
      column(
        width = 12,
        h2("Tabela de prevalência ao nascimento com apenas os grupos de CID's e anos selecionados"),
        dataTableOutput("tabela_uf_2"),
        br(),
        downloadButton("downloadData_uf_2", "Download Tabela de dados"),
        br(), br(), br()
      )
    )
    
  )
)
