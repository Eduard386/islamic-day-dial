import { describe, expect, it } from 'vitest';
import { getMoonAppearance, illuminatedFractionForSeparation, moonDiskShadowOffset } from '../moon.js';
import type { Location } from '../types.js';

const ISTANBUL: Location = { latitude: 41.0082, longitude: 28.9784 };
const MECCA: Location = { latitude: 21.4225, longitude: 39.8262 };
const SINGAPORE: Location = { latitude: 1.3521, longitude: 103.8198 };
const SYDNEY: Location = { latitude: -33.8688, longitude: 151.2093 };
const CAPE_TOWN: Location = { latitude: -33.9249, longitude: 18.4241 };
const SVALBARD: Location = { latitude: 78.2232, longitude: 15.6267 };
const MCMURDO: Location = { latitude: -77.8419, longitude: 166.6863 };

function shortestDelta(a: number, b: number): number {
  const raw = ((((b - a) % 360) + 540) % 360) - 180;
  return raw;
}

describe('moon illumination', () => {
  // Compared with astronomy-engine 2.1.19 (JPL kernels), January 2025.
  it('matches a waxing crescent, quarter, full moon, and the next new moon', () => {
    const crescent = getMoonAppearance(new Date('2025-01-01T00:00:00Z'), ISTANBUL);
    expect(crescent.moonIllumination).toBeGreaterThan(0.005);
    expect(crescent.moonIllumination).toBeLessThan(0.03);
    expect(crescent.isWaxing).toBe(true);

    const quarter = getMoonAppearance(new Date('2025-01-06T15:40:00Z'), ISTANBUL);
    expect(quarter.moonIllumination).toBeCloseTo(0.466, 2);
    expect(quarter.moonPhase).toBeCloseTo(86 / 360, 2);
    expect(quarter.isWaxing).toBe(true);

    const full = getMoonAppearance(new Date('2025-01-13T18:00:00Z'), ISTANBUL);
    expect(full.moonIllumination).toBeGreaterThan(0.99);
    expect(full.isWaxing).toBe(true);

    const waning = getMoonAppearance(new Date('2025-01-21T00:00:00Z'), ISTANBUL);
    expect(waning.moonIllumination).toBeCloseTo(0.576, 2);
    expect(waning.isWaxing).toBe(false);

    const nextNew = getMoonAppearance(new Date('2025-01-29T12:00:00Z'), ISTANBUL);
    expect(nextNew.moonIllumination).toBeLessThan(0.01);
    expect(nextNew.isWaxing).toBe(false);
  });

  it('changes illumination smoothly across new moon and full moon', () => {
    const samples = Array.from({ length: 48 }, (_, index) =>
      getMoonAppearance(new Date(Date.UTC(2025, 0, 28, 12) + index * 3600_000), MECCA).moonIllumination,
    );
    for (let index = 1; index < samples.length; index += 1) {
      expect(Math.abs(samples[index] - samples[index - 1])).toBeLessThan(0.02);
    }
    expect(Math.min(...samples)).toBeLessThan(0.02);

    const fullSamples = Array.from({ length: 24 }, (_, index) =>
      getMoonAppearance(new Date(Date.UTC(2025, 0, 13) + index * 3600_000), MECCA).moonIllumination,
    );
    expect(Math.max(...fullSamples)).toBeGreaterThan(0.99);
    for (let index = 1; index < fullSamples.length; index += 1) {
      expect(Math.abs(fullSamples[index] - fullSamples[index - 1])).toBeLessThan(0.02);
    }
  });

  it('does not depend on the observer for phase or illumination', () => {
    const instant = new Date('2025-01-06T15:40:00Z');
    const illuminations = [ISTANBUL, MECCA, SINGAPORE, SYDNEY, CAPE_TOWN, SVALBARD, MCMURDO].map(
      (place) => getMoonAppearance(instant, place).moonIllumination,
    );
    for (const value of illuminations) {
      expect(value).toBeCloseTo(illuminations[0], 10);
    }
  });
});

