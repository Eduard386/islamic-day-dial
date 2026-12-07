import { moonDiskShadowOffset, type IslamicPhaseId, type SunriseToDhuhrSubPeriod } from '@islamic-day-dial/core';
import { moonTrailBesideSun, showsMoonBesideSun, type CurrentMarkerState } from '../lib/current-marker';

type Props = {
  x: number;
  y: number;
  r: number;
  size: number;
  state: CurrentMarkerState;
  currentPhase: IslamicPhaseId;
  /** Угол маркера (0–360). Для roll-out/roll-in у границ Sunrise и Maghrib */
  progressAngle: number;
  sunriseAngleDeg: number;
  maghribAngleDeg: number;
  /** Центр циферблата — чтобы срез маски шёл по radial (риска Sunrise/Maghrib) */
  centerX: number;
  centerY: number;
  /** Точка границы на кольце — отрез по уровню риски */
  sunriseBoundary?: { x: number; y: number } | null;
  maghribBoundary?: { x: number; y: number } | null;
  /** true = сектор "Sunrise" (первые 20 мин): солнце оранжевое */
  isInSunriseSubPeriod?: boolean;
  /** true = сектор "Midday" (последние 5 мин до Dhuhr): более тёмное яркое солнце */
  isInMiddaySubPeriod?: boolean;
  /** Уникальный ID для defs при двух кольцах (maghrib/midday) — иначе mask берётся от другого кольца */
  instanceId?: string;
};

/** Зона перехода в градусах (маска, reveal) */
const ROLL_ZONE_DEG = 10;
/** Красное солнце: когда визуально касается/пересекает Maghrib (последние N градусов) */
const RED_SUN_ZONE_DEG = 8;
/** Минимальная видимая доля — чтобы маркер не исчезал полностью на границе */
const MIN_REVEAL = 0.12;

/** Absolutely black — blends with night segments; only moon visible Maghrib→Fajr */
const DISK_FILL = '#000000';
const DISK_STROKE = '#000000';
const MOON_FILL = '#e8dcc8';
/** Lunar: bluish-yellowish, muted, full-moon glow — Maghrib, Isha, Last Third (чуть ярче и желтее) */
const MOON_LUNAR_FILL = '#E2D9C8';
const MOON_INNER_R = 0.82; /** Moon circles radius as fraction of disk r */

/** Солнце: glow — здесь настраивать силу и охват свечения */
const SUN_GLOW = {
  stdDeviation: 20,
  stdDeviation2: 10,
  filterSize: 820,
};

/** Оранжевое/красное солнце: усиленный ореол */
const SUN_GLOW_SPECIAL = {
  stdDeviation: 22,
  filterSize: 750,
  peakOpacity: 1.7,
};

/** Наружный glow как у last third: толстый stroke + blur */
const SUN_OUTER_GLOW = {
  strokeWidth: 24,
  blur: 8,
  orange: 'rgba(255, 111, 0, 0.85)',
  red: 'rgba(198, 40, 40, 0.9)',
  midday: 'rgba(245, 176, 36, 0.9)',
};

/** Лёгкий glow для обычного жёлтого солнца */
const SUN_OUTER_GLOW_NORMAL = {
  strokeWidth: 22,
  blur: 8,
  yellow: 'rgba(255, 220, 100, 0.55)',
};

/** Лёгкий glow для луны (чуть меньше чем у солнца) */
const MOON_OUTER_GLOW = {
  strokeWidth: 22,
  blur: 8,
  lunar: 'rgba(255, 255, 255, 0.275)',
};

/** = JUMU_GLOW (IslamicRing) — неон солнца идентичен дню джума */
const SUN_NEON = {
  pulseDuration: 3,
  baseBlur: 3,
  peakBlur: 5,
  baseOpacity: 0.35,
  peakOpacity: 1.4,
  baseStrokeExtra: 6,
  peakStrokeExtra: 7,
};

