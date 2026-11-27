############# Server comparações #############

analise_gistar_brasil <- reactive({
  
  req(input$mapa_espacial_cid)
  req(input$nivel_mapa)
  
  # Identificar a região de cada UF
  identificar_regiao <- function(uf) {
    
    case_when(
      uf %in% c("11", "12", "13", "14", "15", "16", "17") ~ "Norte",
      uf %in% c("21", "22", "23", "24", "25", "26", "27", "28", "29") ~ "Nordeste",
      uf %in% c("31", "32", "33", "35") ~ "Sudeste",
      uf %in% c("41", "42", "43") ~ "Sul",
      uf %in% c("50", "51", "52", "53") ~ "Centro-Oeste",
      TRUE ~ NA_character_
    )
  }
  
  # --------------------------------
  # Banco de anomalias
  # --------------------------------
  
  banco_anomalias_aux <- banco_anomalias %>%
    mutate(
      CODMUNRES = as.character(CODMUNRES),
      UF = substr(CODMUNRES, 1, 2),
      REGIAO = identificar_regiao(UF)
    ) %>%
    filter(
      cid_num %in% input$mapa_espacial_cid
    ) %>%
    distinct(ID, .keep_all = TRUE)
  
  # --------------------------------
  # Banco de nascimentos
  # --------------------------------
  
  banco_nascimentos_aux <- banco_nascimentos %>%
    mutate(
      CODMUNRES = as.character(CODMUNRES),
      UF = substr(CODMUNRES, 1, 2),
      REGIAO = identificar_regiao(UF)
    )
  
  # Escolher nível de agregação
  if (input$nivel_mapa == "uf") {
    
    banco_anomalias_aux <- banco_anomalias_aux %>%
      group_by(grupo = UF) %>%
      summarise(
        n_anomalias = n(),
        .groups = "drop"
      )
    
    banco_nascimentos_aux <- banco_nascimentos_aux %>%
      group_by(grupo = UF) %>%
      summarise(
        n_nascimentos = sum(n_nasc_vivos, na.rm = TRUE),
        .groups = "drop"
      )
    
  } else {
    
    banco_anomalias_aux <- banco_anomalias_aux %>%
      group_by(grupo = REGIAO) %>%
      summarise(
        n_anomalias = n(),
        .groups = "drop"
      )
    
    banco_nascimentos_aux <- banco_nascimentos_aux %>%
      group_by(grupo = REGIAO) %>%
      summarise(
        n_nascimentos = sum(n_nasc_vivos, na.rm = TRUE),
        .groups = "drop"
      )
    
  }
  
  # --------------------------------
  # Juntar informações
  # --------------------------------
  
  banco <- banco_nascimentos_aux %>%
    left_join(
      banco_anomalias_aux,
      by = "grupo"
    ) %>%
    mutate(
      n_anomalias = coalesce(n_anomalias, 0),
      prevalencia = n_anomalias / n_nascimentos * 10000
    )
  
  total_anomalias <- sum(banco$n_anomalias, na.rm = TRUE)
  total_nascimentos <- sum(banco$n_nascimentos, na.rm = TRUE)
  
  prevalencia_brasil <- total_anomalias /
    total_nascimentos * 10000
  
  # --------------------------------
  # Testes estatísticos
  # --------------------------------
  
  banco <- banco %>%
    rowwise() %>%
    mutate(
      
      n_anomalias_restante =
        total_anomalias - n_anomalias,
      
      n_nascimentos_restante =
        total_nascimentos - n_nascimentos,
      
      prevalencia_restante =
        n_anomalias_restante /
        n_nascimentos_restante * 10000,
      
      p_valor = if (
        n_nascimentos > 0 &&
        n_nascimentos_restante > 0
      ) {
        
        prop.test(
          x = c(
            n_anomalias,
            n_anomalias_restante
          ),
          n = c(
            n_nascimentos,
            n_nascimentos_restante
          ),
          correct = FALSE
        )$p.value
        
      } else {
        NA_real_
      }
      
    ) %>%
    ungroup() %>%
    mutate(
      
      p_ajustado = p.adjust(
        p_valor,
        method = "bonferroni"
      ),
      
      classificacao = case_when(
        
        p_ajustado < 0.05 &
          prevalencia > prevalencia_restante ~
          "Acima das demais áreas",
        
        p_ajustado < 0.05 &
          prevalencia < prevalencia_restante ~
          "Abaixo das demais áreas",
        
        TRUE ~ "Sem diferença significativa"
      )
    )
  
  # --------------------------------
  # Construir mapa conforme seleção
  # --------------------------------
  
  if (input$nivel_mapa == "uf") {
    
    mapa_final <- mapa_uf %>%
      mutate(
        grupo = as.character(CODUF),
        nome_area = NM_ESTADO
      ) %>%
      left_join(
        banco,
        by = "grupo"
      )
    
  } else {
    
    mapa_final <- mapa_uf %>%
      mutate(
        UF = as.character(CODUF),
        REGIAO = identificar_regiao(UF)
      ) %>%
      group_by(REGIAO) %>%
      summarise(
        geometry = sf::st_union(geometry),
        .groups = "drop"
      ) %>%
      mutate(
        grupo = REGIAO,
        nome_area = REGIAO
      ) %>%
      left_join(
        banco,
        by = "grupo"
      )
    
  }
  
  list(
    mapa = mapa_final,
    prevalencia_brasil = prevalencia_brasil
  )
  
})


