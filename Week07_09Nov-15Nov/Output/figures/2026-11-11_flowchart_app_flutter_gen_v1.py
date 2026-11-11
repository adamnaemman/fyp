#!/usr/bin/env python
"""Jana flowchart aliran app Flutter BagSense (A4 potret) + PNG.

    python D:/IIUM/FYP/Week07_09Nov-15Nov/Output/figures/2026-11-11_flowchart_app_flutter_gen_v1.py

Setiap blok dijejak ke kod app v1 yang sebenar:
    Week06_02Nov-08Nov/Output/mobile_app_v1/lib/main.dart            (3 skrin, tiada navigasi bawah)
    .../lib/screens/connect_screen.dart                              (SCAN FOR BAGSENSE -> scan -> tap -> connect -> requestInventory -> push Checklist)
    .../lib/screens/checklist_screen.dart                            (count band, StatusRow, + ADD ITEM)
    .../lib/screens/missing_item_screen.dart                         (nama/pocket/masa/RSSI -> SCAN BAG AGAIN)
    .../lib/state/app_state.dart                                     (restore history, addItem v1 = hadir)
    .../lib/services/ble_service.dart                                (BleService: scan/connect/requestInventory/loadHistory)
Unit: 1 unit ~ 2.1 mm pada A4 potret (x 0..100, y 0..141.4).
"""
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.backends.backend_pdf import PdfPages
from matplotlib.patches import Polygon, Rectangle, FancyBboxPatch
import pymupdf

plt.rcParams["font.family"] = "Arial"

OUT_PDF = r"D:/IIUM/FYP/Week07_09Nov-15Nov/Output/2026-11-11_flowchart_app_flutter_v1.pdf"
OUT_PNG = r"D:/IIUM/FYP/Week07_09Nov-15Nov/Output/figures/2026-11-11_flowchart_app_flutter_v1.png"

UW, UH = 100.0, 141.4
BLACK = "#111111"
GREY = "#5c5c5c"
NAVY = "#1f3b57"
GREEN = "#1b5e20"          # seedColor app
FILL = "#f2f6fb"
FILL_SCREEN = "#e9f2ea"
FILL_DEC = "#fdf4e3"
FILL_TERM = "#e5efe9"
LW = 1.0
CX = 50.0


def new_page():
    fig = plt.figure(figsize=(8.27, 11.69))
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_xlim(0, UW)
    ax.set_ylim(0, UH)
    ax.set_aspect("equal")
    ax.axis("off")
    return fig, ax


def terminator(ax, y, w, h, text, fs=8.6):
    ax.add_patch(FancyBboxPatch((CX - w / 2, y - h / 2), w, h,
                                boxstyle="round,pad=0,rounding_size=%.1f" % (h / 2),
                                fc=FILL_TERM, ec=NAVY, lw=LW + 0.2, zorder=3))
    ax.text(CX, y, text, ha="center", va="center", fontsize=fs, weight="bold",
            color=BLACK, zorder=4)


def process(ax, y, w, h, text, fs=8.0):
    ax.add_patch(Rectangle((CX - w / 2, y - h / 2), w, h, fc=FILL, ec=NAVY, lw=LW, zorder=3))
    ax.text(CX, y, text, ha="center", va="center", fontsize=fs, color=BLACK,
            linespacing=1.35, zorder=4)


def screen(ax, y, w, h, head, body, fs_head=8.2, fs_body=7.4):
    """Kotak skrin: jalur tajuk berwarna + teks kandungan."""
    ax.add_patch(Rectangle((CX - w / 2, y - h / 2), w, h, fc=FILL_SCREEN, ec=GREEN, lw=LW + 0.2, zorder=3))
    ax.add_patch(Rectangle((CX - w / 2, y + h / 2 - 3.4), w, 3.4, fc=GREEN, ec=GREEN, lw=0.5, zorder=3.5))
    ax.text(CX - w / 2 + 2.2, y + h / 2 - 1.7, head, ha="left", va="center", fontsize=fs_head,
            weight="bold", color="white", zorder=4)
    ax.text(CX, y - 1.7, body, ha="center", va="center", fontsize=fs_body, color=BLACK,
            linespacing=1.35, zorder=4)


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

ax.text(UW / 2, 135.6, "BagSense App \u2014 Screen Flow (Flutter v1)",
        ha="center", va="center", fontsize=14.5, weight="bold", color=BLACK)
ax.text(UW / 2, 131.8, "Three screens only: Connect \u2192 Checklist \u2192 Missing item. Drawn from lib/screens/*.dart",
        ha="center", va="center", fontsize=7.8, color=GREY)
ax.plot([10, 90], [128.6, 128.6], color="#b9c4d0", lw=0.8)

Y = dict(start=124.5, restore=113.5, s1=101.0, dconn=88.0,
         req=75.5, s2=63.0, dabs=49.5, s3=35.0, again=22.5)

terminator(ax, Y["start"], 30, 5.6, "App launch")

process(ax, Y["restore"], 62, 8.0,
        "AppState subscribes to the BLE streams\nand restores the last saved round")

