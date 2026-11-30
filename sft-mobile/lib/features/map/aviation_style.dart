// Aviation map styles (Mapbox GL style subset) for MapTiler's OpenMapTiles
// vector tiles, one layout in a dark and a muted light palette. Kept in Dart
// rather than as an asset so they always ship with the code that reads them.
//
// Fills are opaque on purpose: translucent fills show seams at tile edges.

class _MapColors {
  final String land,
      residential,
      park,
      wood,
      water,
      boundaryState,
      boundaryCountry,
      roadMinor,
      roadMajor,
      building,
      aerodrome,
      apron,
      taxiway,
      runway,
      centreline,
      countryText,
      cityText,
      aerodromeText,
      runwayText,
      gateText,
      gateHalo;

  const _MapColors({
    required this.land,
    required this.residential,
    required this.park,
    required this.wood,
    required this.water,
    required this.boundaryState,
    required this.boundaryCountry,
    required this.roadMinor,
    required this.roadMajor,
    required this.building,
    required this.aerodrome,
    required this.apron,
    required this.taxiway,
    required this.runway,
    required this.centreline,
    required this.countryText,
    required this.cityText,
    required this.aerodromeText,
    required this.runwayText,
    required this.gateText,
    required this.gateHalo,
  });
}

final darkAviationStyle = _style(
  id: "sft-dark-aviation",
  version: 7,
  name: "SFT Dark Aviation",
  c: const _MapColors(
    land: "#161B29",
    residential: "#1A202F",
    park: "#172023",
    wood: "#161E21",
    water: "#0B0F18",
    boundaryState: "#2A3148",
    boundaryCountry: "#3A4363",
    roadMinor: "#20273A",
    roadMajor: "#262E44",
    building: "#242B40",
    aerodrome: "#172430",
    apron: "#232A3E",
    taxiway: "#3B4566",
    runway: "#4A5476",
    centreline: "#EEF1F7",
    countryText: "#5E6886",
    cityText: "#7C86A3",
    aerodromeText: "#F29A82",
    runwayText: "#E76F51",
    gateText: "#7FE0D3",
    gateHalo: "#0E1119",
  ),
);

/// Land sits a step below the app's off-white cards and water is a muted
/// grey-blue, so the coral aircraft and teal sectors stay the loudest things.
final lightAviationStyle = _style(
  id: "sft-light-aviation",
  version: 1,
  name: "SFT Light Aviation",
  c: const _MapColors(
    land: "#E9ECF1",
    residential: "#E3E6EC",
    park: "#DCE6DE",
    wood: "#DDE6DF",
    water: "#C3D0E0",
    boundaryState: "#C2C9D6",
    boundaryCountry: "#A4AEC0",
    roadMinor: "#F1F2F5",
    roadMajor: "#F5F6F8",
    building: "#D8DCE4",
    aerodrome: "#DBE3E7",
    apron: "#CDD3DD",
    taxiway: "#B4BCCB",
    runway: "#8E98AC",
    centreline: "#F6F7FA",
    countryText: "#6B7488",
    cityText: "#535D71",
    aerodromeText: "#A8412A",
    runwayText: "#A8412A",
    gateText: "#1A6C62",
    gateHalo: "#E9ECF1",
  ),
);