describe('moon orientation', () => {
  it('points the bright limb west of south from Istanbul at first-quarter transit', () => {
    const moon = getMoonAppearance(new Date('2025-01-06T15:40:00Z'), ISTANBUL);
    expect(moon.geographicOrientation).toBe(true);
    expect(moon.parallacticAngle).toBeCloseTo(0, 0);
    // Clockwise from the zenith: 90° is due right, which is west when facing south.
    // The ecliptic tilt puts this limb about 23° below that horizontal.
    expect(moon.moonRotationAngle).toBeGreaterThan(100);
    expect(moon.moonRotationAngle).toBeLessThan(125);
  });

  it('points the bright limb the other way from Sydney at the same phase', () => {
    const moon = getMoonAppearance(new Date('2025-01-06T19:40:00Z'), SYDNEY);
    expect(moon.moonRotationAngle).toBeGreaterThan(270);
    expect(moon.moonRotationAngle).toBeLessThan(310);
  });

  it('gives different tilts in the checked cities at one instant', () => {
    const instant = new Date('2025-06-21T18:00:00Z');
    const angles = [ISTANBUL, MECCA, SINGAPORE, SYDNEY, CAPE_TOWN, SVALBARD, MCMURDO].map(
      (place) => getMoonAppearance(instant, place).moonRotationAngle,
    );
    const unique = new Set(angles.map((angle) => Math.round(angle)));
    expect(unique.size).toBeGreaterThan(4);
  });

  it('does not jump when the rotation crosses a full turn', () => {
    const start = Date.UTC(2025, 0, 6);
    let previous = getMoonAppearance(new Date(start), ISTANBUL).moonRotationAngle;
    for (let step = 1; step <= 24 * 4; step += 1) {
      const next = getMoonAppearance(new Date(start + step * 15 * 60_000), ISTANBUL).moonRotationAngle;
      expect(Math.abs(shortestDelta(previous, next))).toBeLessThan(40);
      previous = next;
    }
  });

  it('uses a conventional diagram when coordinates are missing or unusable', () => {
    const instant = new Date('2025-01-06T15:40:00Z');
    const missing = getMoonAppearance(instant, null);
    expect(missing.geographicOrientation).toBe(false);
    expect(missing.parallacticAngle).toBeNull();
    expect(missing.moonRotationAngle).toBe(90);

    const waning = getMoonAppearance(new Date('2025-01-21T00:00:00Z'), null);
    expect(waning.moonRotationAngle).toBe(270);

    const broken = getMoonAppearance(instant, { latitude: 120, longitude: 10 });
    expect(broken.geographicOrientation).toBe(false);
    expect(broken.aboveHorizon).toBe(true);
    expect(broken.moonAltitude).toBeNull();
  });
});

describe('moon horizon', () => {
  it('is up after dusk and down before midnight on a young crescent', () => {
    const evening = getMoonAppearance(new Date('2025-01-02T16:00:00Z'), ISTANBUL);
    const late = getMoonAppearance(new Date('2025-01-02T20:00:00Z'), ISTANBUL);
    expect(evening.aboveHorizon).toBe(true);
    expect(evening.moonAltitude).toBeCloseTo(12.1, 1);
    expect(late.aboveHorizon).toBe(false);
    expect(late.moonAltitude).toBeCloseTo(-27.7, 1);
  });

  it('stays up through the night around full moon', () => {
    const middle = getMoonAppearance(new Date('2025-01-13T22:00:00Z'), ISTANBUL);
    const beforeDawn = getMoonAppearance(new Date('2025-01-14T02:00:00Z'), ISTANBUL);
    expect(middle.aboveHorizon).toBe(true);
    expect(middle.moonAltitude).toBeCloseTo(74.3, 1);
    expect(beforeDawn.aboveHorizon).toBe(true);
    expect(beforeDawn.moonAltitude).toBeGreaterThan(40);
  });

  it('is down in the evening and up before sunrise on an old crescent', () => {
    const evening = getMoonAppearance(new Date('2025-01-25T16:00:00Z'), ISTANBUL);
    const beforeSunrise = getMoonAppearance(new Date('2025-01-26T04:00:00Z'), ISTANBUL);
    expect(evening.aboveHorizon).toBe(false);
    expect(evening.moonAltitude).toBeCloseTo(-53.1, 1);
    expect(beforeSunrise.aboveHorizon).toBe(true);
    expect(beforeSunrise.moonAltitude).toBeCloseTo(7.1, 1);
  });

  it('follows the observer, and stays visible when coordinates are missing', () => {
    const instant = new Date('2025-01-07T18:00:00Z');
    const istanbul = getMoonAppearance(instant, ISTANBUL);
    const sydney = getMoonAppearance(instant, SYDNEY);
    expect(istanbul.aboveHorizon).toBe(true);
    expect(sydney.aboveHorizon).toBe(false);

    const missing = getMoonAppearance(new Date('2025-01-02T20:00:00Z'), null);
    expect(missing.aboveHorizon).toBe(true);
    expect(missing.moonAltitude).toBeNull();
  });
});

describe('moon disk offset', () => {
  it('matches the illuminated area of the two-circle drawing', () => {
    expect(illuminatedFractionForSeparation(0)).toBe(0);
    expect(illuminatedFractionForSeparation(2)).toBeCloseTo(1, 5);
    for (const fraction of [0.05, 0.25, 0.5, 0.75, 0.95]) {
      const offset = moonDiskShadowOffset(fraction);
      expect(offset).toBeLessThan(0);
      expect(illuminatedFractionForSeparation(-offset)).toBeCloseTo(fraction, 3);
    }
  });

  it('moves the shadow outward as the moon brightens, without a sign flip', () => {
    let previous = 0;
    for (let step = 1; step <= 20; step += 1) {
      const offset = moonDiskShadowOffset(step / 20);
      expect(offset).toBeLessThanOrEqual(previous);
      previous = offset;
    }
  });
});
