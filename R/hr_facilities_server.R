# Human Resource Module Server
# Author: Cavin Otieno

humanResourceTabServer <- function(id, hr_data, county_list) {
  moduleServer(id, function(input, output, session) {

    # Reactive filtered data
    filtered_data <- reactive({
      req(hr_data)

      data <- hr_data

      # Filter by cadre category
      if (isTRUE(input$cadre_filter != "all_workers")) {
        data <- data %>% filter(cadre_category == input$cadre_filter)
      }

      # Filter by facility level
      if (isTRUE(input$level_filter != "all")) {
        data <- data %>% filter(facility_level == input$level_filter)
      }

      data
    })

    # Summary statistics
    output$total_staff <- renderText({
      data <- filtered_data()
      total <- sum(data$staff_count, na.rm = TRUE)
      format(total, big.mark = ",")
    })

    output$staff_per_10k <- renderText({
      data <- filtered_data()
      avg_rate <- round(mean(data$rate_per_10k, na.rm = TRUE), 1)
      paste0(avg_rate)
    })

    output$nurse_ratio <- renderText({
      data <- filtered_data()
      nurses <- sum(data$staff_count[data$cadre_category == "nursing"], na.rm = TRUE)
      doctors <- sum(data$staff_count[data$cadre_category == "medical_officers"], na.rm = TRUE)
      if (doctors > 0) {
        ratio <- round(nurses / doctors, 1)
        paste0(ratio, ":1")
      } else {
        "N/A"
      }
    })

    output$vacancy_rate <- renderText({
      data <- filtered_data()
      avg_vacancy <- round(mean(data$vacancy_rate, na.rm = TRUE), 0)
      paste0(avg_vacancy, "%")
    })

    # Cadre distribution chart
    output$cadre_chart <- renderPlotly({
      data <- filtered_data()

      cadre_summary <- data %>%
        group_by(cadre_category) %>%
        summarise(staff_count = sum(staff_count, na.rm = TRUE))

      plot_ly(
        data = cadre_summary,
        labels = ~cadre_category,
        values = ~staff_count,
        type = "pie",
        hole = 0.4,
        marker = list(
          colors = c("#2E86AB", "#A23B72", "#28A745", "#F18F01", "#C73E1D", "#00ACC1", "#8E24AA")
        )
      ) %>%
        layout(
          title = "Staff Distribution by Cadre",
          showlegend = TRUE,
          legend = list(title = list(text = "<b>Cadre</b>"))
        )
    })

    # County staff chart
    output$county_staff_chart <- renderPlotly({
      data <- filtered_data()

      county_summary <- data %>%
        group_by(county) %>%
        summarise(staff_count = sum(staff_count, na.rm = TRUE)) %>%
        arrange(desc(staff_count)) %>%
        head(20)

      plot_ly(
        data = county_summary,
        x = ~staff_count,
        y = ~reorder(county, staff_count),
        type = "bar",
        orientation = "h",
        marker = list(color = "#2E86AB")
      ) %>%
        layout(
          title = "Top 20 Counties by Staff Count",
          xaxis = list(title = "Number of Staff"),
          yaxis = list(title = "")
        )
    })

    # Staff table
    output$staff_table <- DT::renderDataTable({
      data <- filtered_data()

      staff_summary <- data %>%
        group_by(county) %>%
        summarise(
          `Total Staff` = sum(staff_count, na.rm = TRUE),
          `Doctors` = sum(staff_count[cadre_category == "medical_officers"], na.rm = TRUE),
          `Nurses` = sum(staff_count[cadre_category == "nursing"], na.rm = TRUE),
          `Clinical Officers` = sum(staff_count[cadre_category == "clinical_officers"], na.rm = TRUE),
          `Staff per 10K` = round(mean(rate_per_10k, na.rm = TRUE), 1)
        ) %>%
        arrange(desc(`Total Staff`))

      DT::datatable(
        staff_summary,
        options = list(
          pageLength = 15,
          dom = "Bfrtip",
          buttons = c("copy", "csv", "excel"),
          scrollX = TRUE
        ),
        rownames = FALSE
      )
    })

    # Standards chart
    output$standards_chart <- renderPlotly({
      data <- filtered_data()

      standards_summary <- data %>%
        group_by(county) %>%
        summarise(
          compliance = mean(standards_compliance, na.rm = TRUE)
        ) %>%
        arrange(desc(compliance)) %>%
        head(30)

      plot_ly(
        data = standards_summary,
        x = ~compliance,
        y = ~reorder(county, compliance),
        type = "bar",
        orientation = "h",
        marker = list(
          color = ~compliance,
          colorscale = "RdYlGn",
          cmin = 0,
          cmax = 100
        ),
        text = ~paste0(round(compliance, 0), "%"),
        textposition = "outside"
      ) %>%
        layout(
          title = "Staffing Standards Compliance (%)",
          xaxis = list(title = "Compliance (%)", range = c(0, 100)),
          yaxis = list(title = "")
        )
    })

    # Standards table
    output$standards_table <- DT::renderDataTable({
      data <- filtered_data()

      standards_data <- data %>%
        group_by(county) %>%
        summarise(
          `Standards Compliance (%)` = round(mean(standards_compliance, na.rm = TRUE), 1),
          `Staffing Gap` = sum(staffing_gap, na.rm = TRUE),
          `Filled Positions` = sum(filled_positions, na.rm = TRUE),
          `Required Positions` = sum(required_positions, na.rm = TRUE)
        ) %>%
        arrange(desc(`Standards Compliance (%)`))

      DT::datatable(
        standards_data,
        options = list(
          pageLength = 15,
          dom = "Bfrtip",
          buttons = c("copy", "csv", "excel"),
          scrollX = TRUE
        ),
        rownames = FALSE
      )
    })

    # Vacancy chart
    output$vacancy_chart <- renderPlotly({
      data <- filtered_data()

      vacancy_summary <- data %>%
        group_by(county) %>%
        summarise(
          vacancy_rate = mean(vacancy_rate, na.rm = TRUE)
        ) %>%
        arrange(desc(vacancy_rate)) %>%
        head(30)

      plot_ly(
        data = vacancy_summary,
        x = ~vacancy_rate,
        y = ~reorder(county, vacancy_rate),
        type = "bar",
        orientation = "h",
        marker = list(
          color = ~vacancy_rate,
          colorscale = "Reds",
          cmin = 0,
          cmax = 50
        ),
        text = ~paste0(round(vacancy_rate, 0), "%"),
        textposition = "outside"
      ) %>%
        layout(
          title = "Vacancy Rates by County (%)",
          xaxis = list(title = "Vacancy Rate (%)", range = c(0, 60)),
          yaxis = list(title = "")
        )
    })

    # Vacancy table
    output$vacancy_table <- DT::renderDataTable({
      data <- filtered_data()

      vacancy_data <- data %>%
        group_by(county) %>%
        summarise(
          `Vacancy Rate (%)` = round(mean(vacancy_rate, na.rm = TRUE), 1),
          `Vacant Positions` = sum(vacant_positions, na.rm = TRUE),
          `Filled Positions` = sum(filled_positions, na.rm = TRUE),
          `Total Required` = sum(required_positions, na.rm = TRUE)
        ) %>%
        arrange(desc(`Vacancy Rate (%)`))

      DT::datatable(
        vacancy_data,
        options = list(
          pageLength = 15,
          dom = "Bfrtip",
          buttons = c("copy", "csv", "excel"),
          scrollX = TRUE
        ),
        rownames = FALSE
      )
    })
  })
}
