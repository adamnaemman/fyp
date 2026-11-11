#!/usr/bin/env python
"""Jana rajah use case BagSense (A4 landskap, 2 halaman) + PNG untuk Bab 3.

    python D:/IIUM/FYP/Week07_09Nov-15Nov/Output/figures/2026-11-11_usecase_bagsense_gen_v1.py

Halaman 1: rajah use case (aktor, sempadan sistem, «include»).
Halaman 2: jadual keterangan use case.

Skop setiap use case diambil daripada proposal (02_Proposal/*_CORRECTED.pdf):
  bahagian 4 (objektif) dan bahagian 6 (skop). Tiada ciri luar skop dimasukkan.
Unit: 1 unit ~ 2.1 mm pada A4 landskap (x 0..141.4, y 0..100).
"""
import textwrap

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.backends.backend_pdf import PdfPages
from matplotlib.patches import Ellipse, FancyBboxPatch, Rectangle
import pymupdf

plt.rcParams["font.family"] = "Arial"

OUT_PDF = r"D:/IIUM/FYP/Week07_09Nov-15Nov/Output/2026-11-11_use_case_diagram_bagsense_v1.pdf"
OUT_PNG = r"D:/IIUM/FYP/Week07_09Nov-15Nov/Output/figures/2026-11-11_use_case_diagram_v1.png"

FIG_W, FIG_H = 11.69, 8.27          # A4 landskap, inci
UW, UH = 141.4, 100.0               # unit kanvas

BLACK = "#111111"
GREY = "#5c5c5c"
BORDER = "#333333"

# ---- kedudukan use case (x, y) ------------------------------------------
LX, RX = 56.0, 86.0
ROW = [77.0, 63.5, 50.0, 36.5]
UC_W, UC_H = 26.0, 7.6

BOX = dict(x0=40.0, y0=28.0, x1=102.0, y1=85.5)


def new_page():
    fig = plt.figure(figsize=(FIG_W, FIG_H))
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_xlim(0, UW)
    ax.set_ylim(0, UH)
    ax.set_aspect("equal")
    ax.axis("off")
    return fig, ax


def usecase(ax, x, y, label, bold_split=None):
    e = Ellipse((x, y), UC_W, UC_H, facecolor="#f2f6fb", edgecolor=BORDER, lw=1.0, zorder=3)
    ax.add_patch(e)
    ax.text(x, y, label, ha="center", va="center", fontsize=7.2, color=BLACK,
            linespacing=1.25, zorder=4)


def actor(ax, x, y, label, label_side="below"):
    """Stick figure: pusat (x, y) ialah badan."""
    ax.add_patch(plt.Circle((x, y + 2.6), 1.5, fill=False, ec=BORDER, lw=1.0, zorder=5))
    ax.plot([x, x], [y + 1.1, y - 2.2], color=BORDER, lw=1.0, zorder=5)
    ax.plot([x - 2.2, x + 2.2], [y + 0.3, y + 0.3], color=BORDER, lw=1.0, zorder=5)
    ax.plot([x, x - 1.8], [y - 2.2, y - 4.4], color=BORDER, lw=1.0, zorder=5)
    ax.plot([x, x + 1.8], [y - 2.2, y - 4.4], color=BORDER, lw=1.0, zorder=5)
    if label_side == "below":
        ax.text(x, y - 5.3, label, ha="center", va="top", fontsize=8.0,
                color=BLACK, linespacing=1.3, zorder=5)
    else:  # right
        ax.text(x + 4.2, y, label, ha="left", va="center", fontsize=7.4,
                color=BLACK, linespacing=1.3, zorder=5)


def assoc(ax, p, q):
    ax.plot([p[0], q[0]], [p[1], q[1]], color=BLACK, lw=0.9, solid_capstyle="round", zorder=2)


def include_arrow(ax, p, q, tx, ty, ha="left"):
    ax.annotate("", xy=q, xytext=p,
                arrowprops=dict(arrowstyle="-|>", lw=0.9, color=BLACK,
                                linestyle=(0, (4, 2)), shrinkA=0, shrinkB=0,
                                mutation_scale=9), zorder=2)
    ax.text(tx, ty, "\u00abinclude\u00bb", ha=ha, va="center", fontsize=6.8,
            color=GREY, style="italic", zorder=6)


# ======================================================================
# HALAMAN 1 - rajah
# ======================================================================
fig1, ax = new_page()

ax.text(UW / 2, 95.6, "BagSense System \u2014 Use Case Diagram",
        ha="center", va="center", fontsize=15.5, weight="bold", color=BLACK)