/** Sectors where only moon is visible, ring background shows through */
const MOON_ONLY_PHASES = new Set<IslamicPhaseId>([
  'maghrib_to_isha',
  'isha_to_last_third',
  'midnight_to_last_third',
  'last_third_to_fajr',
  'fajr_to_sunrise',
]);

/** Sunrise, Duha, Midday, Dhuhr, Asr — яркое солнце с пульсирующей волной */
const SUN_PHASES = new Set<IslamicPhaseId>([
  'sunrise_to_dhuhr',
  'dhuhr_to_asr',
  'asr_to_maghrib',
]);

/**
 * Маркер = солнце: вылазит в начале Sunrise, залазит в конце Asr (Maghrib).
 * reveal, boundaryAngle, isRollIn (направление градиента).
 *
 * ⚠️ ASR (roll-in, isRollIn=true): НЕ МЕНЯТЬ. Отрез по уровню риски (maghribBoundary),
 * исчезает часть за риской. GradStops: white 0..reveal. Сдвиг градиента через bound.
 */
function getBlackDiskReveal(
  progressAngle: number,
  sunriseAngleDeg: number,
  maghribAngleDeg: number,
  isMoonOnlySector: boolean,
): { reveal: number; boundaryAngle: number; isRollIn: boolean; isInRedZone: boolean } {
  const norm = (a: number) => ((a % 360) + 360) % 360;
  const pa = norm(progressAngle);
  const sun = norm(sunriseAngleDeg);
  const mag = norm(maghribAngleDeg);

  /* В Fajr — только луна, без чёрного фона. Солнце появляется только в sunrise_to_dhuhr */
  if (isMoonOnlySector) {
    return { reveal: 0, boundaryAngle: 0, isRollIn: false, isInRedZone: false };
  }

  const rollOutEndRaw = sun + ROLL_ZONE_DEG;
  if (rollOutEndRaw <= 360) {
    if (pa >= sun && pa <= rollOutEndRaw) {
      const raw = (pa - sun) / ROLL_ZONE_DEG;
      return { reveal: Math.max(MIN_REVEAL, Math.min(1, raw)), boundaryAngle: sun, isRollIn: false, isInRedZone: false };
    }
  } else {
    if (pa >= sun) {
      const raw = (pa - sun) / ROLL_ZONE_DEG;
      return { reveal: Math.max(MIN_REVEAL, Math.min(1, raw)), boundaryAngle: sun, isRollIn: false, isInRedZone: false };
    }
    if (pa <= rollOutEndRaw - 360) {
      const raw = (pa + 360 - sun) / ROLL_ZONE_DEG;
      return { reveal: Math.max(MIN_REVEAL, Math.min(1, raw)), boundaryAngle: sun, isRollIn: false, isInRedZone: false };
    }
  }
  const rollInStart = norm(mag - ROLL_ZONE_DEG);
  const distToMag = norm(mag - pa);
  const inRedZone = distToMag <= RED_SUN_ZONE_DEG;
  if (rollInStart > mag && pa >= rollInStart) {
    const raw = (360 - pa) / ROLL_ZONE_DEG;
    return { reveal: Math.max(MIN_REVEAL, Math.min(1, raw)), boundaryAngle: mag, isRollIn: true, isInRedZone: inRedZone };
  }
  if (rollInStart <= mag && pa >= rollInStart && pa <= mag) {
    const raw = (mag - pa) / ROLL_ZONE_DEG;
    return { reveal: Math.max(MIN_REVEAL, Math.min(1, raw)), boundaryAngle: mag, isRollIn: true, isInRedZone: inRedZone };
  }
  return { reveal: 1, boundaryAngle: 0, isRollIn: false, isInRedZone: false };
}


const idSuffix = (id?: string) => (id ? `-${id}` : '');

