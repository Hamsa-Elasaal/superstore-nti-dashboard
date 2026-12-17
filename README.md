# Superstore Profitability Dashboard

A Power BI report on four years of US retail orders, rebuilt as a single interactive HTML page: where the revenue comes from, which sub-categories lose money while still selling, and what discounting does to the margin.

![Overview page of the report](nti-overview.jpg)

*The Executive Overview page, exported from Power BI.*

![Strategic Performance page with 2015 selected](nti-strategic-2015.jpg)

*The Strategic Performance page, exported from Power BI, with 2015 selected in the year slicer.*

## The question

Revenue is the easy number. This report starts from the harder one: of 2,297,201 in sales across 5,009 orders, only 286,397 is left as profit, a 12.5% margin, and a handful of sub-categories are negative. The question is which ones, why, and how much discount it takes before a sale stops being worth making.

## Try it

`index.html` is an HTML adaptation of the report. Same figures, same questions, rebuilt so the filters work without Power BI installed. It is not a Power BI Service share: every counter and chart is recalculated in the browser from the same order table, so one filter moves the whole page.

Filters: year, category, customer segment and region. The figures in the page follow the selection.

The colours come from the report's own custom theme, Accessible Tidal: navy, blue, deep green and sage on a light ground.

## What the numbers say

1. **Profit is thin and uneven.** Technology earns a 17.4% margin, Office Supplies 17.0%, Furniture 2.5%. The same amount of selling produces seven times the profit depending on the category.
2. **Three sub-categories lose money.** Tables (-17,725), Bookcases (-3,473) and Supplies (-1,189). Tables alone loses more than the other two together, and it does it while selling, not while sitting idle.
3. **Discount is where the margin goes.** Lines with no discount earn 321.0K of profit. Profit is still positive at 11-20% discount (91.8K) and turns negative at 21-30% (-10.4K), then collapses above 30%. The average line carries a 15.6% discount.
4. **The West is the largest region and the leakiest.** 725.5K of sales and 108.4K of profit, but 11.7% of its orders carry a returned line against 3.1% in the East.
5. **Growth is in the year, not the season.** 2017 sells 51.4% more than 2014, while the monthly shape stays similar across all four years. November is the strongest month and February the weakest.
6. **Delivery mode barely changes the economics.** Standard Class carries 59.7% of lines at an average of 5.0 days from order to shipment; Same Day is 5.4% of lines.
7. **Consumer is the volume, Home Office is the margin.** Consumer brings 1.16M of sales at 11.5%, Home Office 429.7K at 14.0%.

## Data

9,994 order lines forming 5,009 orders, 793 customers, 1,850 products, four years (2014 to 2017), with returns recorded separately against order numbers.

What this repository publishes is the page and its aggregates. No customer name, order identifier or row-level record is published, and the original workbook stays private. The report names a regional manager per region; those names are left out of the page on purpose.

## Source

The table is the widely used Superstore sample dataset, with fictional customers and products, and it is the same data behind many public retail analytics exercises. What is her own work is everything after the raw file: her workbook holds the orders and returns tables, and her SQL file builds the cleaned tables and the queries behind this report's figures. The raw file carries no licence statement, so nothing here is presented as a real retailer's result, and the page says so in its notes.

## The queries

The queries behind this report's figures are mine, and they are in `queries.sql`: the cleaned orders and returns tables they run on, then the aggregation behind each dashboard page. They are written in T-SQL for SQL Server.

## Tools

Power BI Desktop for the model, the measures and the five report pages (Home, Executive Overview, Strategic Performance, Sales and Customer Insights, Product and Profitability Deep Dive). The web adaptation is HTML, CSS and vanilla JavaScript, one file with no external requests, so it works offline and loads nothing from a third party.

## What I would add next

- A discount ceiling by sub-category, rather than one rule for the whole catalogue.
- The West's return concentration split by sub-category, since it is the one number that does not fit the rest of the picture.
- A margin view that separates the products carrying the revenue from the products carrying the profit.

## Files

- `index.html` the interactive page
- `README.md` this file
- `queries.sql` the SQL queries behind the report's figures
- `nti-overview.jpg` the original Executive Overview page, exported from Power BI
- `nti-strategic-2015.jpg` the Strategic Performance page with 2015 selected, exported from Power BI