ax.text(UW / 2, 91.6,
        "BICS 4321 Final Year Project 1  \u00b7  Ahmad Adam Hakimi (2418711)  \u00b7  Amru Hazem (2419467)  \u00b7  11 Nov 2026",
        ha="center", va="center", fontsize=8.0, color=GREY)
ax.plot([40, 102], [88.3, 88.3], color="#b9c4d0", lw=0.8)

# sempadan sistem
ax.add_patch(Rectangle((BOX["x0"], BOX["y0"]), BOX["x1"] - BOX["x0"], BOX["y1"] - BOX["y0"],
                       fill=False, ec="#1f3b57", lw=1.2, zorder=1))
ax.text((BOX["x0"] + BOX["x1"]) / 2, 84.0, "BagSense System", ha="center", va="center",
        fontsize=9.6, weight="bold", color="#1f3b57", zorder=2)

# --- use case -----------------------------------------------------------
UC = {
    "UC1": (LX, ROW[0], "Pair bag with\nsmartphone (BLE)"),
    "UC2": (LX, ROW[1], "Manage packing\nchecklist"),
    "UC3": (LX, ROW[2], "View bag status\non E-paper"),
    "UC4": (LX, ROW[3], "Receive missing-item\nalert and event log"),
    "UC5": (RX, ROW[0], "Detect zipper\nopen / close"),
    "UC6": (RX, ROW[1], "Run in-cavity\ninventory scan"),
    "UC7": (RX, ROW[2], "Update present /\nmissing display"),
}
for _k, (x, y, lab) in UC.items():
    usecase(ax, x, y, lab)

# --- aktor --------------------------------------------------------------
STU = (16.0, 57.0)
ZIP = (124.0, ROW[0])
TAG = (124.0, ROW[1])
actor(ax, STU[0], STU[1], "Student\n(bag owner)", "below")
actor(ax, ZIP[0], ZIP[1], "Hall-effect\nzipper sensor", "right")
actor(ax, TAG[0], TAG[1], "Passive UHF\nRFID tag", "right")

# --- persatuan aktor - use case -----------------------------------------
for key in ("UC1", "UC2", "UC3", "UC4"):
    assoc(ax, (STU[0] + 2.2, STU[1] + 0.3), (UC[key][0] - UC_W / 2, UC[key][1]))
assoc(ax, (ZIP[0] - 2.3, ZIP[1]), (UC["UC5"][0] + UC_W / 2, UC["UC5"][1]))
assoc(ax, (TAG[0] - 2.3, TAG[1]), (UC["UC6"][0] + UC_W / 2, UC["UC6"][1]))

# --- «include» (menegak, dalam lajur kanan) -----------------------------
include_arrow(ax, (RX, ROW[1] + UC_H / 2), (RX, ROW[0] - UC_H / 2), RX + 1.2, (ROW[0] + ROW[1]) / 2)
include_arrow(ax, (RX, ROW[2] + UC_H / 2), (RX, ROW[1] - UC_H / 2), RX + 1.2, (ROW[1] + ROW[2]) / 2)

# --- nota ---------------------------------------------------------------
ax.text(6, 21.6,
        "Notes:  (1) Every use case above traces to Proposal \u00a74 objectives and \u00a76 scope; nothing outside that scope is drawn.",
        ha="left", va="center", fontsize=7.2, color=GREY)
ax.text(6, 18.0,
        "(2) Power management (deep sleep between zipper events) is internal system behaviour \u2014 described in the state diagram, not a user use case.",
        ha="left", va="center", fontsize=7.2, color=GREY)
ax.text(6, 14.4,
        "(3) The E-paper panel is part of the BagSense hardware, so it is not drawn as an actor; UC3 is the user-facing view of UC7.",
        ha="left", va="center", fontsize=7.2, color=GREY)

fig1.savefig(OUT_PNG, dpi=300, facecolor="white")

# ======================================================================
# HALAMAN 2 - jadual keterangan
# ======================================================================
fig2, ax2 = new_page()

ax2.text(UW / 2, 95.8, "BagSense \u2014 Use Case Descriptions",
         ha="center", va="center", fontsize=14.5, weight="bold", color=BLACK)
ax2.text(UW / 2, 91.9,
         "Companion sheet to the use case diagram. Scope source: BICS 4321 FYP1 Proposal \u00a74 and \u00a76.",
         ha="center", va="center", fontsize=8.0, color=GREY)

