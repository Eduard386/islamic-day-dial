/**
 * Geocentric moon phase and the bright limb's direction on the local sky.
 *
 * Positions follow the compact Meeus series used by suncalc (Astronomical
 * Algorithms, low-precision sun and moon). Illumination uses the phase angle
 * between those positions. The bright-limb position angle is Meeus chapter 48.
 * The parallactic angle is Meeus chapter 14. Nothing here reads the Hijri date.
 *
 * Accuracy is about two degrees in limb direction and about two percent in
 * illuminated fraction. Topocentric parallax and refraction are omitted.
 * Within about one degree of the zenith the parallactic angle is poorly
 * defined and can swing quickly; that is a property of the local vertical.
 *
 * Altitude is the geometric height of the moon's center (Meeus chapter 13).
 * Above the horizon means that height is positive. Without a usable location
 * the altitude is unknown and the night glyph stays visible.
 */

import type { Location } from './types.js';

const DEG = Math.PI / 180;
const OBLIQUITY = 23.4397 * DEG;
const SUN_KM = 149_597_870.7;

export type MoonAppearance = {
  /** 0 at new moon, 0.25 at first quarter, 0.5 at full, 0.75 at last quarter. */
  moonPhase: number;
  /** Illuminated fraction of the apparent disk, 0–1. */
  moonIllumination: number;
  isWaxing: boolean;
  /** Degrees east of celestial north, in (-180, 180]. */
  brightLimbAngle: number;
  /** Degrees. Null when no geographic location was supplied. */
  parallacticAngle: number | null;
  /**
   * Clockwise degrees from the local zenith to the midpoint of the bright limb.
   * Without a location this is the conventional diagram, not the local sky:
   * 90 when waxing (lit on the right), 270 when waning (lit on the left).
   */
  moonRotationAngle: number;
  /** False when the rotation is the conventional diagram rather than the local sky. */
  geographicOrientation: boolean;
  /**
   * Degrees of the moon's center above the geometric horizon.
   * Null when no usable location was supplied.
   */
  moonAltitude: number | null;
  /**
   * True when the center is above the horizon.
   * True without a location, so the night glyph stays visible.
   */
  aboveHorizon: boolean;
};

function clamp(value: number, min: number, max: number): number {
  return Math.min(max, Math.max(min, value));
}

function wrap360(degrees: number): number {
  const x = degrees % 360;
  return x < 0 ? x + 360 : x;
}

function wrap180(degrees: number): number {
  const x = wrap360(degrees);
  return x > 180 ? x - 360 : x;
}

function daysSinceJ2000(date: Date): number {
  return date.getTime() / 86_400_000 - 10_957.5;
}

function julianDay(date: Date): number {
  return date.getTime() / 86_400_000 + 2_440_587.5;
}

function sunEcliptic(days: number): { lon: number; distKm: number } {
  const anomaly = (357.5291 + 0.98560028 * days) * DEG;
  const center =
    (1.9148 * Math.sin(anomaly) + 0.02 * Math.sin(2 * anomaly) + 0.0003 * Math.sin(3 * anomaly)) * DEG;
  const lon = anomaly + center + 102.9372 * DEG + Math.PI;
  const distKm = (1.00014 - 0.01671 * Math.cos(anomaly) - 0.00014 * Math.cos(2 * anomaly)) * SUN_KM;
  return { lon, distKm };
}

function moonEcliptic(days: number): { lon: number; lat: number; distKm: number } {
  const meanLon = (218.316 + 13.176396 * days) * DEG;
  const anomaly = (134.963 + 13.064993 * days) * DEG;
  const latitudeArg = (93.272 + 13.22935 * days) * DEG;
  return {
    lon: meanLon + 6.289 * DEG * Math.sin(anomaly),
    lat: 5.128 * DEG * Math.sin(latitudeArg),
    distKm: 385001 - 20905 * Math.cos(anomaly),
  };
}

function geometricAltitudeRadians(hourAngle: number, latitude: number, declination: number): number {
  const sine = clamp(
    Math.sin(latitude) * Math.sin(declination) +
      Math.cos(latitude) * Math.cos(declination) * Math.cos(hourAngle),
    -1,
    1,
  );
  return Math.asin(sine);
}

function equatorial(lon: number, lat: number): { ra: number; dec: number } {
  return {
    ra: Math.atan2(
      Math.sin(lon) * Math.cos(OBLIQUITY) - Math.tan(lat) * Math.sin(OBLIQUITY),
      Math.cos(lon),
    ),
    dec: Math.asin(
      Math.sin(lat) * Math.cos(OBLIQUITY) + Math.cos(lat) * Math.sin(OBLIQUITY) * Math.sin(lon),
    ),
  };
}

