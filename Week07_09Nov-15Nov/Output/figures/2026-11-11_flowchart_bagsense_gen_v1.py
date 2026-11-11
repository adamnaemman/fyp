#!/usr/bin/env python
"""Jana flowchart operasi BagSense (A4 potret) + PNG untuk Bab 3.

    python D:/IIUM/FYP/Week07_09Nov-15Nov/Output/figures/2026-11-11_flowchart_bagsense_gen_v1.py

Aliran: event-driven cycle (deep sleep -> zipper close -> scan -> compare -> display -> log -> sleep).
Semua elemen dijejak ke proposal: bahagian 4 (objektif) dan bahagian 6 (skop, fungsi utama).
Unit: 1 unit ~ 2.1 mm pada A4 potret (x 0..100, y 0..141.4).
"""
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.backends.backend_pdf import PdfPages
from matplotlib.patches import Polygon, Rectangle, FancyBboxPatch
import pymupdf

plt.rcParams["font.family"] = "Arial"

OUT_PDF = r"D:/IIUM/FYP/Week07_09Nov-15Nov/Output/2026-11-11_flowchart_bagsense_v1.pdf"
OUT_PNG = r"D:/IIUM/FYP/Week07_09Nov-15Nov/Output/figures/2026-11-11_flowchart_bagsense_v1.png"

UW, UH = 100.0, 141.4
BLACK = "#111111"
GREY = "#5c5c5c"
NAVY = "#1f3b57"
FILL = "#f2f6fb"
FILL_DEC = "#fdf4e3"
FILL_TERM = "#e5efe9"

CX = 50.0          # paksi menegak
LW = 1.0


def new_page():
    fig = plt.figure(figsize=(8.27, 11.69))
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_xlim(0, UW)
    ax.set_ylim(0, UH)
    ax.set_aspect("equal")
    ax.axis("off")
    return fig, ax


def terminator(ax, y, w, h, text, fs=8.4):
    ax.add_patch(FancyBboxPatch((CX - w / 2, y - h / 2), w, h,
                                boxstyle="round,pad=0,rounding_size=%.1f" % (h / 2),
                                fc=FILL_TERM, ec=NAVY, lw=LW + 0.2, zorder=3))
    ax.text(CX, y, text, ha="center", va="center", fontsize=fs, weight="bold",
            color=BLACK, zorder=4)


def process(ax, y, w, h, text, fs=8.0):
    ax.add_patch(Rectangle((CX - w / 2, y - h / 2), w, h, fc=FILL, ec=NAVY, lw=LW, zorder=3))
    ax.text(CX, y, text, ha="center", va="center", fontsize=fs, color=BLACK,
            linespacing=1.35, zorder=4)


def io_para(ax, x, y, w, h, text, fs=7.6):
    """Parallelogram - input/output (paparan / app)."""
    sk = h * 0.42
    pts = [(x - w / 2 + sk, y + h / 2), (x + w / 2, y + h / 2),
           (x + w / 2 - sk, y - h / 2), (x - w / 2, y - h / 2)]
    ax.add_patch(Polygon(pts, closed=True, fc=FILL, ec=NAVY, lw=LW, zorder=3))
    ax.text(x, y, text, ha="center", va="center", fontsize=fs, color=BLACK,
            linespacing=1.3, zorder=4)


def diamond(ax, y, w, h, text, fs=8.0):
    pts = [(CX, y + h / 2), (CX + w / 2, y), (CX, y - h / 2), (CX - w / 2, y)]
    ax.add_patch(Polygon(pts, closed=True, fc=FILL_DEC, ec=NAVY, lw=LW, zorder=3))
    ax.text(CX, y, text, ha="center", va="center", fontsize=fs, color=BLACK,
            linespacing=1.3, zorder=4)


def poly_arrow(ax, pts, color=BLACK):
    for i in range(len(pts) - 2):
        ax.plot([pts[i][0], pts[i + 1][0]], [pts[i][1], pts[i + 1][1]],
                color=color, lw=LW, solid_capstyle="round", zorder=2)
    ax.annotate("", xy=pts[-1], xytext=pts[-2],
                arrowprops=dict(arrowstyle="-|>", lw=LW, color=color,
                                shrinkA=0, shrinkB=0, mutation_scale=11), zorder=2)


# ----------------------------------------------------------------------
fig, ax = new_page()

ax.text(UW / 2, 135.6, "BagSense System \u2014 Operational Flowchart",
        ha="center", va="center", fontsize=14.5, weight="bold", color=BLACK)
ax.text(UW / 2, 131.8, "Event-driven cycle: deep sleep \u2192 zipper close \u2192 inventory scan \u2192 compare \u2192 display \u2192 log",
        ha="center", va="center", fontsize=7.8, color=GREY)
ax.plot([10, 90], [128.6, 128.6], color="#b9c4d0", lw=0.8)

# --- nod ---------------------------------------------------------------
Y = dict(start=124.0, init=112.5, sleep=99.5, dzip=85.0,
         scan=69.0, match=57.5, dpresent=43.0, out=29.0, log=17.5)

terminator(ax, Y["start"], 22, 5.6, "START")

process(ax, Y["init"], 58, 8.4,
        "Initialise ESP32-S3\nUHF reader (UART) \u00b7 E-paper (SPI) \u00b7 Hall GPIO \u00b7 BLE GATT server")