# --------------------------------
# Exibir Mapa
# --------------------------------
output$grafico_mapa_brasil <- renderLeaflet({
  
  resultado <- analise_gistar_brasil()
  
  mapa <- resultado$mapa %>%
    st_transform(4326)
  
  cores_ufs <- c(
    "Acima das demais áreas" = "#08519C",
    "Abaixo das demais áreas" = "#B2182B",
    "Sem diferença significativa" = "#D9D9D9"
  )
  
  pal <- colorFactor(
    palette = cores_ufs,
    domain = names(cores_ufs),
    levels = names(cores_ufs)
  )
  
  tipo_area <- if (input$nivel_mapa == "uf") {
    "estadual"
  } else {
    "regional"
  }
  
  tipo_comparacao <- if (input$nivel_mapa == "uf") {
    "demais UFs"
  } else {
    "demais regiões"
  }
  
  leaflet(mapa) %>%
    
    addProviderTiles(
      providers$OpenStreetMap.Mapnik
    ) %>%
    
    addPolygons(
      fillColor = ~pal(classificacao),
      weight = 1,
      opacity = 1,
      color = "gray",
      fillOpacity = 0.8,
      
      highlight = highlightOptions(
        weight = 3,
        color = "#333333",
        fillOpacity = 0.9,
        bringToFront = TRUE
      ),
      
      label = ~paste0(
        nome_area,
        "<br>Prevalência ", tipo_area, ": ",
        round(prevalencia, 3),
        "<br>Prevalência das ", tipo_comparacao, ": ",
        round(prevalencia_restante, 3),
        "<br>Diferença nas prevalências: ",
        round(prevalencia - prevalencia_restante, 3),
        "<br>P-valor ajustado: ",
        ifelse(
          p_ajustado < 0.001,
          "< 0,001",
          format(
            round(p_ajustado, 3),
            nsmall = 3,
            decimal.mark = ","
          )
        ),
        "<br>Classificação: ",
        classificacao
      ) %>%
        lapply(htmltools::HTML),
      
      labelOptions = labelOptions(
        style = list(
          "font-weight" = "normal",
          padding = "6px 11px"
        ),
        textsize = "13px",
        opacity = 0.9,
        direction = "auto"
      )
    ) %>%
    
    addLegend(
      position = "bottomright",
      colors = unname(cores_ufs),
      labels = names(cores_ufs),
      title = "Comparação das prevalências",
      opacity = 0.8
    ) %>%
    
    addScaleBar(
      position = "bottomleft"
    )
  
})


