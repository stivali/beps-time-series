####################################################################
## BEPS time series
##
## Author: Matheus Stivali
## First version: 01/11/2026
##
## Script: beps-time-series.R
##
## Purpose:
## Extract and harmonize monthly social security benefit statistics
## from the Excel files of the Brazilian Statistical Bulletin of
## Social Security (BEPS).
##
## Data source:
## Brazilian Ministry of Social Security.
##
## Current coverage: January 2004 to September 2026.
## Coverage varies by benefit type and administrative movement.
####################################################################


##############################################
##			Pacotes necessários
##############################################
library("readxl")
library("tidyverse")


##############################################
##	Listas de Arquivos Baixados do BEPS
##############################################

# Arquivos a partir de 2008
arquivos <- list.files("D:/Data/INSS/BEPS/excel/2008_/",
                       recursive = TRUE,
                       pattern = "\\.xlsx?$",
                       full.names = TRUE)

# Arquivos de 2004 a 2007
# Concedidos
arquivos2co <- list.files("D:/Data/INSS/BEPS/excel/2004-2007/",
                          recursive = TRUE,
                          pattern = "^(03\\.xlsx?|.*beps.*\\.xlsx?)$",
                          full.names = TRUE)
# Emitidos
arquivos2em <- c("D:/Data/INSS/BEPS/excel/2004-2007/2004/200401/10.xls",       
                 "D:/Data/INSS/BEPS/excel/2004-2007/2004/200402/10.xls",       
                 "D:/Data/INSS/BEPS/excel/2004-2007/2004/200403/10.xls",
                 list.files("D:/Data/INSS/BEPS/excel/2004-2007/",
                          recursive = TRUE,
                          pattern = "(11|beps).*\\.xlsx?$",
                          full.names = TRUE)[4:48])

arquivos2em[16] <- "D:/Data/INSS/BEPS/excel/2004-2007/2005/beps04_2005/12.xls"  
arquivos2em[17] <- "D:/Data/INSS/BEPS/excel/2004-2007/2005/beps05_2005/12.xls" 
arquivos2em[26] <- "D:/Data/INSS/BEPS/excel/2004-2007/2006/beps02-2006/12.xls" 




############################################################
#           Planilhas em cada arquivo por ano
############################################################
#             jan/2008-dez/2018     jan/2019-set/2026
# Concedidos          03                   04
# Emitidos            11                   15
# Cessados            17                   21
############################################################



############################################################
#    Funções que recuperam valores de arquivos Excel
############################################################

# Essa funciona para arquivos de 07/2005 em diante
busca_valores <- function(arquivo, aba){
  message("Extraindo valores de ", arquivo)
  read_excel(arquivo,
             col_names = FALSE,
             sheet = aba,
             range = "A18:S26") %>% 
    filter(`...1` %in% c("Doença", "Reclusão", "Auxílio-Doença")) %>% 
    select(1,5,10,11,13,18,19) %>% 
    mutate(`...1` = case_when(
      `...1` == "Doença" ~ "Auxílio-Doença Previdenciário",
      `...1` == "Reclusão" ~ "Auxílio-Reclusão",
      `...1` == "Auxílio-Doença" ~ "Auxílio-Doença Acidentário"
    )) %>% 
    rename(
      "especie" = "...1",
      "qnt_total" = "...5",
      "qnt_urbana" = "...10",
      "qnt_rural" = "...11",
      "valor_total" = "...13",
      "valor_urbana" = "...18",
      "valor_rural" = "...19",
    ) %>% 
    mutate(across(-c(especie), as.double),
           arquivo = arquivo)
}

# Essa funciona para arquivos de 2004 a 06/2005
# Nesses anos não há informação separada para
# o Auxílio-Reclusão
busca_valores_ad <- function(arquivo, aba){
  message("Extraindo valores de ", arquivo)
  read_excel(arquivo,
             col_names = FALSE,
             sheet = aba,
             range = "A16:S26") %>% 
    filter(`...1` == "Auxílio-Doença") %>% 
    select(1,5,10,11,13,18,19) %>% 
    mutate(`...1` = case_when(
      row_number() == 1 ~ "Auxílio-Doença Previdenciário",
      row_number() == 2 ~ "Auxílio-Doença Acidentário"
    )) %>% 
    rename(
      "especie" = "...1",
      "qnt_total" = "...5",
      "qnt_urbana" = "...10",
      "qnt_rural" = "...11",
      "valor_total" = "...13",
      "valor_urbana" = "...18",
      "valor_rural" = "...19",
    ) %>% 
    mutate(across(-c(especie), as.double),
           arquivo = arquivo)
}



############################################################
##                     Concedidos
############################################################
concedidos_04_05jn <-
  map_dfr(arquivos2co[1:18], busca_valores_ad, "03") %>% 
  mutate(competencia = rep(seq(as.Date("2004-01-01"),
                               as.Date("2005-06-01"),
                               by = "month"),
                           each = 2))

concedidos_05jl_07 <-
  map_dfr(arquivos2co[19:48], busca_valores, "03") %>% 
  mutate(competencia = rep(seq(as.Date("2005-07-01"),
                               as.Date("2007-12-01"),
                               by = "month"),
                           each = 3))

concedidos_08_18 <-
  map_dfr(arquivos[1:132], busca_valores, "03") %>% 
  mutate(competencia = rep(seq(as.Date("2008-01-01"),
                               as.Date("2018-12-01"),
                               by = "month"),
                           each = 3))

concedidos_19_26 <-
  map_dfr(arquivos[133:225], busca_valores, "04") %>% 
  mutate(competencia = rep(seq(as.Date("2019-01-01"),
                               as.Date("2026-09-01"),
                               by = "month"),
                           each = 3))


