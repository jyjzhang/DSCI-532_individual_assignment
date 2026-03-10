from ipyleaflet import Map, Marker, LayerGroup
from shiny import App, ui, reactive, render
from shinywidgets import output_widget, render_widget, render_altair
import pandas as pd
from shapely import wkt
from ipywidgets import HTML

clean_df = pd.read_csv(
    "data/processed/clean-non-market-housing.csv",
    dtype={"Occupancy Year": "Int64"}
    )

clean_df['Geom'] = clean_df['Geom'].apply(lambda x: wkt.loads(x) if isinstance(x, str) else None)
local_areas = sorted(clean_df["Local Area"].unique().tolist())

status_choices = {
                    "Proposed": "Proposed",
                    "Approved": "Approved",
                    "Under Construction": "Under Construction",
                    "Completed": "Completed"
                }
operator_choices = {v: v for v in sorted(clean_df["Operator"].dropna().unique())}

app_ui = ui.page_sidebar(
    ui.sidebar(
        ui.input_selectize(
            id="input_local_area",
            label="Local Area",
            choices=local_areas,
            multiple=True,
        ),
        ui.input_checkbox_group(
                id="input_status",
                label="Project Status",
                choices=status_choices,
                selected=[]
        ),
        ui.input_selectize(
            "input_operator",
            "Operator",
            operator_choices,
            multiple=True
        ),
        title="Filters",
        bg="#f8f8f8",
    ),
    ui.tags.style("""
    .accessibility-card,
    .accessibility-card .card-body,
    .accessibility-card .html-fill-item {
        overflow: hidden !important;
    }

    .accessibility-card .card-body {
        display: flex;
        justify-content: center;
        padding: 1rem 0.75rem 0.5rem 0.75rem;
    }
    """),
    ui.layout_columns(
        ui.layout_columns(
            ui.value_box(
                title="Total Projects",
                value=ui.output_text("total_count"),
            ),
            ui.value_box(
                    title="Total Units",
                    value=ui.output_text("total_units"),
                )
        ),
        ui.layout_columns(
            ui.card(output_widget("map")),
            col_widths=(12,),
        ),
        col_widths=(12, 12),
        row_heights=(2, 3),
    ),
    fillable=True,
    theme=ui.Theme("lux")
)


def server(input, output, session):

    @reactive.calc
    def filtered_df():
        local_area = input.input_local_area()
        operator = input.input_operator()
        status = input.input_status()

        if not local_area:
            local_area = local_areas
        if not status:
            status = list(status_choices.keys())
        if not operator:
            operator = list(operator_choices.keys())

        filtered = clean_df.copy().query(
            "`Local Area` in @local_area & "
            "`Operator` in @operator & "
            "`Project Status` in @status"
        )

        return filtered

    @render_widget
    def map():
        df = filtered_df()
        m = Map(center=(49.25, -123.12), zoom=12, scroll_wheel_zoom=True)
        
        for _, row in df.dropna(subset=['Geom']).iterrows():
            geom = row['Geom']
            marker = Marker(location=(geom.y, geom.x), draggable=False)
            marker.popup = HTML(f"""
                <b>{row.get('Name', 'N/A')}</b><br>
                <b>Address</b>: {row.get('Address', '')}<br>
                <b>URL</b>: <a href="{row.get('URL', '')}" target="_blank">{row.get('URL', '')}</a>
            """)
            m.add_layer(marker)
        
        return m
    
    @render.text
    def total_count():
        return str(len(filtered_df()))

    @render.text
    def total_units():
        df = filtered_df()
        unit_cols = ["Adaptable", "Accessible", "Standard"]
        if all(c in df.columns for c in unit_cols):
            total = df[unit_cols].fillna(0).astype(float).sum().sum()
            return f"{int(total):,}"
        return "0"


app = App(app_ui, server=server)