# --------------------------------
# Cálculo I de moran e Lisa
# --------------------------------
analise_moran <- reactive({
  
  req(input$mapa_munic_uf)
  req(input$mapa_espacial_cid)
  
  uf_selecionada <- as.character(input$mapa_munic_uf)
  
  banco_anomalias_aux <- banco_anomalias %>%
    mutate(CODMUNRES = as.character(CODMUNRES)) %>%
    filter(
      cid_num %in% input$mapa_espacial_cid,
      substr(as.character(CODMUNRES), 1, 2) == uf_selecionada
    ) %>%
    distinct(ID, .keep_all = TRUE) %>%
    group_by(CODMUNRES) %>%
    summarise(
      n_anomalias = n(),
      .groups = "drop"
    )
  
  banco_nascimentos_aux <- banco_nascimentos %>%
    mutate(CODMUNRES = as.character(CODMUNRES)) %>%
    filter(
      substr(as.character(CODMUNRES), 1, 2) == uf_selecionada
    ) %>%
    group_by(CODMUNRES) %>%
    summarise(
      n_nascimentos = sum(n_nasc_vivos, na.rm = TRUE),
      NOMEMUN = first(NOMEMUN),
      .groups = "drop"
    )
  
  banco <- banco_nascimentos_aux %>%
    left_join(
      banco_anomalias_aux,
      by = "CODMUNRES"
    ) %>%
    mutate(
      n_anomalias = coalesce(n_anomalias, 0),
      prevalencia = ifelse(
        n_nascimentos > 0,
        n_anomalias / n_nascimentos * 10000,
        NA_real_
      )
    )
  
  mapa_uf <- mapa_municipios %>%
    mutate(
      codigo_ibge = as.character(codigo_ibge)
    ) %>%
    filter(
      substr(as.character(CD_GEOCMU), 1, 2) == uf_selecionada
    ) %>%
    left_join(
      banco,
      by = c("codigo_ibge" = "CODMUNRES")
    ) %>%
    st_as_sf() %>%
    st_make_valid()
  
  
  mapa_analise <- mapa_uf %>%
    filter(
      !is.na(prevalencia),
      is.finite(prevalencia)
    )
  
  req(nrow(mapa_analise) >= 3)
  req(sd(mapa_analise$prevalencia) > 0)
  
  vizinhanca <- spdep::poly2nb(
    mapa_analise,
    queen = TRUE
  )
  
  pesos <- spdep::nb2listw(
    vizinhanca,
    style = "W",
    zero.policy = TRUE
  )
  
  # I de Moran Global
  moran_global <- spdep::moran.test(
    mapa_analise$prevalencia,
    listw = pesos,
    zero.policy = TRUE
  )
  
  # LISA
  lisa <- spdep::localmoran(
    mapa_analise$prevalencia,
    listw = pesos,
    zero.policy = TRUE
  )
  
  lisa <- as.data.frame(lisa)
  
  coluna_p <- grep(
    "^Pr\\(",
    names(lisa),
    value = TRUE
  )[1]
  
  p_lisa <- lisa[[coluna_p]]
  
  valores_padronizados <- as.numeric(
    scale(mapa_analise$prevalencia)
  )
  
  lag_espacial <- spdep::lag.listw(
    pesos,
    valores_padronizados,
    zero.policy = TRUE
  )
  
  mapa_analise$cluster <- case_when(
    
    valores_padronizados > 0 &
      lag_espacial > 0 &
      p_lisa < 0.05 ~ "Alto-Alto",
    
    valores_padronizados < 0 &
      lag_espacial < 0 &
      p_lisa < 0.05 ~ "Baixo-Baixo",
    
    valores_padronizados < 0 &
      lag_espacial > 0 &
      p_lisa < 0.05 ~ "Baixo-Alto",
    
    valores_padronizados > 0 &
      lag_espacial < 0 &
      p_lisa < 0.05 ~ "Alto-Baixo",
    
    TRUE ~ "Não significativo"
  )
  
  mapa_analise$Ii <- lisa$Ii
  mapa_analise$p_lisa <- p_lisa
  mapa_analise$z_prevalencia <- valores_padronizados
  mapa_analise$lag_espacial <- lag_espacial
  
  mapa_final <- mapa_uf %>%
    left_join(
      mapa_analise %>%
        st_drop_geometry() %>%
        select(codigo_ibge, cluster, Ii, p_lisa),
      by = "codigo_ibge"
    ) %>%
    
    mutate(
      cluster = coalesce(cluster, "Sem dados")
    )
  
  dados_dispersao <- mapa_analise %>%
    st_drop_geometry() %>%
    select(
      codigo_ibge,
      NOMEMUN,
      z_prevalencia,
      lag_espacial,
      cluster
    )
  
  inclinacao_moran <- as.numeric(
    moran_global$estimate[1]
  )
  
  list(
    mapa = mapa_final,
    moran = moran_global,
    dispersao = dados_dispersao,
    inclinacao = inclinacao_moran,
    n_hh = sum(mapa_analise$cluster == "Alto-Alto"),
    n_ll = sum(mapa_analise$cluster == "Baixo-Baixo")
  )
  
})


# --------------------------------
# Caixas com resultados
# --------------------------------
output$box_moran_global <- renderValueBox({
  
  resultado <- analise_moran()
  
  valor_i <- unname(
    resultado$moran$estimate[["Moran I statistic"]]
  )
  
  valor_p <- resultado$moran$p.value
  p_formatado <- if (valor_p < 0.001) {
    "< 0,001"
  } else {
    formatC(
      valor_p,
      format = "f",
      digits = 3,
      decimal.mark = ","
    )
  }
  valueBox(
    value = round(valor_i, 4),
    subtitle = paste0(
      "Índice Global de Moran (p-valor = ",
      p_formatado,
      ")"
    ),
    icon = icon("globe"),
    color = "blue"
  )
  
})


