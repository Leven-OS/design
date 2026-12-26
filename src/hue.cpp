// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#include "hue.h"
#include "colors.h"
#include <QImageReader>
#include <array>
#include <cmath>
#include <numbers>

using namespace Qt::StringLiterals;

static float linear(int v)
{
    const float f = float(v) / 255;
    return f <= 0.04045f ? f / 12.92f : std::pow((f + 0.055f) / 1.055f, 2.4f);
}

QString picturePalette(const QImage &image)
{
    if (image.isNull())
        return {};
    constexpr int HueBuckets = 72;
    std::array<double, HueBuckets> fontWeight{};
    double saturation = 0;
    const QImage o = image.convertToFormat(QImage::Format_RGB32);
    for (int y = 0; y < o.height(); ++y) {
        const auto *line = reinterpret_cast<const QRgb *>(o.constScanLine(y));
        for (int x = 0; x < o.width(); ++x) {
            // OKLab color space, its hue matches perception
            const float r = linear(qRed(line[x])), g = linear(qGreen(line[x])), b = linear(qBlue(line[x]));
            const float l = std::cbrt(.4122214708f * r + .5363325363f * g + .0514459929f * b), m = std::cbrt(.2119034982f * r + .6806995451f * g + .1073969566f * b), s = std::cbrt(.0883024619f * r + .2817188376f * g + .6299787005f * b);
            const float L = .2104542553f * l + .793617785f * m - .0040720468f * s, A = 1.9779984951f * l - 2.428592205f * m + .4505937099f * s, B = .0259040371f * l + .7827717662f * m - .808675766f * s;
            const float C = std::hypot(A, B);
            saturation += C;
            // Near black and white areas do not determine the hue
            const double v = C * std::clamp(std::min(L, 1.05f - L) * 3, 0.f, 1.f);
            double h = std::atan2(B, A) * 180 / std::numbers::pi;
            if (h < 0)
                h += 360;
            fontWeight[int(h * HueBuckets / 360) % HueBuckets] += v;
        }
    }
    if (saturation / (double(o.width()) * o.height()) < 0.012)
        return u"stone"_s;
    // A hue region wins, not a single bin
    int best = 0;
    double most = -1;
    for (int i = 0; i < HueBuckets; ++i) {
        double sum = 0;
        for (int k = -4; k <= 4; ++k)
            sum += fontWeight[(i + k + HueBuckets) % HueBuckets] * (5 - std::abs(k));
        if (sum > most) {
            most = sum;
            best = i;
        }
    }
    const double hue = (best + 0.5) * 360 / HueBuckets;
    return u"t%1"_s.arg(int(std::lround(hue / Colors::WallpaperStep)) * Colors::WallpaperStep % 360);
}

QString picturePalette(const QString &file)
{
    QImageReader c(file);
    const QSize v = c.size();
    // Downscale while reading so a large photo is not read whole
    if (v.isValid())
        c.setScaledSize(v.scaled(96, 96, Qt::KeepAspectRatio).expandedTo({1, 1}));
    QImage o = c.read();
    if (o.width() > 128 || o.height() > 128)
        o = o.scaled(96, 96, Qt::KeepAspectRatio, Qt::SmoothTransformation);
    return picturePalette(o);
}