function greenwichSiderealDegrees(jd: number): number {
  const days = jd - 2_451_545.0;
  const centuries = days / 36525;
  return wrap360(
    280.46061837 +
      360.98564736629 * days +
      0.000387933 * centuries * centuries -
      (centuries * centuries * centuries) / 38_710_000,
  );
}

function hasUsableLocation(location: Location | null): location is Location {
  if (!location) return false;
  return (
    Number.isFinite(location.latitude) &&
    Number.isFinite(location.longitude) &&
    location.latitude >= -90 &&
    location.latitude <= 90 &&
    location.longitude >= -180 &&
    location.longitude <= 180
  );
}

/** Illuminated fraction produced by a same-radius shadow circle this many radii away. */
export function illuminatedFractionForSeparation(distanceInRadii: number): number {
  const distance = clamp(distanceInRadii, 0, 2);
  if (distance === 0) return 0;
  if (distance >= 2) return 1;
  const intersection =
    2 * Math.acos(distance / 2) - (distance / 2) * Math.sqrt(Math.max(0, 4 - distance * distance));
  return 1 - intersection / Math.PI;
}

/**
 * Offset of the shadow circle, in moon radii, for the existing two-circle disk.
 * Negative: before rotation, the bright limb points to the right.
 * Near 0 the disk is dark. Near -2 it is full.
 */
export function moonDiskShadowOffset(illumination: number): number {
  const target = clamp(illumination, 0, 1);
  if (target <= 0) return 0;
  if (target >= 1) return -2;
  let low = 0;
  let high = 2;
  for (let step = 0; step < 48; step += 1) {
    const mid = (low + high) / 2;
    if (illuminatedFractionForSeparation(mid) < target) low = mid;
    else high = mid;
  }
  return -((low + high) / 2);
}

export function getMoonAppearance(date: Date, location: Location | null): MoonAppearance {
  const days = daysSinceJ2000(date);
  const sun = sunEcliptic(days);
  const moon = moonEcliptic(days);
  const sunEq = equatorial(sun.lon, 0);
  const moonEq = equatorial(moon.lon, moon.lat);

  const elongation = wrap360((moon.lon - sun.lon) / DEG);
  const isWaxing = elongation < 180;
  const moonPhase = elongation / 360;

  const cosElongation = clamp(
    Math.sin(sunEq.dec) * Math.sin(moonEq.dec) +
      Math.cos(sunEq.dec) * Math.cos(moonEq.dec) * Math.cos(sunEq.ra - moonEq.ra),
    -1,
    1,
  );
  const geocentricElongation = Math.acos(cosElongation);
  const phaseAngle = Math.atan2(
    sun.distKm * Math.sin(geocentricElongation),
    moon.distKm - sun.distKm * Math.cos(geocentricElongation),
  );
  const moonIllumination = clamp((1 + Math.cos(phaseAngle)) / 2, 0, 1);

  const brightLimb = Math.atan2(
    Math.cos(sunEq.dec) * Math.sin(sunEq.ra - moonEq.ra),
    Math.sin(sunEq.dec) * Math.cos(moonEq.dec) -
      Math.cos(sunEq.dec) * Math.sin(moonEq.dec) * Math.cos(sunEq.ra - moonEq.ra),
  );
  const brightLimbAngle = wrap180(brightLimb / DEG);

  if (!hasUsableLocation(location)) {
    return {
      moonPhase,
      moonIllumination,
      isWaxing,
      brightLimbAngle,
      parallacticAngle: null,
      moonRotationAngle: isWaxing ? 90 : 270,
      geographicOrientation: false,
      moonAltitude: null,
      aboveHorizon: true,
    };
  }

  const raDegrees = wrap360(moonEq.ra / DEG);
  const sidereal = wrap360(greenwichSiderealDegrees(julianDay(date)) + location.longitude);
  const hourAngle = wrap180(sidereal - raDegrees) * DEG;
  const latitude = clamp(location.latitude, -89.9, 89.9) * DEG;
  const parallactic = Math.atan2(
    Math.sin(hourAngle),
    Math.tan(latitude) * Math.cos(moonEq.dec) - Math.sin(moonEq.dec) * Math.cos(hourAngle),
  );
  const moonAltitude = geometricAltitudeRadians(hourAngle, latitude, moonEq.dec) / DEG;

  return {
    moonPhase,
    moonIllumination,
    isWaxing,
    brightLimbAngle,
    parallacticAngle: wrap180(parallactic / DEG),
    // q − χ: clockwise from the local zenith to the bright limb.
    // At Istanbul, first quarter on the southern meridian, this is just past 90°
    // (west, lowered by the ecliptic). The southern hemisphere lands near 270°.
    moonRotationAngle: wrap360((parallactic - brightLimb) / DEG),
    geographicOrientation: true,
    moonAltitude,
    aboveHorizon: moonAltitude > 0,
  };
}