export function CurrentMarker({ x, y, r, size, state, currentPhase, progressAngle, sunriseAngleDeg, maghribAngleDeg, centerX, centerY, sunriseBoundary, maghribBoundary, isInSunriseSubPeriod, isInMiddaySubPeriod, instanceId }: Props) {
  const { isNight, moon } = state;
  const suffix = idSuffix(instanceId);
  const innerR = r * MOON_INNER_R;
  const isMoonOnlySector = MOON_ONLY_PHASES.has(currentPhase);
  const crescentMaskId = `crescent-mask${suffix}`;
  const moonFullyLit = (moon?.moonIllumination ?? 0) >= 0.997;
  // Screen-up is the local zenith. The bright limb turns toward the sun from
  // that vertical. The marker's place on the ring does not rotate the disk.
  const moonDrawAngle = moon ? moon.moonRotationAngle - 90 : 0;
  const moonShadow = moon ? moonDiskShadowOffset(moon.moonIllumination) : 0;
  const { reveal, boundaryAngle, isRollIn, isInRedZone } = getBlackDiskReveal(progressAngle, sunriseAngleDeg, maghribAngleDeg, isMoonOnlySector);

  const isBrightSun = reveal > 0 && SUN_PHASES.has(currentPhase);
  // Night: on the time marker while the center is above the horizon.
  // Without coordinates it stays up all night. By day it joins the sun only
  // in the morning and the evening, and only with a known horizon.
  const showNightMoon = Boolean(isNight && moon?.aboveHorizon);
  const sunriseSubPeriod: SunriseToDhuhrSubPeriod | null =
    currentPhase !== 'sunrise_to_dhuhr'
      ? null
      : isInMiddaySubPeriod
        ? 'midday'
        : isInSunriseSubPeriod
          ? 'sunrise'
          : 'duha';
  const showDayMoon = Boolean(
    isBrightSun &&
      showsMoonBesideSun(currentPhase, sunriseSubPeriod) &&
      moon?.geographicOrientation &&
      moon.aboveHorizon,
  );
  // Trail the sun along the ring, then glide onto the time marker as Maghrib begins.
  const outwardX = x - centerX;
  const outwardY = y - centerY;
  const radial = Math.hypot(outwardX, outwardY) || 1;
  const dayTrail = moonTrailBesideSun(progressAngle, sunriseAngleDeg, maghribAngleDeg, ROLL_ZONE_DEG);
  const dayShift = r * 2.05 * dayTrail;
  const dayMoonX = (outwardY / radial) * dayShift;
  const dayMoonY = (-outwardX / radial) * dayShift;
  const useOrange = isBrightSun && !isRollIn && !!isInSunriseSubPeriod;
  const useRed = isBrightSun && isInRedZone;
  const useMidday = isBrightSun && currentPhase === 'sunrise_to_dhuhr' && !isRollIn && !useOrange && !!isInMiddaySubPeriod;

  const diskClipContents = (
    <>
      {/* Base disk: пред-roll-out, roll-out, roll-in — солнце с самого начала Sunrise */}
      {reveal > 0 &&
        (() => {
            const isBrightSun = SUN_PHASES.has(currentPhase);
            if (reveal >= 1) {
              const useOrange = isBrightSun && !!isInSunriseSubPeriod;
              const useMidday = isBrightSun && currentPhase === 'sunrise_to_dhuhr' && !useOrange && !!isInMiddaySubPeriod;
              const useRed = false; // full disk: no red zone
              const diskFill = isBrightSun ? (useOrange ? `url(#sun-fill-sunrise${suffix})` : useMidday ? `url(#sun-fill-midday${suffix})` : `url(#sun-fill${suffix})`) : DISK_FILL;
              const diskStroke = isBrightSun ? (useOrange ? '#ff6f00' : useMidday ? '#d4a017' : '#ffa000') : DISK_STROKE;
              const diskFilter = isBrightSun
                ? (useOrange ? `url(#sun-effect-sunrise${suffix})` : useMidday ? `url(#sun-effect-midday${suffix})` : useRed ? `url(#sun-effect-maghrib${suffix})` : `url(#sun-glow${suffix})`)
                : undefined;
              const gradId = useOrange ? 'grad-sunrise-neon' : useMidday ? 'grad-midday-neon' : useRed ? 'grad-maghrib-neon' : `grad-${currentPhase}${suffix}`;
              const peakOpacity = useOrange || useRed || useMidday ? SUN_GLOW_SPECIAL.peakOpacity : SUN_NEON.peakOpacity;
              return (
                <>
                  {isBrightSun && (() => {
                    const ringStroke = size * 0.081;
                    const wBase = ringStroke + SUN_NEON.baseStrokeExtra;
                    const wPeak = ringStroke + SUN_NEON.peakStrokeExtra;
                    return (
                      <g
                        className="last-third-glow-pulse"
                        style={{
                          ['--last-third-glow-pulse-duration' as string]: `${SUN_NEON.pulseDuration}s`,
                          ['--last-third-glow-peak-opacity' as string]: String(peakOpacity),
                        }}
                      >
                        <g filter={`url(#glow-jumu-base${suffix})`} opacity={SUN_NEON.baseOpacity} className="last-third-glow-base">
                          <circle r={r} fill="none" stroke={`url(#${gradId})`} strokeWidth={wBase} />
                        </g>
                        <g filter={`url(#glow-jumu-peak${suffix})`} className="last-third-glow-peak">
                          <circle r={r} fill="none" stroke={`url(#${gradId})`} strokeWidth={wPeak} />
                        </g>
                      </g>
                    );
                  })()}
                  <circle r={r} fill={diskFill} stroke={diskStroke} strokeWidth={isBrightSun ? 0.5 : 1} filter={diskFilter} />
                </>
              );
            }
            const degToRad = (d: number) => ((d - 90) * Math.PI) / 180;
            /* Градиент по boundaryAngle — отрез по уровню риски. Asr: без flip. Sunrise: поменять видимый/невидимый */
            const tangentDeg = boundaryAngle + 90;
            const tanX = Math.cos(degToRad(tangentDeg));
            const tanY = Math.sin(degToRad(tangentDeg));
            const k = r * 2;
            const maskId = `black-disk-mask-${reveal.toFixed(2)}${suffix}`;
            const gradStops = isRollIn
              ? /* ASR: не менять — откус по риске, скрывается часть за Maghrib */
                [
                  <stop key="0" offset={0} stopColor="white" />,
                  <stop key="1" offset={reveal} stopColor="white" />,
                  <stop key="2" offset={reveal} stopColor="black" />,
                  <stop key="3" offset={1} stopColor="black" />,
                ]
              : /* SUNRISE roll-out: НЕ МЕНЯТЬ — откус по риске, видна часть за ней */
                [
                  <stop key="0" offset={0} stopColor="black" />,
                  <stop key="1" offset={1 - reveal} stopColor="black" />,
                  <stop key="2" offset={1 - reveal} stopColor="white" />,
                  <stop key="3" offset={1} stopColor="white" />,
                ];
            /* SUNRISE roll-out: НЕ МЕНЯТЬ. Срез через центр циферблата (локальные coord маркера).
             * Видна только та часть маркера, которая визуально пересекла риску Sunrise по часовой. */
            const bound = isRollIn ? maghribBoundary : null;
            const lenSq = tanX * tanX + tanY * tanY;
            const shift = lenSq > 0.001
              ? isRollIn && bound
                ? (tanX * (bound.x - x) + tanY * (bound.y - y) - k * (2 * reveal - 1)) / lenSq
                : (tanX * (centerX - x) + tanY * (centerY - y)) / lenSq - k * (1 - 2 * reveal)
              : 0;
            const dx = shift * tanX;
            const dy = shift * tanY;
            const useRed = isBrightSun && isInRedZone;
            const useOrange = isBrightSun && !isRollIn && !!isInSunriseSubPeriod;
            const useMidday = isBrightSun && currentPhase === 'sunrise_to_dhuhr' && !isRollIn && !useOrange && !!isInMiddaySubPeriod;
            const diskFill = isBrightSun
              ? (useRed ? `url(#sun-fill-maghrib${suffix})` : useOrange ? `url(#sun-fill-sunrise${suffix})` : useMidday ? `url(#sun-fill-midday${suffix})` : `url(#sun-fill${suffix})`)
              : DISK_FILL;
            const diskStroke = isBrightSun ? (useRed ? '#c62828' : useOrange ? '#ff6f00' : useMidday ? '#d4a017' : '#ffa000') : DISK_STROKE;
            const diskFilter = isBrightSun
              ? (useOrange ? `url(#sun-effect-sunrise${suffix})` : useMidday ? `url(#sun-effect-midday${suffix})` : useRed ? `url(#sun-effect-maghrib${suffix})` : `url(#sun-glow${suffix})`)
              : undefined;
            const gradId = useOrange ? 'grad-sunrise-neon' : useMidday ? 'grad-midday-neon' : useRed ? 'grad-maghrib-neon' : `grad-${currentPhase}${suffix}`;
            const peakOpacity = useOrange || useRed || useMidday ? SUN_GLOW_SPECIAL.peakOpacity : SUN_NEON.peakOpacity;
            return (
              <>
                <defs>
                  <mask id={maskId} maskContentUnits="userSpaceOnUse">
                    <linearGradient
                      id={`${maskId}-grad`}
                      x1={-tanX * k + dx}
                      y1={-tanY * k + dy}
                      x2={tanX * k + dx}
                      y2={tanY * k + dy}
                      gradientUnits="userSpaceOnUse"
                    >
                      {gradStops}
                    </linearGradient>
                    <rect x={-k} y={-k} width={k * 2} height={k * 2} fill={`url(#${maskId}-grad)`} />
                  </mask>
                </defs>
                {isBrightSun && (() => {
                  const ringStroke = size * 0.081;
                  const wBase = ringStroke + SUN_NEON.baseStrokeExtra;
                  const wPeak = ringStroke + SUN_NEON.peakStrokeExtra;
                  return (
                    <g
                      className="last-third-glow-pulse"
                      style={{
                        ['--last-third-glow-pulse-duration' as string]: `${SUN_NEON.pulseDuration}s`,
                        ['--last-third-glow-peak-opacity' as string]: String(peakOpacity),
                      }}
                    >
                      <g filter={`url(#glow-jumu-base${suffix})`} opacity={SUN_NEON.baseOpacity} className="last-third-glow-base">
                        <circle r={r} fill="none" stroke={`url(#${gradId})`} strokeWidth={wBase} mask={`url(#${maskId})`} />
                      </g>
                      <g filter={`url(#glow-jumu-peak${suffix})`} className="last-third-glow-peak">
                        <circle r={r} fill="none" stroke={`url(#${gradId})`} strokeWidth={wPeak} mask={`url(#${maskId})`} />
                      </g>
                    </g>
                  );
                })()}
                <circle r={r} fill={diskFill} stroke={diskStroke} strokeWidth={isBrightSun ? 0.5 : 1} mask={`url(#${maskId})`} filter={diskFilter} />
              </>
            );
          })()}
        {showNightMoon && moon && (
          <g transform={`rotate(${moonDrawAngle})`}>
            {isMoonOnlySector ? (
              moonFullyLit ? (
                <>
                  <circle r={innerR} fill={MOON_LUNAR_FILL} filter={`url(#moon-lunar-glow${suffix})`} opacity={0.95} />
                  <circle r={innerR} fill={MOON_LUNAR_FILL} />
                </>
              ) : (
                <>
                  <circle r={innerR} fill={MOON_LUNAR_FILL} filter={`url(#moon-lunar-glow${suffix})`} opacity={0.95} mask={`url(#${crescentMaskId})`} />
                  <circle r={innerR} fill={MOON_LUNAR_FILL} mask={`url(#${crescentMaskId})`} />
                </>
              )
            ) : (
              <>
                <circle r={innerR} fill={MOON_FILL} filter={`url(#moon-glow${suffix})`} opacity={1} />
                <circle r={innerR} fill={MOON_FILL} />
                {!moonFullyLit && (
                  <circle
                    r={innerR}
                    cx={moonShadow * innerR}
                    cy={0}
                    fill={DISK_FILL}
                  />
                )}
              </>
            )}
          </g>
        )}
    </>
  );

  return (
    <g transform={`translate(${x}, ${y})`}>
      {showNightMoon && isMoonOnlySector && moon && !moonFullyLit && (
        <defs>
          <mask id={crescentMaskId}>
            <circle r={innerR} fill="white" />
            <circle r={innerR} cx={moonShadow * innerR} cy={0} fill="black" />
          </mask>
        </defs>
      )}
      {isBrightSun ? (
        <>
          {/* Roll mask + disk: no spin — cut stays aligned with Sunrise/Maghrib ticks */}
          <g clipPath={`url(#marker-disk-clip${suffix})`}>{diskClipContents}</g>
          <g>
            <animateTransform
              attributeName="transform"
              type="rotate"
              from="0 0 0"
              to="360 0 0"
              dur="10s"
              repeatCount="indefinite"
            />
            <g className="sun-alive-sun-mark">
              <circle r={r * 1.58} fill={`url(#sun-corona${suffix})`} className="sun-alive-corona" />
              {(useOrange || useRed || useMidday) && (
                <g
                  className="sun-alive-halo"
                  filter={`url(#sun-outer-glow-${useOrange ? 'orange' : useRed ? 'red' : 'midday'}${suffix})`}
                >
                  <circle
                    r={r}
                    fill="none"
                    stroke={useOrange ? SUN_OUTER_GLOW.orange : useRed ? SUN_OUTER_GLOW.red : SUN_OUTER_GLOW.midday}
                    strokeWidth={SUN_OUTER_GLOW.strokeWidth}
                  />
                </g>
              )}
              {!useOrange && !useRed && !useMidday && (
                <g className="sun-alive-halo" filter={`url(#sun-outer-glow-normal${suffix})`}>
                  <circle
                    r={r}
                    fill="none"
                    stroke={SUN_OUTER_GLOW_NORMAL.yellow}
                    strokeWidth={SUN_OUTER_GLOW_NORMAL.strokeWidth}
                  />
                </g>
              )}
            </g>
          </g>
        </>
      ) : (
        <g clipPath={`url(#marker-disk-clip${suffix})`}>{diskClipContents}</g>
      )}
      {showDayMoon && moon && (
        <g transform={`translate(${dayMoonX}, ${dayMoonY})`}>
          <defs>
            <mask id={`${crescentMaskId}-day`}>
              <circle r={innerR} fill="white" />
              {!moonFullyLit && (
                <circle
                  r={innerR}
                  cx={moonShadow * innerR}
                  cy={0}
                  fill="black"
                  transform={`rotate(${moonDrawAngle})`}
                />
              )}
            </mask>
          </defs>
          <circle r={innerR} fill={MOON_LUNAR_FILL} opacity={0.5 * dayTrail} />
          <circle r={innerR} fill={MOON_LUNAR_FILL} mask={`url(#${crescentMaskId}-day)`} />
        </g>
      )}
    </g>
  );
}

