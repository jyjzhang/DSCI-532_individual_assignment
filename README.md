# Non-market Housing Dashboard

This is a heavily simplified version of the [Non-market Housing Dashboard](github.com/UBC-MDS/DSCI-532_2026_20_non_market_housing), written using Shiny for R rather than the original Shiny for Python.

## Motivation and Purpose

This dashboard displays information regarding non-market housing projects in Vancouver. Non-market housing is often subsidized and intended for low and moderate income singles and families. In Vancouver, it exists in the forms of social, supportive, and co-op housing. Non-market housing initiatives are incredibly import for easing the burden of the affordability crisis on low- to moderate- income individuals. This dashboard serves as a tool to assist those in charge of planning, proposing, and developing non-market housing in identifying areas where the current landscape can be improved. The dashboard tracks information such as project status, location, clientele, and design in order to provide an view of the current state of non-market housing in the city.

## Deployments

The dashboard is hosted on Posit Connect. Use the link below to access the live version:

- [Production](https://019cd96b-7384-cc3c-6fe3-24396431c65b.share.connect.posit.cloud)

## Locally Running the Dashboard

### Cloning the Repository

Clone this GitHub repository and navigate to the project folder using the following commands in the terminal:

```bash
git clone https://github.com/jyjzhang/DSCI-532_individual_assignment.git
cd DSCI-532_individual_assignment
```

### Setting Up the Development Environment

Install the required R packages using the following command in the terminal:

```bash
Rscript requirements.R
```

### Running the Dashboard

Run the dashboard using Shiny with the following command:

```bash
Rscript -e "shiny::runApp('src/app.R', launch.browser=TRUE)"
```