Map<String, dynamic> _style({
  required String id,
  required int version,
  required String name,
  required _MapColors c,
}) => {
  // Rendered tiles are cached on disk per id + metadata.version: bump the
  // version whenever a style changes, or old tiles keep showing.
  "id": id,
  "metadata": {"version": version},
  "version": 8,
  "name": name,
  "sources": {
    "openmaptiles": {"type": "vector"},
  },
  "layers": [
    {
      "id": "background",
      "type": "background",
      "paint": {"background-color": c.land},
    },
    {
      "id": "landuse-residential",
      "type": "fill",
      "source": "openmaptiles",
      "source-layer": "landuse",
      "minzoom": 9,
      "filter": ["==", "class", "residential"],
      "paint": {"fill-color": c.residential},
    },
    {
      "id": "park",
      "type": "fill",
      "source": "openmaptiles",
      "source-layer": "park",
      "minzoom": 8,
      "paint": {"fill-color": c.park},
    },
    {
      "id": "landcover-wood",
      "type": "fill",
      "source": "openmaptiles",
      "source-layer": "landcover",
      "filter": ["==", "class", "wood"],
      "paint": {"fill-color": c.wood},
    },
    {
      "id": "water",
      "type": "fill",
      "source": "openmaptiles",
      "source-layer": "water",
      "paint": {"fill-color": c.water},
    },
    {
      "id": "waterway",
      "type": "line",
      "source": "openmaptiles",
      "source-layer": "waterway",
      "minzoom": 8,
      "paint": {
        "line-color": c.water,
        "line-width": {
          "stops": [
            [8, 0.5],
            [14, 2],
          ],
        },
      },
    },
    {
      "id": "boundary-state",
      "type": "line",
      "source": "openmaptiles",
      "source-layer": "boundary",
      "minzoom": 4,
      "filter": [
        "all",
        ["==", "admin_level", 4],
        ["!=", "maritime", 1],
      ],
      "paint": {
        "line-color": c.boundaryState,
        "line-width": 0.8,
        "line-dasharray": [3, 2],
      },
    },
    {
      "id": "boundary-country",
      "type": "line",
      "source": "openmaptiles",
      "source-layer": "boundary",
      "filter": [
        "all",
        ["==", "admin_level", 2],
        ["!=", "maritime", 1],
      ],
      "paint": {
        "line-color": c.boundaryCountry,
        "line-width": {
          "stops": [
            [2, 0.6],
            [8, 1.4],
          ],
        },
      },
    },
    {
      "id": "road-minor",
      "type": "line",
      "source": "openmaptiles",
      "source-layer": "transportation",
      "minzoom": 12,
      "filter": ["in", "class", "minor", "service", "tertiary"],
      "paint": {
        "line-color": c.roadMinor,
        "line-width": {
          "stops": [
            [12, 0.5],
            [16, 4],
          ],
        },
      },
    },
    {
      "id": "road-major",
      "type": "line",
      "source": "openmaptiles",
      "source-layer": "transportation",
      "minzoom": 6,
      "filter": ["in", "class", "motorway", "trunk", "primary", "secondary"],
      "paint": {
        "line-color": c.roadMajor,
        "line-width": {
          "stops": [
            [6, 0.5],
            [12, 1.6],
            [16, 6],
          ],
        },
      },
    },
    {
      "id": "building",
      "type": "fill",
      "source": "openmaptiles",
      "source-layer": "building",
      "minzoom": 13,
      "paint": {"fill-color": c.building},
    },
    {
      "id": "aerodrome-area",
      "type": "fill",
      "source": "openmaptiles",
      "source-layer": "aeroway",
      "minzoom": 9,
      "filter": ["==", "class", "aerodrome"],
      "paint": {"fill-color": c.aerodrome},
    },
    {
      "id": "apron",
      "type": "fill",
      "source": "openmaptiles",
      "source-layer": "aeroway",
      "minzoom": 11,
      "filter": ["==", "class", "apron"],
      "paint": {"fill-color": c.apron},
    },
    {
      "id": "taxiway",
      "type": "line",
      "source": "openmaptiles",
      "source-layer": "aeroway",
      "minzoom": 11,
      "filter": [
        "all",
        ["==", "\$type", "LineString"],
        ["==", "class", "taxiway"],
      ],
      "paint": {
        "line-color": c.taxiway,
        "line-width": {
          "stops": [
            [11, 0.6],
            [13, 1.5],
            [15, 5],
            [18, 22],
          ],
        },
      },
    },
    {
      "id": "runway-area",
      "type": "fill",
      "source": "openmaptiles",
      "source-layer": "aeroway",
      "minzoom": 10,
      "filter": [
        "all",
        ["==", "\$type", "Polygon"],
        ["==", "class", "runway"],
      ],
      "paint": {"fill-color": c.runway},
    },
    {
      "id": "runway",
      "type": "line",
      "source": "openmaptiles",
      "source-layer": "aeroway",
      "minzoom": 9,
      "filter": [
        "all",
        ["==", "\$type", "LineString"],
        ["==", "class", "runway"],
      ],
      "paint": {
        "line-color": c.runway,
        "line-width": {
          "stops": [
            [9, 1],
            [11, 3],
            [13, 9],
            [15, 30],
            [18, 120],
          ],
        },
      },
    },
    {
      "id": "runway-centreline",
      "type": "line",
      "source": "openmaptiles",
      "source-layer": "aeroway",
      "minzoom": 13,
      "filter": [
        "all",
        ["==", "\$type", "LineString"],
        ["==", "class", "runway"],
      ],
      "paint": {
        "line-color": c.centreline,
        "line-opacity": 0.7,
        "line-width": {
          "stops": [
            [13, 0.5],
            [17, 1.5],
          ],
        },
        "line-dasharray": [6, 6],
      },
    },
    {
      "id": "place-country",
      "type": "symbol",
      "source": "openmaptiles",
      "source-layer": "place",
      "maxzoom": 7,
      "filter": ["==", "class", "country"],
      "layout": {
        "text-field": "{name:latin}",
        "text-size": {
          "stops": [
            [2, 10],
            [6, 14],
          ],
        },
        "text-transform": "uppercase",
        "text-letter-spacing": 0.15,
      },
      "paint": {
        "text-color": c.countryText,
        "text-halo-color": c.land,
        "text-halo-width": 1.2,
      },
    },
    {
      "id": "place-city",
      "type": "symbol",
      "source": "openmaptiles",
      "source-layer": "place",
      "minzoom": 5,
      "maxzoom": 13,
      "filter": ["in", "class", "city", "town"],
      "layout": {
        "text-field": "{name:latin}",
        "text-size": {
          "stops": [
            [5, 10],
            [12, 14],
          ],
        },
      },
      "paint": {
        "text-color": c.cityText,
        "text-halo-color": c.land,
        "text-halo-width": 1.2,
      },
    },
    {
      "id": "aerodrome-code",
      "type": "symbol",
      "source": "openmaptiles",
      "source-layer": "aerodrome_label",
      "minzoom": 7,
      "maxzoom": 11,
      "filter": ["has", "icao"],
      "layout": {
        "text-field": "{icao}",
        "text-size": 11,
        "text-letter-spacing": 0.1,
      },
      "paint": {
        "text-color": c.aerodromeText,
        "text-halo-color": c.land,
        "text-halo-width": 1.5,
      },
    },
    {
      "id": "aerodrome-name",
      "type": "symbol",
      "source": "openmaptiles",
      "source-layer": "aerodrome_label",
      "minzoom": 11,
      "layout": {"text-field": "{name:latin}", "text-size": 13},
      "paint": {
        "text-color": c.aerodromeText,
        "text-halo-color": c.land,
        "text-halo-width": 1.5,
      },
    },
    {
      "id": "runway-ref",
      "type": "symbol",
      "source": "openmaptiles",
      "source-layer": "aeroway",
      "minzoom": 13,
      "filter": [
        "all",
        ["==", "class", "runway"],
        ["has", "ref"],
      ],
      "layout": {
        "text-field": "{ref}",
        "text-size": {
          "stops": [
            [13, 10],
            [16, 14],
          ],
        },
        "symbol-placement": "line",
      },
      "paint": {
        "text-color": c.runwayText,
        "text-halo-color": c.land,
        "text-halo-width": 1.5,
      },
    },
    {
      "id": "gate-ref",
      "type": "symbol",
      "source": "openmaptiles",
      "source-layer": "aeroway",
      "minzoom": 15,
      "filter": [
        "all",
        ["==", "class", "gate"],
        ["has", "ref"],
      ],
      "layout": {
        "text-field": "{ref}",
        "text-size": {
          "stops": [
            [15, 10],
            [18, 14],
          ],
        },
      },
      "paint": {
        "text-color": c.gateText,
        "text-halo-color": c.gateHalo,
        "text-halo-width": 2,
      },
    },
  ],
};
