const {onRequest} = require("firebase-functions/v2/https");

const FALLBACK_LOCATION = {lat: 1.29027, lng: 103.851959};

const TOURIST_ATTRACTIONS = [
  {id: "001", name: "Jurong Bird Park", lat: 1.3182, lng: 103.7068},
  {id: "002", name: "Marina Bay Sands", lat: 1.2834, lng: 103.8607},
  {id: "003", name: "Gardens by the Bay", lat: 1.2816, lng: 103.8636},
  {id: "004", name: "Singapore Zoo", lat: 1.4043, lng: 103.793},
  {id: "005", name: "Sentosa Merlion Plaza", lat: 1.254, lng: 103.8172},
];

function toRadians(value) {
  return (value * Math.PI) / 180;
}

function haversineDistanceMeters(lat1, lng1, lat2, lng2) {
  const earthRadius = 6371000;
  const deltaLat = toRadians(lat2 - lat1);
  const deltaLng = toRadians(lng2 - lng1);

  const a = Math.sin(deltaLat / 2) * Math.sin(deltaLat / 2) +
    Math.cos(toRadians(lat1)) * Math.cos(toRadians(lat2)) *
    Math.sin(deltaLng / 2) * Math.sin(deltaLng / 2);

  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return earthRadius * c;
}

function nearestAttractionFor(lat, lng) {
  let nearest = TOURIST_ATTRACTIONS[0];
  let minDistance = Number.POSITIVE_INFINITY;

  for (const attraction of TOURIST_ATTRACTIONS) {
    const distance = haversineDistanceMeters(lat, lng, attraction.lat, attraction.lng);
    if (distance < minDistance) {
      minDistance = distance;
      nearest = attraction;
    }
  }

  return nearest;
}

function extractClientIp(request) {
  const forwarded = request.headers["x-forwarded-for"];
  if (typeof forwarded === "string" && forwarded.length > 0) {
    return forwarded.split(",")[0].trim();
  }

  if (Array.isArray(forwarded) && forwarded.length > 0) {
    return forwarded[0].split(",")[0].trim();
  }

  return request.ip || "";
}

async function resolveGeoFromIp(ip) {
  if (!ip) {
    return FALLBACK_LOCATION;
  }

  const response = await fetch(`https://ipapi.co/${ip}/json/`);
  if (!response.ok) {
    return FALLBACK_LOCATION;
  }

  const payload = await response.json();
  if (typeof payload.latitude !== "number" || typeof payload.longitude !== "number") {
    return FALLBACK_LOCATION;
  }

  return {
    lat: payload.latitude,
    lng: payload.longitude,
  };
}

exports.nearestAttraction = onRequest({invoker: "public"}, async (request, response) => {
  response.set("Access-Control-Allow-Origin", "*");
  response.set("Access-Control-Allow-Methods", "GET, OPTIONS");

  if (request.method === "OPTIONS") {
    response.status(204).send("");
    return;
  }

  try {
    const clientIp = extractClientIp(request);
    const currentLocation = await resolveGeoFromIp(clientIp);
    const nearest = nearestAttractionFor(currentLocation.lat, currentLocation.lng);

    response.status(200).json({
      id: nearest.id,
      target_lat: nearest.lat,
      target_lng: nearest.lng,
    });
  } catch (error) {
    console.error("Failed to resolve nearest attraction", error);
    response.status(500).json({
      error: "Unable to resolve nearest attraction",
    });
  }
});
