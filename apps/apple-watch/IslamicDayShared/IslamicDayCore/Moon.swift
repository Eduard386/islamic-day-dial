import Foundation

/// Geocentric moon phase and the bright limb's direction on the local sky.
/// Mirrors `packages/core/src/moon.ts`. The Hijri date is not an input.
struct MoonAppearance {
    /// 0 at new moon, 0.25 at first quarter, 0.5 at full, 0.75 at last quarter.
    let moonPhase: Double
    /// Illuminated fraction of the apparent disk, 0–1.
    let moonIllumination: Double
    let isWaxing: Bool
    /// Degrees east of celestial north, in (-180, 180].
    let brightLimbAngle: Double
    /// Degrees. Nil when no geographic location was supplied.
    let parallacticAngle: Double?
    /// Clockwise degrees from the local zenith to the midpoint of the bright limb.
    let moonRotationAngle: Double
    /// False when the rotation is the conventional diagram rather than the local sky.
    let geographicOrientation: Bool
    /// Degrees of the moon's center above the geometric horizon. Nil without a usable location.
    let moonAltitude: Double?
    /// True when the center is above the horizon. True without a location, so the night glyph stays.
    let aboveHorizon: Bool
}

private let moonDegrees = Double.pi / 180
private let moonObliquity = 23.4397 * moonDegrees
private let moonSunKm = 149_597_870.7

private func moonClamp(_ value: Double, _ minValue: Double, _ maxValue: Double) -> Double {
    min(maxValue, max(minValue, value))
}

private func moonWrap360(_ degrees: Double) -> Double {
    let x = degrees.truncatingRemainder(dividingBy: 360)
    return x < 0 ? x + 360 : x
}

private func moonWrap180(_ degrees: Double) -> Double {
    let x = moonWrap360(degrees)
    return x > 180 ? x - 360 : x
}

private func moonDaysSinceJ2000(_ date: Date) -> Double {
    date.timeIntervalSince1970 / 86_400 - 10_957.5
}

private func moonJulianDay(_ date: Date) -> Double {
    date.timeIntervalSince1970 / 86_400 + 2_440_587.5
}

private func moonSunEcliptic(_ days: Double) -> (lon: Double, distKm: Double) {
    let anomaly = (357.5291 + 0.98560028 * days) * moonDegrees
    let center =
        (1.9148 * sin(anomaly) + 0.02 * sin(2 * anomaly) + 0.0003 * sin(3 * anomaly)) * moonDegrees
    let lon = anomaly + center + 102.9372 * moonDegrees + Double.pi
    let distKm = (1.00014 - 0.01671 * cos(anomaly) - 0.00014 * cos(2 * anomaly)) * moonSunKm
    return (lon, distKm)
}

private func moonEcliptic(_ days: Double) -> (lon: Double, lat: Double, distKm: Double) {
    let meanLon = (218.316 + 13.176396 * days) * moonDegrees
    let anomaly = (134.963 + 13.064993 * days) * moonDegrees
    let latitudeArg = (93.272 + 13.22935 * days) * moonDegrees
    return (
        meanLon + 6.289 * moonDegrees * sin(anomaly),
        5.128 * moonDegrees * sin(latitudeArg),
        385001 - 20905 * cos(anomaly)
    )
}

private func moonGeometricAltitudeRadians(_ hourAngle: Double, _ latitude: Double, _ declination: Double) -> Double {
    let sine = moonClamp(
        sin(latitude) * sin(declination) +
            cos(latitude) * cos(declination) * cos(hourAngle),
        -1,
        1
    )
    return asin(sine)
}

private func moonEquatorial(_ lon: Double, _ lat: Double) -> (ra: Double, dec: Double) {
    (
        atan2(
            sin(lon) * cos(moonObliquity) - tan(lat) * sin(moonObliquity),
            cos(lon)
        ),
        asin(
            sin(lat) * cos(moonObliquity) + cos(lat) * sin(moonObliquity) * sin(lon)
        )
    )
}

private func moonGreenwichSiderealDegrees(_ jd: Double) -> Double {
    let days = jd - 2_451_545.0
    let centuries = days / 36525
    return moonWrap360(
        280.46061837 +
            360.98564736629 * days +
            0.000387933 * centuries * centuries -
            (centuries * centuries * centuries) / 38_710_000
    )
}

