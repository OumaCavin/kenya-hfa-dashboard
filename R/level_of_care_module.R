# Level of Care Module UI
# Author: Cavin Otieno

levelOfCareTabUI <- function(id) {
  ns <- NS(id)

  tagList(
    # Sub-tabs header
    div(
      class = "container-fluid",
      style = "background-color: #f8f9fa; padding: 15px; margin-bottom: 10px;",
      div(
        class = "row",
        div(
          class = "col-md-12",
          strong("Level of Care Assessment"),
          tags$hr()
        )
      )
    ),

    # Main content
    div(
      class = "container-fluid",

      # Filters row
      div(
        class = "row",
        style = "margin-bottom: 20px;",

        # Indicators dropdown
        div(
          class = "col-md-4",
          div(
            class = "panel panel-default",
            div(
              class = "panel-heading",
              strong("Indicators")
            ),
            div(
              class = "panel-body",
              selectInput(
                ns("indicators_filter"),
                "",
                choices = c(
                  "Decontamination" = "decontamination",
                  "Patient Safety" = "patient_safety",
                  "SOPs and Cleanliness" = "sops_cleanliness",
                  "Emergency Preparedness" = "emergency_preparedness",
                  "Pharmaceutical Services" = "pharmaceutical",
                  "Laboratory Services" = "laboratory"
                ),
                selected = "decontamination",
                width = "100%"
              )
            )
          )
        ),

        # Service category dropdown
        div(
          class = "col-md-4",
          div(
            class = "panel panel-default",
            div(
              class = "panel-heading",
              strong("Service Category")
            ),
            div(
              class = "panel-body",
              selectInput(
                ns("service_category_filter"),
                "",
                choices = c(
                  "Inpatient only" = "inpatient",
                  "Outpatient only" = "outpatient",
                  "Both in and out patient" = "both",
                  "Stand-alone" = "standalone"
                ),
                selected = "inpatient",
                width = "100%"
              )
            )
          )
        ),

        # Specific indicator dropdown
        div(
          class = "col-md-4",
          div(
            class = "panel panel-default",
            div(
              class = "panel-heading",
              strong("Choose the Specific")
            ),
            div(
              class = "panel-body",
              uiOutput(ns("specific_indicator_ui"))
            )
          )
        )
      ),

      # County Level header
      div(
        class = "row",
        style = "margin-bottom: 20px;",
        div(
          class = "col-md-12",
          h3("County Level", style = "color: #2E86AB;")
        )
      ),

      # County breakdown chart
      div(
        class = "row",
        style = "margin-bottom: 30px;",
        div(
          class = "col-md-12",
          div(
            class = "panel panel-default",
            div(
              class = "panel-heading",
              strong(textOutput(ns("chart_title")))
            ),
            div(
              class = "panel-body",
              plotlyOutput(ns("county_chart"), height = "600px")
            )
          )
        )
      ),

      # Summary statistics
      div(
        class = "row",
        style = "margin-bottom: 20px;",

        div(
          class = "col-md-4",
          div(
            class = "stat-card",
            style = "background-color: #E3F2FD; padding: 20px; text-align: center;",
            h3(textOutput(ns("avg_national")), style = "color: #1565C0;"),
            h6("National Average", style = "color: #1565C0;")
          )
        ),

        div(
          class = "col-md-4",
          div(
            class = "stat-card",
            style = "background-color: #E8F5E9; padding: 20px; text-align: center;",
            h3(textOutput(ns("best_county")), style = "color: #2E7D32;"),
            h6("Best Performing", style = "color: #2E7D32;")
          )
        ),

        div(
          class = "col-md-4",
          div(
            class = "stat-card",
            style = "background-color: #FFEBEE; padding: 20px; text-align: center;",
            h3(textOutput(ns("needs_improvement")), style = "color: #C62828;"),
            h6("Needs Improvement", style = "color: #C62828;")
          )
        )
      ),

      # Data table
      div(
        class = "row",
        div(
          class = "col-md-12",
          div(
            class = "panel panel-default",
            div(
              class = "panel-heading",
              strong("Detailed County Data")
            ),
            div(
              class = "panel-body",
              DT::dataTableOutput(ns("county_table"))
            )
          )
        )
      )
    )
  )
}
