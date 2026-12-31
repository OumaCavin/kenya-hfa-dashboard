# Human Resource Module UI
# Author: Cavin Otieno

humanResourceTabUI <- function(id) {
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
          strong("Human Resource for Health"),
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

        # Cadre category dropdown
        div(
          class = "col-md-4",
          div(
            class = "panel panel-default",
            div(
              class = "panel-heading",
              strong("Staff Category")
            ),
            div(
              class = "panel-body",
              selectInput(
                ns("cadre_filter"),
                "",
                choices = c(
                  "Medical Officers" = "medical_officers",
                  "Nursing Staff" = "nursing",
                  "Clinical Officers" = "clinical_officers",
                  "Pharmacists" = "pharmacists",
                  "Laboratory Staff" = "laboratory",
                  "Radiology Staff" = "radiology",
                  "All Health Workers" = "all_workers"
                ),
                selected = "all_workers",
                width = "100%"
              )
            )
          )
        ),

        # Facility level dropdown
        div(
          class = "col-md-4",
          div(
            class = "panel panel-default",
            div(
              class = "panel-heading",
              strong("Facility Level")
            ),
            div(
              class = "panel-body",
              selectInput(
                ns("level_filter"),
                "",
                choices = c(
                  "All Levels" = "all",
                  "Level 2" = "level_2",
                  "Level 3" = "level_3",
                  "Level 4" = "level_4",
                  "Level 5" = "level_5",
                  "Level 6" = "level_6"
                ),
                selected = "all",
                width = "100%"
              )
            )
          )
        ),

        # View type
        div(
          class = "col-md-4",
          div(
            class = "panel panel-default",
            div(
              class = "panel-heading",
              strong("View")
            ),
            div(
              class = "panel-body",
              radioButtons(
                ns("view_type"),
                "",
                choices = c(
                  "Staff Distribution" = "distribution",
                  "Staffing Standards" = "standards",
                  "Vacancy Rates" = "vacancies"
                ),
                selected = "distribution",
                inline = FALSE
              )
            )
          )
        )
      ),

      # Staff distribution charts
      conditionalPanel(
        condition = "input.view_type == 'distribution'",
        ns = ns,

        # Summary cards
        div(
          class = "row",
          style = "margin-bottom: 20px;",

          div(
            class = "col-md-3",
            div(
              class = "stat-card",
              style = "background-color: #E3F2FD; padding: 20px; text-align: center;",
              h3(textOutput(ns("total_staff")), style = "color: #1565C0;"),
              h6("Total Health Workers", style = "color: #1565C0;")
            )
          ),

          div(
            class = "col-md-3",
            div(
              class = "stat-card",
              style = "background-color: #E8F5E9; padding: 20px; text-align: center;",
              h3(textOutput(ns("staff_per_10k")), style = "color: #2E7D32;"),
              h6("Per 10,000 Population", style = "color: #2E7D32;")
            )
          ),

          div(
            class = "col-md-3",
            div(
              class = "stat-card",
              style = "background-color: #FFF3E0; padding: 20px; text-align: center;",
              h3(textOutput(ns("nurse_ratio")), style = "color: #E65100;"),
              h6("Nurse to Doctor Ratio", style = "color: #E65100;")
            )
          ),

          div(
            class = "col-md-3",
            div(
              class = "stat-card",
              style = "background-color: #FCE4EC; padding: 20px; text-align: center;",
              h3(textOutput(ns("vacancy_rate")), style = "color: #AD1457;"),
              h6("Vacancy Rate", style = "color: #AD1457;")
            )
          )
        ),

        # Staff distribution chart
        div(
          class = "row",
          style = "margin-bottom: 30px;",
          div(
            class = "col-md-6",
            div(
              class = "panel panel-default",
              div(
                class = "panel-heading",
                strong("Staff Distribution by Cadre")
              ),
              div(
                class = "panel-body",
                plotlyOutput(ns("cadre_chart"), height = "400px")
              )
            )
          ),

          div(
            class = "col-md-6",
            div(
              class = "panel panel-default",
              div(
                class = "panel-heading",
                strong("Staff Distribution by County")
              ),
              div(
                class = "panel-body",
                plotlyOutput(ns("county_staff_chart"), height = "400px")
              )
            )
          )
        ),

        # County breakdown table
        div(
          class = "row",
          div(
            class = "col-md-12",
            div(
              class = "panel panel-default",
              div(
                class = "panel-heading",
                strong("Detailed County Staff Data")
              ),
              div(
                class = "panel-body",
                DT::dataTableOutput(ns("staff_table"))
              )
            )
          )
        )
      ),

      # Staffing standards view
      conditionalPanel(
        condition = "input.view_type == 'standards'",
        ns = ns,

        # Standards comparison chart
        div(
          class = "row",
          style = "margin-bottom: 30px;",
          div(
            class = "col-md-12",
            div(
              class = "panel panel-default",
              div(
                class = "panel-heading",
                strong("Staffing Standards Compliance by County")
              ),
              div(
                class = "panel-body",
                plotlyOutput(ns("standards_chart"), height = "600px")
              )
            )
          )
        ),

        # Compliance table
        div(
          class = "row",
          div(
            class = "col-md-12",
            div(
              class = "panel panel-default",
              div(
                class = "panel-heading",
                strong("Staffing Standards Compliance Details")
              ),
              div(
                class = "panel-body",
                DT::dataTableOutput(ns("standards_table"))
              )
            )
          )
        )
      ),

      # Vacancy rates view
      conditionalPanel(
        condition = "input.view_type == 'vacancies'",
        ns = ns,

        # Vacancy rates chart
        div(
          class = "row",
          style = "margin-bottom: 30px;",
          div(
            class = "col-md-12",
            div(
              class = "panel panel-default",
              div(
                class = "panel-heading",
                strong("Vacancy Rates by Cadre and County")
              ),
              div(
                class = "panel-body",
                plotlyOutput(ns("vacancy_chart"), height = "600px")
              )
            )
          )
        ),

        # Vacancy table
        div(
          class = "row",
          div(
            class = "col-md-12",
            div(
              class = "panel panel-default",
              div(
                class = "panel-heading",
                strong("Vacancy Analysis by County")
              ),
              div(
                class = "panel-body",
                DT::dataTableOutput(ns("vacancy_table"))
              )
            )
          )
        )
      )
    )
  )
}