output$box_lisa_hh <- renderValueBox({
  resultado <- analise_moran()
  valueBox(
    value = resultado$n_hh,
    subtitle = "Municípios Alto-Alto",
    icon = icon("arrow-up"),
    color = "red"
  )
  
})


output$box_lisa_ll <- renderValueBox({
  resultado <- analise_moran()
  valueBox(
    value = resultado$n_ll,
    subtitle = "Municípios Baixo-Baixo",
    icon = icon("arrow-down"),
    color = "aqua"
  )
  
})

# --------------------------------
# Mapa Lisa
# --------------------------------
output$grafico_mapa_moran <- renderLeaflet({
  
  resultado <- analise_moran()
  
  mapa <- resultado$mapa %>%
    st_transform(4326)
  
  
  cores_lisa <- c(
    "Baixo-Baixo" = "#08519C",
    "Baixo-Alto" = "#9ECAE1",
    "Alto-Alto" = "#99000D",
    "Alto-Baixo" = "#e68686",
    "Não significativo" = "#D9D9D9"
  )
  
  pal <- colorFactor(
    palette = cores_lisa,
    domain = names(cores_lisa),
    levels = names(cores_lisa)
  )
  
  leaflet(mapa) %>%
    
    addProviderTiles(
      providers$OpenStreetMap.Mapnik
    ) %>%
    
    addPolygons(
      fillColor = ~pal(cluster),
      weight = 1,
      opacity = 1,
      color = "gray",
      fillOpacity = 0.8,
      
      highlight = highlightOptions(
        weight = 3,
        color = "#333333",
        fillOpacity = 0.9,
        bringToFront = TRUE
      ),
      
      label = ~paste0(
        NM_MUNICIP,
        "<br>Prevalência: ",
        round(prevalencia, 3),
        "<br>Grupo LISA: ",
        cluster,
        "<br>Valor-p local: ",
        round(p_lisa, 4)
      ) %>%
        lapply(htmltools::HTML),
      
      labelOptions = labelOptions(
        style = list(
          "font-weight" = "normal",
          padding = "6px 11px"
        ),
        textsize = "13px",
        opacity = 0.9,
        direction = "auto"
      )
    ) %>%
    
    addLegend(
      position = "bottomright",
      colors = unname(cores_lisa),
      labels = names(cores_lisa),
      title = "Agrupamentos LISA",
      opacity = 0.8
    ) %>%
    
    addScaleBar(
      position = "bottomleft"
    )
  
  
  
})


output$grafico_dispersao_moran <- renderPlotly({
  
  resultado <- analise_moran()
  
  dados <- resultado$dispersao
  
  cores_lisa <- c(
    "Baixo-Baixo" = "#08519C",
    "Baixo-Alto" = "#9ECAE1",
    "Alto-Alto" = "#99000D",
    "Alto-Baixo" = "#e68686",
    "Não significativo" = "#D9D9D9"
  )
  
  grafico <- ggplot(
    dados,
    aes(
      x = z_prevalencia,
      y = lag_espacial,
      color = cluster,
      text = paste0(
        "<b>Município:</b> ", NOMEMUN,
        "<br><b>Grupo LISA:</b> ", cluster,
        "<br><b>Prevalência padronizada:</b> ",
        round(z_prevalencia, 3),
        "<br><b>Defasagem espacial:</b> ",
        round(lag_espacial, 3)
      )
    )
  ) +
    
    geom_hline(
      yintercept = 0,
      linetype = "dashed",
      color = "gray50"
    ) +
    
    geom_vline(
      xintercept = 0,
      linetype = "dashed",
      color = "gray50"
    ) +
    
    geom_point(
      size = 2.5,
      alpha = 0.8
    ) +
    
    geom_abline(
      intercept = 0,
      slope = resultado$inclinacao,
      color = "black",
      linewidth = 0.9
    ) +
    
    scale_color_manual(
      values = cores_lisa,
      drop = FALSE
    ) +
    
    labs(
      x = "Prevalência padronizada",
      y = "Defasagem espacial (Spatial Lag)",
      color = "Agrupamentos LISA"
    ) +
    
    theme_minimal() +
    
    theme(
      legend.position = "bottom",
      panel.grid.minor = element_blank()
    )
  
  ggplotly(
    grafico,
    tooltip = "text"
  ) %>%
    layout(
      hoverlabel = list(
        bgcolor = "white",
        font = list(size = 13)
      )
    )
  
})
