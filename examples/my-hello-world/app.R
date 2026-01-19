# Simple Shiny Hello World App
# This demonstrates Shiny is working in Posit Workbench

library(shiny)

# Define UI
ui <- fluidPage(
  titlePanel("Hello World Shiny App"),
  
  sidebarLayout(
    sidebarPanel(
      h3("Welcome!"),
      p("This is a simple Shiny app to test your Posit Workbench deployment."),
      hr(),
      textInput("name", "Enter your name:", value = "World"),
      sliderInput("number", "Pick a number:", min = 1, max = 100, value = 42),
      hr(),
      actionButton("greet", "Say Hello!", class = "btn-primary")
    ),
    
    mainPanel(
      h3("Output"),
      verbatimTextOutput("greeting"),
      hr(),
      h4("System Information"),
      verbatimTextOutput("sysinfo"),
      hr(),
      h4("Simple Plot"),
      plotOutput("plot")
    )
  )
)

# Define server logic
server <- function(input, output, session) {
  
  # Greeting output
  output$greeting <- renderText({
    input$greet  # Trigger on button click
    isolate({
      paste0(
        "Hello, ", input$name, "!\n\n",
        "Your lucky number is: ", input$number, "\n",
        "Squared: ", input$number^2, "\n",
        "Cubed: ", input$number^3
      )
    })
  })
  
  # System information
  output$sysinfo <- renderText({
    paste0(
      "R Version: ", R.version.string, "\n",
      "Shiny Version: ", packageVersion("shiny"), "\n",
      "Platform: ", R.version$platform, "\n",
      "Session started: ", format(Sys.time(), "%Y-%m-%d %H:%M:%S")
    )
  })
  
  # Simple plot
  output$plot <- renderPlot({
    n <- input$number
    x <- 1:n
    y <- x^2
    
    plot(x, y, 
         type = "b", 
         col = "blue", 
         pch = 19,
         main = paste("Plot of x² for x = 1 to", n),
         xlab = "x",
         ylab = "x²",
         las = 1)
    
    grid()
  })
}

# Run the application
shinyApp(ui = ui, server = server)
