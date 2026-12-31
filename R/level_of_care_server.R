# Level of Care Module Server
# Author: Cavin Otieno

levelOfCareTabServer <- function(id, loc_data, county_list) {
  moduleServer(id, function(input, output, session) {

    # Specific indicators mapping
    specific_indicators <- list(
      decontamination = c(
        "Autoclave" = "autoclave",
        "Sluice room" = "sluice_room",
        "Decontamination SOPs" = "decontamination_sops",
        "Storage for sterile supplies" = "sterile_storage",
        "Central Sterile Services Department" = "cssd"
      ),
      patient_safety = c(
        "Patient identification" = "patient_id",
        "Adverse event reporting" = "adverse_events",
        "Fall prevention" = "fall_prevention",
        "Medication safety" = "medication_safety",
        "Surgical safety checklist" = "surgical_checklist"
      ),
      sops_cleanliness = c(
        "Cleaning SOPs" = "cleaning_sops",
        "Hand hygiene compliance" = "hand_hygiene",
        "Surface disinfection" = "surface_disinfection",
        "Linens management" = "linens",
        "Waste management" = "waste_mgmt"
      ),
      emergency_preparedness = c(
        "Emergency response plan" = "emergency_plan",
        "Emergency drills" = "drills",
        "Emergency equipment" = "emergency_equip",
        "Emergency numbers displayed" = "emergency_numbers",
        "Referral protocols" = "referral_protocols"
      ),
      pharmaceutical = c(
        "Drug storage conditions" = "drug_storage",
        "Cold chain maintenance" = "cold_chain",
        "Expired drugs management" = "expired_drugs",
        "Dispensing practices" = "dispensing",
        "Pharmacy SOPs" = "pharmacy_sops"
      ),
      laboratory = c(
        "Sample collection" = "sample_collection",
        "Quality control" = "quality_control",
        "Result reporting" = "result_reporting",
        "Equipment calibration" = "calibration",
        "Biosafety compliance" = "biosafety"
      )
    )

    # Render specific indicator dropdown based on selected indicator
    output$specific_indicator_ui <- renderUI({
      ns <- session$ns
      indicator <- input$indicators_filter
      choices <- specific_indicators[[indicator]]

      selectInput(
        ns("specific_filter"),
        "",
        choices = choices,
        selected = choices[1],
        width = "100%"
      )
    })

    # Reactive filtered data
    filtered_data <- reactive({
      req(loc_data)
      req(input$specific_filter)

      data <- loc_data

      # Filter by indicator category
      if (!is.null(input$indicators_filter) && length(input$indicators_filter) > 0) {
        data <- data %>% filter(indicator_category == input$indicators_filter)
      }

      # Filter by specific indicator
      if (!is.null(input$specific_filter) && length(input$specific_filter) > 0) {
        data <- data %>% filter(indicator_code == input$specific_filter)
      }

      # Filter by service category
      if (!is.null(input$service_category_filter) && length(input$service_category_filter) > 0) {
        data <- data %>% filter(service_category == input$service_category_filter)
      }

      data
    })

    # Human-readable label for the selected specific indicator
    selected_indicator_label <- reactive({
      indicator <- input$indicators_filter
      specific <- input$specific_filter

      if (is.null(indicator) || is.null(specific)) {
        return("Autoclave")
      }

      labels <- specific_indicators[[indicator]]
      label <- names(labels)[labels == specific]
      if (length(label) == 0) specific else label[1]
    })

    # Chart title
    output$chart_title <- renderText({
      selected_indicator_label()
    })

    # County chart
    output$county_chart <- renderPlotly({
      data <- filtered_data()

      county_summary <- data %>%
        group_by(county) %>%
        summarise(
          proportion = mean(proportion, na.rm = TRUE)
        ) %>%
        arrange(desc(proportion))

      specific_name <- selected_indicator_label()

      plot_ly(
        data = county_summary,
        x = ~proportion,
        y = ~reorder(county, proportion),
        type = "bar",
        orientation = "h",
        marker = list(color = "#2E86AB"),
        text = ~paste0(round(proportion, 0), "%"),
        textposition = "outside"
      ) %>%
        layout(
          title = list(
            text = specific_name,
            font = list(size = 14)
          ),
          xaxis = list(
            title = "Proportion (%)",
            range = c(0, 110),
            ticksuffix = "%"
          ),
          yaxis = list(
            title = "",
            tickfont = list(size = 10)
          ),
          margin = list(l = 150, r = 50, t = 60, b = 50),
          height = 600
        )
    })

    # Summary statistics
    output$avg_national <- renderText({
      data <- filtered_data()
      req(data)
      req(nrow(data) > 0)
      avg <- round(mean(data$proportion, na.rm = TRUE), 1)
      paste0(avg, "%")
    })

    output$best_county <- renderText({
      data <- filtered_data()
      county_summary <- data %>%
        group_by(county) %>%
        summarise(avg = mean(proportion, na.rm = TRUE)) %>%
        arrange(desc(avg))
      if (nrow(county_summary) > 0) {
        best <- county_summary %>% slice(1)
        paste0(best$county, " (", round(best$avg, 0), "%)")
      } else {
        "N/A"
      }
    })

    output$needs_improvement <- renderText({
      data <- filtered_data()
      county_summary <- data %>%
        group_by(county) %>%
        summarise(avg = mean(proportion, na.rm = TRUE)) %>%
        arrange(avg)
      if (nrow(county_summary) > 0) {
        worst <- county_summary %>% slice(1)
        paste0(worst$county, " (", round(worst$avg, 0), "%)")
      } else {
        "N/A"
      }
    })

    # County table
    output$county_table <- DT::renderDataTable({
      data <- filtered_data()

      county_data <- data %>%
        group_by(county) %>%
        summarise(
          `Proportion (%)` = round(mean(proportion, na.rm = TRUE), 1),
          `Performance Score` = round(mean(proportion, na.rm = TRUE), 0),
          `Status` = case_when(
            mean(proportion, na.rm = TRUE) >= 80 ~ "Good",
            mean(proportion, na.rm = TRUE) >= 50 ~ "Moderate",
            TRUE ~ "Needs Improvement"
          )
        ) %>%
        arrange(desc(`Proportion (%)`))

      DT::datatable(
        county_data,
        options = list(
          pageLength = 20,
          dom = "Bfrtip",
          buttons = c("copy", "csv", "excel"),
          scrollX = TRUE
        ),
        rownames = FALSE
      )
    })
  })
}