/** ClipPath and glow filters for marker */
export function CurrentMarkerDefs({ r, instanceId }: { r: number; instanceId?: string }) {
  const suffix = idSuffix(instanceId);
  return (
    <>
      <filter id={`moon-glow${suffix}`} x="-80%" y="-80%" width="260%" height="260%">
        <feGaussianBlur in="SourceGraphic" stdDeviation="2.5" result="blur" />
        <feMerge>
          <feMergeNode in="blur" />
        </feMerge>
      </filter>
      <filter id={`moon-lunar-glow${suffix}`} x="-100%" y="-100%" width="300%" height="300%">
        <feGaussianBlur in="SourceGraphic" stdDeviation="3.5" result="blur" />
        <feMerge>
          <feMergeNode in="blur" />
          <feMergeNode in="SourceGraphic" />
        </feMerge>
      </filter>
      <filter
        id={`moon-outer-glow${suffix}`}
        filterUnits="userSpaceOnUse"
        x={-r * 3}
        y={-r * 3}
        width={r * 6}
        height={r * 6}
      >
        <feGaussianBlur in="SourceGraphic" stdDeviation={MOON_OUTER_GLOW.blur} result="blur" />
        <feMerge>
          <feMergeNode in="blur" />
        </feMerge>
      </filter>
      <filter
        id={`sun-glow${suffix}`}
        x={`-${(SUN_GLOW.filterSize - 100) / 2}%`}
        y={`-${(SUN_GLOW.filterSize - 100) / 2}%`}
        width={`${SUN_GLOW.filterSize}%`}
        height={`${SUN_GLOW.filterSize}%`}
      >
        <feGaussianBlur in="SourceGraphic" stdDeviation={SUN_GLOW.stdDeviation} result="blur1" />
        <feGaussianBlur in="blur1" stdDeviation={SUN_GLOW.stdDeviation2} result="blur2" />
        <feMerge>
          <feMergeNode in="blur2" />
          <feMergeNode in="SourceGraphic" />
        </feMerge>
      </filter>
      {/* Orange sun: glow + colored drop shadow */}
      <filter
        id={`sun-effect-sunrise${suffix}`}
        x="-40%"
        y="-40%"
        width="180%"
        height="180%"
      >
        <feOffset in="SourceGraphic" dx="4" dy="4" result="offset" />
        <feGaussianBlur in="offset" stdDeviation="8" result="shadowBlur" />
        <feFlood floodColor="#ff6f00" floodOpacity="0.45" result="shadowColor" />
        <feComposite in="shadowBlur" in2="shadowColor" operator="in" result="shadow" />
        <feGaussianBlur in="SourceGraphic" stdDeviation={SUN_GLOW_SPECIAL.stdDeviation} result="glow" />
        <feMerge>
          <feMergeNode in="shadow" />
          <feMergeNode in="glow" />
          <feMergeNode in="SourceGraphic" />
        </feMerge>
      </filter>
      {/* Red sun: glow + colored drop shadow */}
      <filter
        id={`sun-effect-maghrib${suffix}`}
        x="-40%"
        y="-40%"
        width="180%"
        height="180%"
      >
        <feOffset in="SourceGraphic" dx="4" dy="4" result="offset" />
        <feGaussianBlur in="offset" stdDeviation="8" result="shadowBlur" />
        <feFlood floodColor="#c62828" floodOpacity="0.45" result="shadowColor" />
        <feComposite in="shadowBlur" in2="shadowColor" operator="in" result="shadow" />
        <feGaussianBlur in="SourceGraphic" stdDeviation={SUN_GLOW_SPECIAL.stdDeviation} result="glow" />
        <feMerge>
          <feMergeNode in="shadow" />
          <feMergeNode in="glow" />
          <feMergeNode in="SourceGraphic" />
        </feMerge>
      </filter>
      {/* Midday: darker golden sun + stronger bright glow */}
      <filter
        id={`sun-effect-midday${suffix}`}
        x="-40%"
        y="-40%"
        width="180%"
        height="180%"
      >
        <feOffset in="SourceGraphic" dx="4" dy="4" result="offset" />
        <feGaussianBlur in="offset" stdDeviation="8" result="shadowBlur" />
        <feFlood floodColor="#d4a017" floodOpacity="0.45" result="shadowColor" />
        <feComposite in="shadowBlur" in2="shadowColor" operator="in" result="shadow" />
        <feGaussianBlur in="SourceGraphic" stdDeviation={SUN_GLOW_SPECIAL.stdDeviation} result="glow" />
        <feMerge>
          <feMergeNode in="shadow" />
          <feMergeNode in="glow" />
          <feMergeNode in="SourceGraphic" />
        </feMerge>
      </filter>
      <radialGradient id={`sun-corona${suffix}`} cx="0.42" cy="0.4" r="0.62">
        <stop offset="0%" stopColor="#ffffff" stopOpacity="0.95" />
        <stop offset="28%" stopColor="#fff8e1" stopOpacity="0.5" />
        <stop offset="55%" stopColor="#ffb74d" stopOpacity="0.28" />
        <stop offset="100%" stopColor="#ff6f00" stopOpacity="0" />
      </radialGradient>
      <radialGradient id={`sun-fill${suffix}`} cx="0.46" cy="0.42" r="0.52">
        <stop offset="0" stopColor="#ffffff" />
        <stop offset="0.12" stopColor="#fffef5" />
        <stop offset="0.32" stopColor="#fff59d" />
        <stop offset="0.58" stopColor="#ffca28" />
        <stop offset="0.82" stopColor="#ffb300" />
        <stop offset="1" stopColor="#ff8f00" />
      </radialGradient>
      {/* Sunrise: насыщенный оранжевый */}
      <radialGradient id={`sun-fill-sunrise${suffix}`} cx="0.5" cy="0.5" r="0.5">
        <stop offset="0" stopColor="#ffffff" />
        <stop offset="0.15" stopColor="#ffeed9" />
        <stop offset="0.45" stopColor="#ffb74d" />
        <stop offset="1" stopColor="#ff6f00" />
      </radialGradient>
      {/* Maghrib: насыщенный красный */}
      <radialGradient id={`sun-fill-maghrib${suffix}`} cx="0.5" cy="0.5" r="0.5">
        <stop offset="0" stopColor="#ffffff" />
        <stop offset="0.15" stopColor="#ffd5d5" />
        <stop offset="0.45" stopColor="#ff6b6b" />
        <stop offset="1" stopColor="#c62828" />
      </radialGradient>
      {/* Midday: darker gold core with stronger brightness */}
      <radialGradient id={`sun-fill-midday${suffix}`} cx="0.5" cy="0.5" r="0.5">
        <stop offset="0" stopColor="#ffffff" />
        <stop offset="0.15" stopColor="#fff4d6" />
        <stop offset="0.45" stopColor="#ffd54f" />
        <stop offset="1" stopColor="#d4a017" />
      </radialGradient>
      {/* Наружный glow (как last third): толстый stroke + blur */}
      <filter
        id={`sun-outer-glow-orange${suffix}`}
        x="-150%"
        y="-150%"
        width="400%"
        height="400%"
      >
        <feGaussianBlur in="SourceGraphic" stdDeviation={SUN_OUTER_GLOW.blur} result="blur" />
        <feMerge>
          <feMergeNode in="blur" />
        </feMerge>
      </filter>
      <filter
        id={`sun-outer-glow-red${suffix}`}
        x="-150%"
        y="-150%"
        width="400%"
        height="400%"
      >
        <feGaussianBlur in="SourceGraphic" stdDeviation={SUN_OUTER_GLOW.blur} result="blur" />
        <feMerge>
          <feMergeNode in="blur" />
        </feMerge>
      </filter>
      <filter
        id={`sun-outer-glow-midday${suffix}`}
        x="-150%"
        y="-150%"
        width="400%"
        height="400%"
      >
        <feGaussianBlur in="SourceGraphic" stdDeviation={SUN_OUTER_GLOW.blur} result="blur" />
        <feMerge>
          <feMergeNode in="blur" />
        </feMerge>
      </filter>
      <filter
        id={`sun-outer-glow-normal${suffix}`}
        x="-120%"
        y="-120%"
        width="340%"
        height="340%"
      >
        <feGaussianBlur in="SourceGraphic" stdDeviation={SUN_OUTER_GLOW_NORMAL.blur} result="blur" />
        <feMerge>
          <feMergeNode in="blur" />
        </feMerge>
      </filter>
      <clipPath id={`marker-disk-clip${suffix}`} clipPathUnits="objectBoundingBox">
        <circle cx="0.5" cy="0.5" r="0.5" />
      </clipPath>
    </>
  );
}
