---
name: measured-uv-index
description: Check the latest observed UV index and graph measured versus projected UV throughout the day, using ARPANSA live data in Australia. Use for current or measured UV questions and daily UV graphs.
---

# Measured UV index

Return a freshly retrieved measurement, its location, category, and local observation time with a source link, followed by a graph of measured and projected UV throughout that day. Keep accompanying prose to one or two sentences. Omit the graph only if the user asks for a text-only answer or the series cannot be verified.

## Location and source

Use the city or suburb supplied in the current conversation. Ask for location if absent; do not infer it from timezone or filesystem paths. Melbourne in the original example is not a permanent default.

For Australia, fetch the official [ARPANSA live XML feed](https://uvdata.arpansa.gov.au/xml/uvvalues.xml). Its [field documentation](https://www.arpansa.gov.au/our-services/monitoring/ultraviolet-radiation-monitoring/ultraviolet-radation-data-information) identifies `index` as measured UV, `time` and `date` as local observation time, `utcdatetime` as UTC, and `status` as availability.

Fetch anew for each request. Search snippets, forecasts, clear-sky models, and today's maximum do not establish the current measured value. If web tools reject the XML content type, run the included helper through PowerShell:

```powershell
& '<skill-directory>/scripts/get-measured-uv.ps1' -Location 'Melbourne'
```

Replace `<skill-directory>` with this skill's actual directory. The helper handles a leading UTF-8 BOM, matches station names without case sensitivity, and returns freshness metadata as JSON. When no station matches it reports available stations. For a suburb, identify an appropriate nearby station and disclose that station; do not claim a suburb-specific measurement.

Outside Australia, find an official monitoring service with a recent observed reading. If only forecasts are available, say a current measurement could not be verified.

## Check freshness and report

- Require a numeric, nonnegative reading and an available status. Zero is valid; missing values are not zero.
- Compare the observation's UTC timestamp with current time. The helper marks observations older than 10 minutes, or more than 2 minutes in the future, as unsuitable for a current claim. This is a workflow threshold, not an ARPANSA specification.
- For stale or unavailable data, report the limitation and optionally the last valid reading with its timestamp clearly labelled. Do not describe stale data as current.
- Show local observation time and date. If adding a timezone label, use the station's timezone and account for daylight saving; do not use the host timezone for another city.
- Categories: below 3 Low; 3 to below 6 Moderate; 6 to below 8 High; 8 to below 11 Very high; 11 or more Extreme. Preserve the feed's decimal value.
- Attribute measurements to ARPANSA and link to the live feed or [live chart](https://uvdata.arpansa.gov.au/uvlevel). Never hard-code a prior reading.

Example: “Melbourne's latest measured UV index is **[value] ([category])**, recorded at **[local time and date]**. [ARPANSA live measurements](https://uvdata.arpansa.gov.au/xml/uvvalues.xml)”

## Day-long graph

On Windows, use the included helper to fetch both series and create a PNG plus the raw JSON snapshot. Use the current chat's outputs directory for deliverables:

```powershell
& '<skill-directory>/scripts/get-uv-day-graph.ps1' -Location 'Melbourne' -OutputPath '<absolute-outputs-directory>/melbourne-uv.png'
```

The date defaults to the station's latest observation date. For an explicitly requested date, pass `-Date 'yyyy-MM-dd'`. Fetch current index separately with `get-measured-uv.ps1` so its freshness rules still apply.

The graph API is the official chart's data source, discovered from its published JavaScript. `api/categoriesSites` supplies station coordinates; `api/uvlevel/?longitude=...&latitude=...&date=yyyy-MM-dd` returns `GraphData` with local `Date`, `Measured`, and `Forecast`. Treat this as an undocumented chart endpoint: if its schema changes, inspect the official chart rather than inventing data.

Label the solid line **Measured** and the dashed line **Projected (clear sky)**. ARPANSA's calculated curve assumes no cloud cover, as explained in its [chart guide](https://www.arpansa.gov.au/our-services/monitoring/ultraviolet-radiation-monitoring/ultraviolet-radiation-index/how-use-uv); it is not a cloud-adjusted forecast. Preserve null measurements as gaps, do not interpolate missing observations, and never extend measurements into the future. Use local time on the horizontal axis, UV index on the vertical axis, and the station/date in the title. Include source attribution and the latest measured point's time. On other platforms, plot the same verified data with available plotting tools.

Inspect the PNG before delivery and embed it inline using an absolute local path. If either series is unavailable, state what is missing and show only verified data; never synthesize a projected curve from a single current reading.
