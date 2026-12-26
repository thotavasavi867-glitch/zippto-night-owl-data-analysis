
import streamlit as st
import pandas as pd
import plotly.express as px

# Page configuration
st.set_page_config(
    page_title="Zippto Night Owl Dashboard",
    page_icon="🌙",
    layout="wide"
)

# Load dashboard data
@st.cache_data
def load_data():
    df = pd.read_csv("dashboard_data.csv.gz", compression="gzip")
    return df

df = load_data()

# Dashboard title
st.title("🌙 Zippto Night Owl")
st.subheader("Night-time Orders: Growth vs Profitability")

# Sidebar filters
st.sidebar.header("Dashboard Filters")

cities = ["All"] + sorted(df["city"].dropna().unique().tolist())
selected_city = st.sidebar.selectbox("Select City", cities)

hour_bands = ["All", "Night", "Day"]
selected_band = st.sidebar.selectbox("Select Hour Band", hour_bands)

weeks = ["All"] + sorted(df["week"].dropna().unique().tolist())
selected_week = st.sidebar.selectbox("Select Week", weeks)

groups = ["All"] + sorted(df["experiment_group"].dropna().unique().tolist())
selected_group = st.sidebar.selectbox("Experiment Group", groups)

# Apply filters
filtered = df.copy()

if selected_city != "All":
    filtered = filtered[filtered["city"] == selected_city]

if selected_band != "All":
    filtered = filtered[filtered["hour_band"] == selected_band]

if selected_week != "All":
    filtered = filtered[filtered["week"] == selected_week]

if selected_group != "All":
    filtered = filtered[filtered["experiment_group"] == selected_group]

# KPI calculations
total_orders = filtered["order_id"].nunique()
total_gmv = filtered["gmv"].sum()
aov = filtered["gmv"].mean()
cm_per_order = filtered["contribution_margin"].mean()

on_time = (
    filtered["delivered_minutes"] <= filtered["promised_minutes"]
).mean() * 100

# Repeat rate among night customers
night_data = filtered[filtered["hour_band"] == "Night"]

customer_orders = (
    night_data.groupby("customer_id")["order_id"].nunique()
)

repeat_rate = (
    (customer_orders >= 2).mean() * 100
    if len(customer_orders) > 0 else 0
)

# Display KPIs
st.header("Business Overview")

c1, c2, c3 = st.columns(3)
c1.metric("Total Orders", f"{total_orders:,}")
c2.metric("Total GMV", f"₹{total_gmv:,.0f}")
c3.metric("Average Order Value", f"₹{aov:,.2f}")

c4, c5, c6 = st.columns(3)
c4.metric("Contribution Margin / Order", f"₹{cm_per_order:,.2f}")
c5.metric("On-Time Delivery", f"{on_time:.2f}%")
c6.metric("Night Repeat Rate", f"{repeat_rate:.2f}%")

# City-wise analysis
st.header("City-wise Performance")

city_data = (
    filtered.groupby("city")
    .agg(
        Orders=("order_id", "nunique"),
        GMV=("gmv", "sum"),
        Contribution=("contribution_margin", "sum")
    )
    .reset_index()
)

fig_city = px.bar(
    city_data,
    x="city",
    y="Contribution",
    color="city",
    title="Contribution by City"
)

st.plotly_chart(fig_city, use_container_width=True)

# Night vs Day analysis
st.header("Night vs Day Performance")

band_data = (
    filtered.groupby("hour_band")
    .agg(
        Orders=("order_id", "nunique"),
        GMV=("gmv", "sum"),
        Contribution=("contribution_margin", "sum")
    )
    .reset_index()
)

fig_band = px.bar(
    band_data,
    x="hour_band",
    y="Contribution",
    color="hour_band",
    title="Contribution: Night vs Day"
)

st.plotly_chart(fig_band, use_container_width=True)

# Weekly trend
st.header("Weekly Order Trend")

weekly_data = (
    filtered.groupby("week")
    .agg(Orders=("order_id", "nunique"))
    .reset_index()
)

fig_week = px.line(
    weekly_data,
    x="week",
    y="Orders",
    markers=True,
    title="Orders Over Time"
)

st.plotly_chart(fig_week, use_container_width=True)

# Experiment analysis
st.header("Free Delivery Experiment")

experiment_data = (
    filtered.groupby("experiment_group")
    .agg(
        Orders=("order_id", "nunique"),
        GMV=("gmv", "sum"),
        Contribution=("contribution_margin", "sum")
    )
    .reset_index()
)

st.dataframe(experiment_data, use_container_width=True)

# Detailed order data
st.header("Order-level Details")
st.dataframe(filtered.head(500), use_container_width=True)

st.caption("Zippto Night Owl | Data Analytics Project")