ax2.text(10, 86.6, "Actors", ha="left", va="center", fontsize=9.0, weight="bold", color="#1f3b57")
act_lines = [
    "Student (bag owner) \u2014 primary actor. The person who packs the bag and reads its status; interacts through the Flutter app and the E-paper panel.",
    "Hall-effect zipper sensor \u2014 secondary actor. The zipper switch that supplies the open/close event which wakes the ESP32-S3 and starts a scan.",
    "Passive UHF RFID tag \u2014 secondary actor. The batteryless label on each item; it answers the 919\u2013923 MHz interrogation.",
]
ay = 83.0
for ln in act_lines:
    ax2.text(10, ay, "\u2022  " + ln, ha="left", va="center", fontsize=7.6, color=BLACK)
    ay -= 3.2

# --- jadual -------------------------------------------------------------
COLS = [("ID", 10), ("Use case", 20), ("Actor(s)", 55), ("Description", 74)]
HEAD_Y = 73.5
ax2.plot([8, 133.4], [HEAD_Y + 1.8, HEAD_Y + 1.8], color=BORDER, lw=0.9)
for name, x in COLS:
    ax2.text(x, HEAD_Y, name, ha="left", va="center", fontsize=7.8, weight="bold", color=BLACK)
ax2.plot([8, 133.4], [HEAD_Y - 1.8, HEAD_Y - 1.8], color=BORDER, lw=0.9)

ROWS = [
    ("UC1", "Pair bag with smartphone (BLE)", "Student",
     "The student connects the Flutter app to the bag over BLE. Pairing is kept while the bag is powered, so the app can read checklist state and receive logs without unpacking."),
    ("UC2", "Manage packing checklist", "Student",
     "The student creates and edits the required-item list with category tags in the app. Each required item is associated with the ID of the passive tag on that item."),
    ("UC3", "View bag status on E-paper", "Student",
     "The student reads the present/missing summary of the last zipper-close event on the 2.9-inch external E-paper panel, without opening the bag or the phone."),
    ("UC4", "Receive missing-item alert and event log", "Student",
     "When a required item is absent after a zipper-close event, the app raises an alert and logs the item with its event time, before the user leaves the venue."),
    ("UC5", "Detect zipper open / close", "Hall-effect zipper sensor",
     "The Hall-effect switch on the zipper produces a state transition. The close transition starts the scan routine; the open transition marks the start of an interaction."),
    ("UC6", "Run in-cavity inventory scan", "Passive UHF RFID tag",
     "\u00abinclude\u00bb UC5. Firmware runs anti-collision interrogation in the cavity at 919\u2013923 MHz. Target: up to 15 tags in under 1.5 s with \u2265 98% recall \u2014 pilot measurement confirms."),
    ("UC7", "Update present / missing display", "\u2014 (\u00abinclude\u00bb UC6)",
     "Firmware compares the scan against the checklist, renders the present/missing summary on the E-paper panel over SPI, then returns the controller to deep sleep."),
]

y = HEAD_Y - 3.6
for rid, name, actr, desc in ROWS:
    wrapped = textwrap.wrap(desc, 96)
    if len(wrapped) > 3:
        raise SystemExit("Description %s terlalu panjang (%d baris) - betulkan teks." % (rid, len(wrapped)))
    r_h = 2.9 * len(wrapped) + 2.0
    ax2.text(COLS[0][1], y - 1.0, rid, ha="left", va="top", fontsize=7.6, weight="bold", color=BLACK)
    ax2.text(COLS[1][1], y - 1.0, "\n".join(textwrap.wrap(name, 22)), ha="left", va="top",
             fontsize=7.4, color=BLACK, linespacing=1.3)
    ax2.text(COLS[2][1], y - 1.0, actr, ha="left", va="top", fontsize=7.2, color=BLACK)
    ax2.text(COLS[3][1], y - 1.0, "\n".join(wrapped), ha="left", va="top", fontsize=7.2,
             color=BLACK, linespacing=1.35)
    y -= r_h
    ax2.plot([8, 133.4], [y + 0.6, y + 0.6], color="#c9d3dd", lw=0.6)

ax2.text(8, y - 0.4,
         "Targets quoted in UC6 are the proposal's design targets, not measured results \u2014 the Phase 4 pilot measurement sets the real envelope.",
         ha="left", va="top", fontsize=7.0, color=GREY, style="italic")

with PdfPages(OUT_PDF) as pdf:
    pdf.savefig(fig1)
    pdf.savefig(fig2)
plt.close(fig1)
plt.close(fig2)

doc = pymupdf.open(OUT_PDF)
print("pages:", doc.page_count)
for i, page in enumerate(doc):
    print("  page %d: %.0f x %.0f pt" % (i + 1, page.rect.width, page.rect.height))
    page.get_pixmap(dpi=110).save(r"D:/IIUM/FYP/Week07_09Nov-15Nov/Output/figures/_check_p%d.png" % (i + 1))
print("PNG:", OUT_PNG)