process(ax, Y["sleep"], 58, 8.0,
        "Enter deep sleep (idle)\nreader and E-paper powered down")

diamond(ax, Y["dzip"], 54, 13.0, "Zipper close event?\n(Hall-effect switch)")

process(ax, Y["scan"], 58, 8.0,
        "Wake reader \u00b7 run in-cavity\nUHF inventory scan (919\u2013923 MHz)")

process(ax, Y["match"], 58, 7.4,
        "Compare read tag IDs against the\nrequired-item checklist")

diamond(ax, Y["dpresent"], 54, 13.0, "All required items\npresent?")

io_para(ax, 30.0, Y["out"], 34, 8.0, "E-paper shows\nALL PRESENT")
io_para(ax, 71.0, Y["out"], 38, 8.6, "E-paper shows MISSING item\n+ BLE alert to Flutter app")

process(ax, Y["log"], 46, 7.0, "Append event to log\n(tag IDs \u00b7 timestamp \u00b7 result)", fs=7.6)

# --- anak panah menegak (paksi) ----------------------------------------
spine = [
    ((CX, Y["start"] - 2.8), (CX, Y["init"] + 4.2)),
    ((CX, Y["init"] - 4.2), (CX, Y["sleep"] + 4.0)),
    ((CX, Y["sleep"] - 4.0), (CX, Y["dzip"] + 6.5)),
    ((CX, Y["dzip"] - 6.5), (CX, Y["scan"] + 4.0)),
    ((CX, Y["scan"] - 4.0), (CX, Y["match"] + 3.7)),
    ((CX, Y["match"] - 3.7), (CX, Y["dpresent"] + 6.5)),
]
for a, b in spine:
    poly_arrow(ax, [a, b])

# label cabang "Yes" pada decision zip
ax.text(CX + 1.4, (Y["dzip"] - 6.5 + Y["scan"] + 4.0) / 2, "Yes", ha="left", va="center",
        fontsize=7.6, weight="bold", color=NAVY)

# cabang "No" -> balik ke deep sleep (kanan)
poly_arrow(ax, [(CX + 27.0, Y["dzip"]), (86.0, Y["dzip"]), (86.0, Y["sleep"]),
                (CX + 29.0, Y["sleep"])])
ax.text(CX + 28.4, Y["dzip"] + 2.2, "No (open)", ha="left", va="bottom",
        fontsize=7.4, weight="bold", color=NAVY)

# decision present: dua cabang ke io_para
split_y = Y["dpresent"] - 8.6
ax.plot([CX, CX], [Y["dpresent"] - 6.5, split_y], color=BLACK, lw=LW, zorder=2)
ax.plot([30.0, 71.0], [split_y, split_y], color=BLACK, lw=LW, zorder=2)
poly_arrow(ax, [(30.0, split_y), (30.0, Y["out"] + 4.0)])
poly_arrow(ax, [(71.0, split_y), (71.0, Y["out"] + 4.3)])
ax.text(31.6, split_y + 0.9, "Yes", ha="left", va="bottom", fontsize=7.6, weight="bold", color=NAVY)
ax.text(69.4, split_y + 0.9, "No", ha="right", va="bottom", fontsize=7.6, weight="bold", color=NAVY)

# merge ke log
merge_y = Y["out"] - 5.6
ax.plot([30.0, 30.0], [Y["out"] - 4.0, merge_y], color=BLACK, lw=LW, zorder=2)
ax.plot([71.0, 71.0], [Y["out"] - 4.3, merge_y], color=BLACK, lw=LW, zorder=2)
ax.plot([30.0, 71.0], [merge_y, merge_y], color=BLACK, lw=LW, zorder=2)
poly_arrow(ax, [(CX, merge_y), (CX, Y["log"] + 3.5)])

# loop balik ke deep sleep (kiri, bawah)
loop_y = 10.2
poly_arrow(ax, [(CX, Y["log"] - 3.5), (CX, loop_y), (8.5, loop_y), (8.5, Y["sleep"]),
                (CX - 29.0, Y["sleep"])])
ax.text(11.5, 11.6, "after the log is written, the cycle returns to deep sleep",
        ha="left", va="bottom", fontsize=6.8, color=GREY, style="italic")

# --- nota --------------------------------------------------------------
notes = [
    "Notes:  (1) Every block traces to Proposal \u00a74 (objectives) and \u00a76 (main functions); no out-of-scope feature is drawn.",
    "(2) An empty read is a valid result, not an error \u2014 the flow then continues to the missing-item branch.  (3) Deep sleep between events is what makes the \u2265 5-day battery target possible.",
]
ny = 6.4
for n in notes:
    ax.text(6, ny, n, ha="left", va="center", fontsize=6.7, color=GREY)
    ny -= 2.8

with PdfPages(OUT_PDF) as pdf:
    pdf.savefig(fig)
plt.close(fig)
fig.savefig(OUT_PNG, dpi=300, facecolor="white")

doc = pymupdf.open(OUT_PDF)
print("pages:", doc.page_count, "| size: %.0f x %.0f pt" % (doc[0].rect.width, doc[0].rect.height))
doc[0].get_pixmap(dpi=110).save(r"D:/IIUM/FYP/Week07_09Nov-15Nov/Output/figures/_check_flow.png")
print("PNG:", OUT_PNG)