screen(ax, Y["s1"], 64, 10.0, "SCREEN 1  \u00b7  Connect",
       "bag status card \u00b7 'Last sync: \u2026'\nbutton: SCAN FOR BAGSENSE")

diamond(ax, Y["dconn"], 50, 11.0, "Bag found and\nconnected?")

process(ax, Y["req"], 62, 7.6,
        "requestInventory() \u2192 bag runs the scan\n\u2192 round arrives over BLE")

screen(ax, Y["s2"], 64, 11.0, "SCREEN 2  \u00b7  Checklist",
       "count band (present / total) + item rows\nbutton: + ADD ITEM  \u00b7  spinner until a round exists")

diamond(ax, Y["dabs"], 52, 12.0, "Tapped row is an\nabsent item?")

screen(ax, Y["s3"], 62, 10.0, "SCREEN 3  \u00b7  Missing item",
       "item name \u00b7 pocket \u00b7 last seen \u00b7 RSSI\nbutton: SCAN BAG AGAIN")

process(ax, Y["again"], 44, 7.0, "requestInventory() again\n\u2192 new round", fs=7.6)

# --- paksi menegak ------------------------------------------------------
spine = [
    ((CX, Y["start"] - 2.8), (CX, Y["restore"] + 4.0)),
    ((CX, Y["restore"] - 4.0), (CX, Y["s1"] + 5.0)),
    ((CX, Y["s1"] - 5.0), (CX, Y["dconn"] + 5.5)),
    ((CX, Y["dconn"] - 5.5), (CX, Y["req"] + 3.8)),
    ((CX, Y["req"] - 3.8), (CX, Y["s2"] + 5.5)),
    ((CX, Y["s2"] - 5.5), (CX, Y["dabs"] + 6.0)),
    ((CX, Y["dabs"] - 6.0), (CX, Y["s3"] + 5.0)),
    ((CX, Y["s3"] - 5.0), (CX, Y["again"] + 3.5)),
]
for a, b in spine:
    poly_arrow(ax, [a, b])

# label Yes pada cabang menegak
ax.text(CX + 1.4, (Y["dconn"] - 5.5 + Y["req"] + 3.8) / 2, "Yes", ha="left", va="center",
        fontsize=7.6, weight="bold", color=NAVY)
ax.text(CX + 1.4, (Y["dabs"] - 6.0 + Y["s3"] + 5.0) / 2, "Yes", ha="left", va="center",
        fontsize=7.6, weight="bold", color=NAVY)

# --- gelung kiri: "connected?" No -> balik SCREEN 1 ---------------------
poly_arrow(ax, [(CX - 25.0, Y["dconn"]), (9.0, Y["dconn"]), (9.0, Y["s1"]),
                (CX - 32.0, Y["s1"])])
ax.text(10.5, Y["dconn"] - 1.4, "No \u2014 stay on Screen 1", ha="left",
        va="top", fontsize=7.2, weight="bold", color=NAVY)

# --- gelung kiri: bukan item absent -> balik SCREEN 2 -------------------
poly_arrow(ax, [(CX - 26.0, Y["dabs"]), (13.0, Y["dabs"]), (13.0, Y["s2"]),
                (CX - 32.0, Y["s2"])])
ax.text(14.5, Y["dabs"] - 1.4, "No \u2014 list stays", ha="left",
        va="top", fontsize=7.2, weight="bold", color=NAVY)

# --- gelung kanan: SCAN BAG AGAIN -> requestInventory() -----------------
poly_arrow(ax, [(CX, Y["again"] - 3.5), (CX, 14.0), (91.0, 14.0), (91.0, Y["req"]),
                (CX + 31.0, Y["req"])])
ax.text(89.0, 15.0, "SCAN BAG AGAIN asks the bag for a fresh round",
        ha="right", va="bottom", fontsize=7.0, color=GREY, style="italic")

# --- nota --------------------------------------------------------------
notes = [
    "Notes:  (1) Every block above exists in the v1 app code (lib/main.dart, screens/, state/app_state.dart, services/ble_service.dart).",
    "(2) '+ ADD ITEM' opens a name dialog and appends the item to the latest round. v1 marks added items present because EPC matching is not in the firmware yet.",
    "(3) The BLE layer sits behind the BleService interface, so the mock service drives exactly this flow with no hardware attached.",
]
ny = 9.4
for n in notes:
    ax.text(6, ny, n, ha="left", va="center", fontsize=6.7, color=GREY)
    ny -= 2.7

with PdfPages(OUT_PDF) as pdf:
    pdf.savefig(fig)
plt.close(fig)
fig.savefig(OUT_PNG, dpi=300, facecolor="white")

doc = pymupdf.open(OUT_PDF)
print("pages:", doc.page_count, "| size: %.0f x %.0f pt" % (doc[0].rect.width, doc[0].rect.height))
doc[0].get_pixmap(dpi=110).save(r"D:/IIUM/FYP/Week07_09Nov-15Nov/Output/figures/_check_app.png")
print("PNG:", OUT_PNG)