concedidos <- bind_rows(concedidos_04_05jn,
                        concedidos_05jl_07,
                        concedidos_08_18,
                        concedidos_19_26) %>% 
  mutate(tipo = "concedidos")

rm(concedidos_04_05jn,
   concedidos_05jl_07,
   concedidos_08_18,
   concedidos_19_26)


############################################################
##      Emitidos
############################################################

emitidos_04jan_04mar <-
  map_dfr(arquivos2em[1:3], busca_valores_ad, "10") %>% 
  mutate(competencia = rep(seq(as.Date("2004-01-01"),
                               as.Date("2004-03-01"),
                               by = "month"),
                           each = 2))

emitidos_04abr_05mar <-
  map_dfr(arquivos2em[4:15], busca_valores_ad, "11") %>% 
  mutate(competencia = rep(seq(as.Date("2004-04-01"),
                               as.Date("2005-03-01"),
                               by = "month"),
                           each = 2))

emitidos_05abr_05mai <-
  map_dfr(arquivos2em[16:17], busca_valores_ad, "12") %>% 
  mutate(competencia = rep(seq(as.Date("2005-04-01"),
                               as.Date("2005-05-01"),
                               by = "month"),
                           each = 2))

emitidos_05jun <-
  map_dfr(arquivos2em[18], busca_valores_ad, "11") %>% 
  mutate(competencia = rep(as.Date("2005-06-01"),
                           each = 2))

emitidos_05jul_06jan <-
  map_dfr(arquivos2em[19:25], busca_valores, "11") %>% 
  mutate(competencia = rep(seq(as.Date("2005-07-01"),
                               as.Date("2006-01-01"),
                               by = "month"),
                           each = 3))

emitidos_06fev <-
  map_dfr(arquivos2em[26], busca_valores, "12") %>% 
  mutate(competencia = rep(as.Date("2006-02-01"),
                           each = 3))

emitidos_06mar_07dez <-
  map_dfr(arquivos2em[27:48], busca_valores, "11") %>% 
  mutate(competencia = rep(seq(as.Date("2006-03-01"),
                               as.Date("2007-12-01"),
                               by = "month"),
                           each = 3))

emitidos_08_18 <-
  map_dfr(arquivos[1:132], busca_valores, "11") %>% 
  mutate(competencia = rep(seq(as.Date("2008-01-01"),
                               as.Date("2018-12-01"),
                               by = "month"),
                           each = 3))

emitidos_19_26 <-
  map_dfr(arquivos[133:225], busca_valores, "15") %>% 
  mutate(competencia = rep(seq(as.Date("2019-01-01"),
                               as.Date("2026-09-01"),
                               by = "month"),
                           each = 3))


emitidos <- bind_rows(emitidos_04jan_04mar,
                      emitidos_04abr_05mar,
                      emitidos_05abr_05mai,
                      emitidos_05jun,
                      emitidos_05jul_06jan,
                      emitidos_06fev,
                      emitidos_06mar_07dez,
                      emitidos_08_18,
                      emitidos_19_26) %>% 
  mutate(tipo = "emitidos")

rm(emitidos_04jan_04mar,
   emitidos_04abr_05mar,
   emitidos_05abr_05mai,
   emitidos_05jun,
   emitidos_05jul_06jan,
   emitidos_06fev,
   emitidos_06mar_07dez,
   emitidos_08_18,
   emitidos_19_26)


############################################################
##      Cessados
############################################################
cessados_08_18 <-
  map_dfr(arquivos[1:132], busca_valores, "17")
cessados_19_26 <-
  map_dfr(arquivos[133:225], busca_valores, "21")
cessados <- bind_rows(cessados_08_18,
                      cessados_19_26) %>% 
  # Nos arquivos a informação sobre os cessados é sempre
  # do mês anterior
  mutate(competencia = rep(seq(as.Date("2007-12-01"),
                               as.Date("2026-08-01"),
                               by = "month"),
                           each = 3),
         tipo = "cessados")

rm(cessados_08_18, cessados_19_26)



############################################################
##      Todos
############################################################

beps_ad_ar <- bind_rows(cessados,
                        emitidos,
                        concedidos)

saveRDS(beps_ad_ar,
        "data/beps_ad_ar.RDS")

############################################################
##      Gráfico
############################################################

grafico_benef <- function(bene = "Auxílio-Doença Previdenciário"){
  beps_ad_ar %>%
    filter(especie == bene) %>%
    ggplot(aes(x = competencia,
               y = qnt_total,
               color = tipo)) +
    geom_line(linewidth = 0.7) +
    scale_x_date(date_breaks = "2 years",
                 date_labels = "%Y") +
    scale_y_continuous(labels = scales::label_number(
      big.mark = ".",
      decimal.mark = ","
    )) +
    labs(
      title = bene,
      subtitle = "Benefícios concedidos, emitidos e cessados",
      x = NULL,
      y = "Quantidade de benefícios",
      color = "Movimentação"
    ) +
    theme_minimal()
}

adp <- grafico_benef("Auxílio-Doença Previdenciário")
ada <- grafico_benef("Auxílio-Doença Acidentário")
are <- grafico_benef("Auxílio-Reclusão")

ggsave(
  "figures/ad_previdenciario_2004_2026.png",
  plot = adp,
  device = "png",
  scale = 1,
  width = 10,
  height = 8,
  dpi = 300)

ggsave(
  "figures/ad_acidentario_2004_2026.png",
  plot = ada,
  device = "png",
  scale = 1,
  width = 10,
  height = 8,
  dpi = 300)

ggsave(
  "figures/ax_reclusao_2004_2026.png",
  plot = are,
  device = "png",
  scale = 1,
  width = 10,
  height = 8,
  dpi = 300)
