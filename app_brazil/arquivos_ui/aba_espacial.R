############# Aba Comaparações Prevalências e Análises Espaciais #############

aba_espacial = tabItem(
  "espacial",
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
      "Comparação das regiões e UFs e Análise espacial das Anomalias Congênitas"
    ),

    
    fluidRow(
      box(
        title = "Filtro",
        h3("Selecione o(s) grupo(s) de CID(s):", style = "line-height:0"),
        br(),
        checkboxGroupInput(label = NULL,
                           "mapa_espacial_cid",
                           selected = 1:9,
                           choiceNames = cids_values2,
                           choiceValues = 1:9
        ),
        
        background = "blue",
        width = 12
      )
    ),
    fluidRow(
      box(
        width = 12,
        title = "Comparações das regiões UFs",
        status = "primary",
        solidHeader = TRUE,
        
        p("As prevalências regionais e estaduais são comparadas à prevalência do restante do Brasil por meio do teste de duas proporções. Os valores de p são ajustados pelo método de Bonferroni, com nível de significância de 5%. 
          A análise considera o total de nascidos vivos entre 2010 e 2025, conforme os grupos de anomalias selecionados.")
        )),
      
    
    fluidRow(
      box(
        title = "Mapa com as comparações:",
        background = "blue",
        width = 12,
        radioButtons(
          inputId = "nivel_mapa",
          label = "Visualizar mapa por:",
          choices = c(
            "Unidades Federativas" = "uf",
            "Regiões" = "regiao"
          ),
          selected = "uf",
          inline = TRUE
        ),
        leafletOutput("grafico_mapa_brasil", height = "700px"),
        collapsible = TRUE
      )
    ),
        
    fluidRow(
      box(
        width = 12,
        title = "Análise espacial por Unidade Federativa - LISA",
        status = "primary",
        solidHeader = TRUE,
        p("O Índice Global de Moran é utilizado para avaliar a existência de autocorrelação espacial entre as prevalências municipais. Complementarmente, a análise de indicadores locais de associação espacial (LISA) permite identificar agrupamentos de municípios com prevalências semelhantes (Alto-Alto e Baixo-Baixo) ou discrepantes (Alto-Baixo e Baixo-Alto). 
          A análise considera o total de nascimentos de todos os anos disponíveis (2010–2025), conforme os grupos de anomalias selecionados.")
      )),
    fluidRow(
      box(
        title = "Filtro",
        h3("Selecione uma UF:"),
        selectInput(
          inputId = "mapa_munic_uf",
          label = NULL,
          choices = setNames(
            as.character(op_ufs_munic2[op_ufs_munic2 != "53"]),
            op_ufs_munic[op_ufs_munic2 != "53"]
          ),
          selected = "43"
        ),
        
        background = "blue",
        width = 12)),
   br(),

   fluidRow(
     valueBoxOutput("box_moran_global", width = 4),
     valueBoxOutput("box_lisa_hh", width = 4),
     valueBoxOutput("box_lisa_ll", width = 4)
   ),
   
   fluidRow(
     box(
       title = "Mapa de agrupamentos espaciais (LISA)",
       background = "blue",
       width = 12,
       leafletOutput("grafico_mapa_moran", height = "700px"),
       collapsible = TRUE
     ),
     
   ),
   fluidRow(
     box(
         title = "Diagrama de dispersão de Moran",
         width = 12,
         plotlyOutput("grafico_dispersao_moran", height = "550px")
       )
     )
     
   
    
 
  )
)

