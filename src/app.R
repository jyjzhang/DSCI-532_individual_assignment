library(shiny)
library(bslib)
library(leaflet)
library(dplyr)
library(readr)
library(sf)
library(tidyr)

clean_df <- read_csv(
  "../data/processed/clean-non-market-housing.csv",
  col_types = cols(`Occupancy Year` = col_integer())
)

parse_wkt_coord <- function(wkt_vec, coord) {
  sapply(wkt_vec, function(x) {
    if (is.na(x) || !nzchar(x)) {
      return(NA_real_)
    }
    tryCatch({
      geom <- st_as_sfc(x, crs = 4326)
      st_coordinates(geom)[, coord]
    }, error = function(e) NA_real_)
  }, USE.NAMES = FALSE)
}

clean_df <- clean_df |>
  mutate(
    longitude = parse_wkt_coord(Geom, "X"),
    latitude  = parse_wkt_coord(Geom, "Y")
  )

local_areas <- sort(unique(clean_df$`Local Area`))
status_choices <- c("Proposed", "Approved", "Under Construction", "Completed")
operator_choices <- sort(unique(na.omit(clean_df$Operator)))

ui <- page_sidebar(
  title = NULL,
  theme = bs_theme(bootswatch = "lux"),

  sidebar = sidebar(
    title = "Filters",
    bg    = "#f8f8f8",

    selectizeInput(
      inputId  = "input_local_area",
      label    = "Local Area",
      choices  = local_areas,
      multiple = TRUE
    ),

    checkboxGroupInput(
      inputId  = "input_status",
      label    = "Project Status",
      choices  = status_choices,
      selected = NULL
    ),

    selectizeInput(
      inputId  = "input_operator",
      label    = "Operator",
      choices  = operator_choices,
      multiple = TRUE
    )
  ),

  layout_columns(
    layout_columns(
      value_box(
        title = "Total Projects",
        value = textOutput("total_count"),
        theme = "primary"
      ),
      value_box(
        title = "Total Units",
        value = textOutput("total_units"),
        theme = "primary"
      )
    ),

    layout_columns(
      card(
        leafletOutput("map", height = "450px")
      ),
      col_widths = 12
    ),

    col_widths   = 12,
    row_heights  = c(2, 3)
  ),

  fillable = TRUE
)

server <- function(input, output, session) {

  filtered_df <- reactive({
    local_area <- if (length(input$input_local_area) == 0) {
        local_areas
         } else {
            input$input_local_area
         }
    status     <- if (length(input$input_status) == 0) {
        status_choices
    } else {
        input$input_status
    }
    operator   <- if (length(input$input_operator) == 0) {
        operator_choices
    } else {
        input$input_operator
    }

    clean_df |>
      filter(
        `Local Area` %in% local_area,
        `Project Status` %in% status,
        Operator %in% operator
      )
  })

  output$map <- renderLeaflet({
    leaflet() |>
      setView(lng = -123.12, lat = 49.25, zoom = 12) |>
      addTiles()
  })

  observe({
    df <- filtered_df() |> filter(!is.na(latitude), !is.na(longitude))

    popup_html <- paste0(
      "<b>", ifelse(is.na(df$Name),    "N/A", df$Name),    "</b><br>",
      "<b>Address</b>: ", ifelse(is.na(df$Address), "",    df$Address), "<br>",
      "<b>URL</b>: <a href='", ifelse(is.na(df$URL), "", df$URL),
      "' target='_blank'>", ifelse(is.na(df$URL), "", df$URL), "</a>"
    )

    leafletProxy("map") |>
      clearMarkers() |>
      addMarkers(
        lng   = df$longitude,
        lat   = df$latitude,
        popup = popup_html
      )
  })

  output$total_count <- renderText({
    as.character(nrow(filtered_df()))
  })

  output$total_units <- renderText({
    df <- filtered_df()
    unit_cols <- intersect(c("Adaptable", "Accessible", "Standard"), names(df))
    if (length(unit_cols) == 3) {
      total <- df |>
        select(all_of(unit_cols)) |>
        mutate(across(everything(), ~ as.numeric(replace_na(., 0)))) |>
        summarise(across(everything(), sum)) |>
        rowSums()
      format(as.integer(total), big.mark = ",")
    } else {
      "0"
    }
  })
}

shinyApp(ui, server)