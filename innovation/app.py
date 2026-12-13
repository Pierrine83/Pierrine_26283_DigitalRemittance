# ============================================================
# Project: Digital Remittance System
# Student: Pierrine Nsabimana
# Student ID: 26283
# Group: D
# Course: INSY 8311 - Advanced Oracle PL/SQL
# Phase VII: Live Remittance Analytics Dashboard
# ============================================================

import os
import oracledb
import pandas as pd
import streamlit as st

st.set_page_config(
    page_title="Digital Remittance Analytics",
    page_icon="🌍",
    layout="wide"
)

st.title("🌍 Digital Remittance Analytics Dashboard")
st.caption("INSY 8311 | Digital Remittance System | Group D")

@st.cache_resource
def get_connection():
    return oracledb.connect(
        user=os.environ["ORACLE_USER"],
        password=os.environ["ORACLE_PASSWORD"],
        dsn=os.environ["ORACLE_DSN"]
    )

@st.cache_data(ttl=60)
def load_data():
    connection = get_connection()

    prices = pd.read_sql("""
        SELECT
            PERIOD_LABEL,
            PROVIDER_NAME,
            SENDING_COUNTRY,
            RECEIVING_COUNTRY,
            TIER_NUMBER,
            PRICE_OBSERVATION_COUNT,
            AVERAGE_TOTAL_COST_PERCENTAGE,
            AVERAGE_LOCAL_CURRENCY_FEE
        FROM PIERRINE_ADMIN.VW_PRICE_SUMMARY
    """, connection)

    observations = pd.read_sql("""
        SELECT
            OBSERVATION_ID,
            PERIOD_LABEL,
            PROVIDER_NAME,
            PROVIDER_TYPE_NAME,
            SENDING_COUNTRY,
            RECEIVING_COUNTRY,
            ACCESS_POINT,
            SPEED_ACTUAL,
            PICKUP_METHOD,
            OBSERVATION_DATE
        FROM PIERRINE_ADMIN.VW_OBSERVATION_DETAILS
    """, connection)

    return prices, observations

try:
    prices, observations = load_data()

    st.success("Connected to the live Oracle database.")

    st.sidebar.header("Dashboard Filters")

    periods = sorted(
        prices["PERIOD_LABEL"].dropna().unique().tolist()
    )
    selected_periods = st.sidebar.multiselect(
        "Reporting period",
        periods,
        default=periods
    )

    providers = sorted(
        prices["PROVIDER_NAME"].dropna().unique().tolist()
    )
    selected_providers = st.sidebar.multiselect(
        "Service provider",
        providers
    )

    filtered = prices[
        prices["PERIOD_LABEL"].isin(selected_periods)
    ]

    if selected_providers:
        filtered = filtered[
            filtered["PROVIDER_NAME"].isin(selected_providers)
        ]

    if filtered.empty:
        st.warning("No records match the selected filters.")
        st.stop()

    total_observations = int(
        filtered["PRICE_OBSERVATION_COUNT"].sum()
    )
    average_cost = filtered[
        "AVERAGE_TOTAL_COST_PERCENTAGE"
    ].mean()

    provider_count = filtered["PROVIDER_NAME"].nunique()
    corridor_count = filtered[
        ["SENDING_COUNTRY", "RECEIVING_COUNTRY"]
    ].drop_duplicates().shape[0]

    col1, col2, col3, col4 = st.columns(4)

    col1.metric("Price observations", f"{total_observations:,}")
    col2.metric("Average remittance cost", f"{average_cost:.2f}%")
    col3.metric("Providers", f"{provider_count:,}")
    col4.metric("Corridors", f"{corridor_count:,}")

    st.divider()

    st.subheader("Provider Cost Comparison")

    provider_costs = (
        filtered.groupby("PROVIDER_NAME")
        .apply(
            lambda x: pd.Series({
                "Average Cost (%)": (
                    x["AVERAGE_TOTAL_COST_PERCENTAGE"]
                    * x["PRICE_OBSERVATION_COUNT"]
                ).sum() / x["PRICE_OBSERVATION_COUNT"].sum()
            }),
            include_groups=False
        )
        .reset_index()
        .sort_values("Average Cost (%)")
    )

    st.bar_chart(
        provider_costs.set_index("PROVIDER_NAME")
    )

    left, right = st.columns(2)

    with left:
        st.subheader("Remittance Cost by Reporting Period")
        period_costs = (
            filtered.groupby("PERIOD_LABEL")
            .apply(
                lambda x: pd.Series({
                    "Average Cost (%)": (
                        x["AVERAGE_TOTAL_COST_PERCENTAGE"]
                        * x["PRICE_OBSERVATION_COUNT"]
                    ).sum() / x["PRICE_OBSERVATION_COUNT"].sum()
                }),
                include_groups=False
            )
        )
        st.line_chart(period_costs)

    with right:
        st.subheader("Cost by Sending Country")
        country_costs = (
            filtered.groupby("SENDING_COUNTRY")
            ["AVERAGE_TOTAL_COST_PERCENTAGE"]
            .mean()
            .sort_values()
            .tail(15)
        )
        st.bar_chart(country_costs)

    st.divider()

    st.subheader("Provider Cost Ranking")
    st.dataframe(
        provider_costs.reset_index(drop=True),
        use_container_width=True,
        hide_index=True
    )

    st.subheader("Remittance Price Records")
    st.dataframe(
        filtered.sort_values(
            "AVERAGE_TOTAL_COST_PERCENTAGE"
        ),
        use_container_width=True,
        hide_index=True
    )

    st.subheader("Service Observation Details")
    st.dataframe(
        observations.head(100),
        use_container_width=True,
        hide_index=True
    )

    st.caption(
        "Data source: World Bank Remittance Prices Worldwide. "
        "Data is retrieved directly from the Oracle project PDB. "
        "Dashboard access is read-only."
    )

except Exception as error:
    st.error("Unable to load dashboard data from Oracle.")
    st.code(str(error))
    st.info(
        "Check the Oracle connection settings, PDB availability, "
        "and SELECT privileges for PHASE6_READONLY."
    )