private func moonHasUsableLocation(_ location: Location?) -> Bool {
    guard let location else { return false }
    return location.latitude >= -90 && location.latitude <= 90
        && location.longitude >= -180 && location.longitude <= 180
}

func illuminatedFractionForSeparation(_ distanceInRadii: Double) -> Double {
    let distance = moonClamp(distanceInRadii, 0, 2)
    if distance == 0 { return 0 }
    if distance >= 2 { return 1 }
    let intersection =
        2 * acos(distance / 2) - (distance / 2) * sqrt(max(0, 4 - distance * distance))
    return 1 - intersection / Double.pi
}

/// Negative: before rotation, the bright limb points to the right.
func moonDiskShadowOffset(_ illumination: Double) -> Double {
    let target = moonClamp(illumination, 0, 1)
    if target <= 0 { return 0 }
    if target >= 1 { return -2 }
    var low = 0.0
    var high = 2.0
    for _ in 0..<48 {
        let mid = (low + high) / 2
        if illuminatedFractionForSeparation(mid) < target {
            low = mid
        } else {
            high = mid
        }
    }
    return -((low + high) / 2)
}

func getMoonAppearance(date: Date, location: Location?) -> MoonAppearance {
    let days = moonDaysSinceJ2000(date)
    let sun = moonSunEcliptic(days)
    let moon = moonEcliptic(days)
    let sunEq = moonEquatorial(sun.lon, 0)
    let moonEq = moonEquatorial(moon.lon, moon.lat)

    let elongation = moonWrap360((moon.lon - sun.lon) / moonDegrees)
    let isWaxing = elongation < 180
    let moonPhase = elongation / 360

    let cosElongation = moonClamp(
        sin(sunEq.dec) * sin(moonEq.dec) +
            cos(sunEq.dec) * cos(moonEq.dec) * cos(sunEq.ra - moonEq.ra),
        -1,
        1
    )
    let geocentricElongation = acos(cosElongation)
    let phaseAngle = atan2(
        sun.distKm * sin(geocentricElongation),
        moon.distKm - sun.distKm * cos(geocentricElongation)
    )
    let moonIllumination = moonClamp((1 + cos(phaseAngle)) / 2, 0, 1)

    let brightLimb = atan2(
        cos(sunEq.dec) * sin(sunEq.ra - moonEq.ra),
        sin(sunEq.dec) * cos(moonEq.dec) -
            cos(sunEq.dec) * sin(moonEq.dec) * cos(sunEq.ra - moonEq.ra)
    )
    let brightLimbAngle = moonWrap180(brightLimb / moonDegrees)

    guard moonHasUsableLocation(location), let location else {
        return MoonAppearance(
            moonPhase: moonPhase,
            moonIllumination: moonIllumination,
            isWaxing: isWaxing,
            brightLimbAngle: brightLimbAngle,
            parallacticAngle: nil,
            moonRotationAngle: isWaxing ? 90 : 270,
            geographicOrientation: false,
            moonAltitude: nil,
            aboveHorizon: true
        )
    }

    let raDegrees = moonWrap360(moonEq.ra / moonDegrees)
    let sidereal = moonWrap360(moonGreenwichSiderealDegrees(moonJulianDay(date)) + location.longitude)
    let hourAngle = moonWrap180(sidereal - raDegrees) * moonDegrees
    let latitude = moonClamp(location.latitude, -89.9, 89.9) * moonDegrees
    let parallactic = atan2(
        sin(hourAngle),
        tan(latitude) * cos(moonEq.dec) - sin(moonEq.dec) * cos(hourAngle)
    )
    let moonAltitude = moonGeometricAltitudeRadians(hourAngle, latitude, moonEq.dec) / moonDegrees

    return MoonAppearance(
        moonPhase: moonPhase,
        moonIllumination: moonIllumination,
        isWaxing: isWaxing,
        brightLimbAngle: brightLimbAngle,
        parallacticAngle: moonWrap180(parallactic / moonDegrees),
        moonRotationAngle: moonWrap360((parallactic - brightLimb) / moonDegrees),
        geographicOrientation: true,
        moonAltitude: moonAltitude,
        aboveHorizon: moonAltitude > 0
    )
}
