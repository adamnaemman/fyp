#!/usr/bin/env python
"""Jana flowchart aliran perisian app Flutter BagSense (A4 potret) + PNG 300 dpi.

    "C:/Users/AHMAD ADAM HAKIMI/AppData/Local/Programs/Python/Python311/python.exe" \
        D:/IIUM/FYP/Week07_09Nov-15Nov/Output/figures/2026-11-11_app_flow_bagsense_gen_v1.py

Ini aliran PERISIAN TELEFON, bukan aliran firmware. Semua blok dijejak ke:
    02_Proposal/..._CORRECTED.pdf  S4.2 (Flutter: checklist, missing-item alert, event log)
                                   S6.2 (output dua saluran, log checklist disegerak ke app)
                                   S6.4 (senarai bina + preferensi disimpan setempat)
                                   S10.3 (custom packing lists, category tags, BLE sync)
Rajah use case 2026-11-11_use_case_diagram_bagsense_v1.pdf: UC1 pairing, UC2 checklist,
    UC3/UC7 status, UC4 alert + event log.
Kod app v1 (Week06_02Nov-08Nov/Output/mobile_app_v1/lib/): connect_screen.dart,
    checklist_screen.dart, missing_item_screen.dart, state/app_state.dart,
    services/ble_service.dart (scan / connect / requestInventory / loadHistory).
Unit: 1 unit ~ 2.1 mm pada A4 potret (x 0..100, y 0..141.4). Gaya sama dengan
2026-11-11_flowchart_bagsense_gen_v1.py.
"""
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.backends.backend_pdf import PdfPages
from matplotlib.patches import Polygon, Rectangle, FancyBboxPatch
import pymupdf

plt.rcParams["font.family"] = "Arial"

OUT_PDF = r"D:/IIUM/FYP/Week07_09Nov-15Nov/Output/2026-11-11_app_flow_bagsense_v1.pdf"
OUT_PNG = r"D:/IIUM/FYP/Week07_09Nov-15Nov/Output/figures/2026-11-11_app_flow_bagsense_v1.png"
CHECK = r"D:/IIUM/FYP/Week07_09Nov-15Nov/Output/figures/_check_app_flow.png"

UW, UH = 100.0, 141.4
BLACK = "#111111"
GREY = "#5c5c5c"
NAVY = "#1f3b57"
FILL = "#f2f6fb"
FILL_DEC = "#fdf4e3"
FILL_TERM = "#e5efe9"
FILL_SCREEN = "#eaf2ea"
GREEN = "#1b5e20"
FILL_ERR = "#fbeeee"
ERR = "#9b2c2c"
FILL_OPT = "#f5f5f5"
LW = 1.0

W_PROC = 50.0       # kotak proses / skrin
W_DEC = 34.0        # diamond
W_SIDE = 21.5       # kotak cabang (error / alert / menu)
CX = 50.0           # paksi menegak
CX_SIDE = 86.0      # kolum kanan (error)
CX_L = 12.0         # kolum kiri (alert, menu, END)
LOOP_X = 98.8       # saluran gelung "round seterusnya"


def new_page():
    fig = plt.figure(figsize=(8.27, 11.69))
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_xlim(0, UW)
    ax.set_ylim(0, UH)
    ax.set_aspect("equal")
    ax.axis("off")
    return fig, ax


def terminator(ax, cx, y, w, h, text, fs=7.0):
    ax.add_patch(FancyBboxPatch((cx - w / 2, y - h / 2), w, h,
                                boxstyle="round,pad=0,rounding_size=%.1f" % (h / 2),
                                fc=FILL_TERM, ec=NAVY, lw=LW + 0.2, zorder=3))
    ax.text(cx, y, text, ha="center", va="center", fontsize=fs, weight="bold",
            color=BLACK, linespacing=1.3, zorder=4)


def process(ax, cx, y, w, h, text, fs=7.0):
    ax.add_patch(Rectangle((cx - w / 2, y - h / 2), w, h, fc=FILL, ec=NAVY, lw=LW, zorder=3))
    ax.text(cx, y, text, ha="center", va="center", fontsize=fs, color=BLACK,
            linespacing=1.38, zorder=4)


def screen(ax, cx, y, w, h, head, body, fs_body=6.7):
    """Kotak skrin app: jalur tajuk hijau + kandungan."""
    strip = 2.9
    ax.add_patch(Rectangle((cx - w / 2, y - h / 2), w, h, fc=FILL_SCREEN, ec=GREEN,
                           lw=LW + 0.2, zorder=3))
    ax.add_patch(Rectangle((cx - w / 2, y + h / 2 - strip), w, strip, fc=GREEN,
                           ec=GREEN, lw=0.6, zorder=3.5))
    ax.text(cx - w / 2 + 1.8, y + h / 2 - strip / 2, head, ha="left", va="center",
            fontsize=7.1, weight="bold", color="white", zorder=4)
    ax.text(cx, y - strip / 2 + 0.3, body, ha="center", va="center", fontsize=fs_body,
            color=BLACK, linespacing=1.38, zorder=4)


def diamond(ax, cx, y, w, h, text, fs=7.3):
    pts = [(cx, y + h / 2), (cx + w / 2, y), (cx, y - h / 2), (cx - w / 2, y)]
    ax.add_patch(Polygon(pts, closed=True, fc=FILL_DEC, ec=NAVY, lw=LW, zorder=3))
    ax.text(cx, y, text, ha="center", va="center", fontsize=fs, color=BLACK,
            linespacing=1.3, zorder=4)


def errbox(ax, cx, y, w, h, head, body):
    ax.add_patch(Rectangle((cx - w / 2, y - h / 2), w, h, fc=FILL_ERR, ec=ERR,
                           lw=LW, ls=(0, (3, 1.6)), zorder=3))
    ax.text(cx, y + h / 2 - 1.6, head, ha="center", va="center", fontsize=6.1,
            weight="bold", color=ERR, zorder=4)
    ax.text(cx, y - 1.1, body, ha="center", va="center", fontsize=6.0,
            color=BLACK, linespacing=1.35, zorder=4)


def optbox(ax, cx, y, w, h, head, body):
    ax.add_patch(Rectangle((cx - w / 2, y - h / 2), w, h, fc=FILL_OPT, ec=GREY,
                           lw=0.9, ls=(0, (2.4, 1.6)), zorder=3))
    ax.text(cx, y + h / 2 - 1.5, head, ha="center", va="center", fontsize=5.9,
            weight="bold", color="#3a3a3a", zorder=4)
    ax.text(cx, y - 1.0, body, ha="center", va="center", fontsize=6.0,
            color=BLACK, linespacing=1.35, zorder=4)


def poly_arrow(ax, pts, color=BLACK, dashed=False, lw=None):
    ls = (0, (3, 2)) if dashed else "-"
    lw = lw if lw is not None else (0.9 if dashed else LW)
    for i in range(len(pts) - 2):
        ax.plot([pts[i][0], pts[i + 1][0]], [pts[i][1], pts[i + 1][1]],
                color=color, lw=lw, ls=ls, zorder=2, solid_capstyle="round")
    ax.annotate("", xy=pts[-1], xytext=pts[-2],
                arrowprops=dict(arrowstyle="-|>", lw=lw, color=color, linestyle=ls,
                                shrinkA=0, shrinkB=0, mutation_scale=10), zorder=2)


def lbl(ax, x, y, text, ha="left", va="center", fs=6.5, color=NAVY, bold=True, rot=0):
    ax.text(x, y, text, ha=ha, va=va, fontsize=fs, color=color,
            weight="bold" if bold else "normal", rotation=rot, zorder=5)


# ----------------------------------------------------------------------
# susun nod pada paksi menegak (gap = jarak SEBELUM nod itu)
# ----------------------------------------------------------------------
SPINE = [
    ("launch", 6.0, 0.0),
    ("perm", 8.6, 3.15),
    ("s1", 8.0, 3.15),
    ("scan", 6.6, 3.15),
    ("conn", 8.6, 3.15),
    ("await", 6.8, 3.15),
    ("round", 8.6, 3.15),
    ("log", 6.6, 3.15),
    ("s2", 8.2, 3.15),
    ("absent", 8.6, 3.15),
    ("rerender", 6.2, 5.15),
]
TOP = 127.3
Y, H = {}, {}
cur = TOP
for key, h, gap in SPINE:
    cur -= gap
    Y[key] = cur - h / 2
    H[key] = h
    cur -= h

# ----------------------------------------------------------------------
fig, ax = new_page()

ax.text(UW / 2, 135.6, "BagSense App \u2014 Application Flowchart",
        ha="center", va="center", fontsize=14.5, weight="bold", color=BLACK)
ax.text(UW / 2, 131.8,
        "Flutter front-end over BLE: permission \u2192 pairing \u2192 inventory round \u2192 checklist "
        "\u2192 missing-item alert \u2192 event log",
        ha="center", va="center", fontsize=7.3, color=GREY)
ax.plot([10, 90], [128.8, 128.8], color="#b9c4d0", lw=0.8)

# --- paksi utama -------------------------------------------------------
process(ax, CX, Y["launch"], W_PROC, H["launch"],
        "App opened by the student\nrestore the last saved round + stored preferences")

diamond(ax, CX, Y["perm"], W_DEC, H["perm"],
        "Bluetooth permission and\nadapter switched on?")

screen(ax, CX, Y["s1"], W_PROC, H["s1"], "SCREEN 1 \u00b7 CONNECT",
       "bag card 'Bag not connected' \u00b7 'Last sync: <relative>'\n"
       "[ SCAN FOR BAGSENSE ] \u2192 a device row appears after the scan")

process(ax, CX, Y["scan"], W_PROC, H["scan"],
        "BLE scan (10 s timeout) \u2192 discover BagSense \u2192 connect (15 s)\n"
        "subscribe to the round and connection-state streams")

diamond(ax, CX, Y["conn"], W_DEC, H["conn"], "BagSense found\nand connected?")

process(ax, CX, Y["await"], W_PROC, H["await"],
        "Await an inventory round\npushed by the bag after a zipper-close event\n"
        "(SCAN BAG AGAIN = one manual request)")

diamond(ax, CX, Y["round"], W_DEC, H["round"], "Round received\nwithin the timeout?")

process(ax, CX, Y["log"], W_PROC, H["log"],
        "Append the round to the local history log\n"
        "timestamp \u00b7 tag IDs \u00b7 present / absent per item")

screen(ax, CX, Y["s2"], W_PROC, H["s2"], "SCREEN 2 \u00b7 CHECKLIST / STATUS",
       "band '12 of 13 present' \u00b7 rows: green dot / red cross + 'absent'\n"
       "[ + ADD ITEM ] \u00b7 spinner until the first round exists")

diamond(ax, CX, Y["absent"], W_DEC, H["absent"], "Any required item\nabsent in this round?")

process(ax, CX, Y["rerender"], W_PROC, H["rerender"],
        "Screen 2 re-renders the newest round \u2014 status shown\nagain, the app waits for the next event")

# --- anak panah paksi --------------------------------------------------
for a, b in [("launch", "perm"), ("perm", "s1"), ("s1", "scan"), ("scan", "conn"),
             ("conn", "await"), ("await", "round"), ("round", "log"), ("log", "s2"),
             ("s2", "absent")]:
    poly_arrow(ax, [(CX, Y[a] - H[a] / 2), (CX, Y[b] + H[b] / 2)])

# label cabang menegak
lbl(ax, CX + 1.3, (Y["perm"] - H["perm"] / 2 + Y["s1"] + H["s1"] / 2) / 2, "Yes")
lbl(ax, CX - 1.3, (Y["s1"] - H["s1"] / 2 + Y["scan"] + H["scan"] / 2) / 2, "tap SCAN",
    ha="right", fs=5.9, color=GREY, bold=False)
lbl(ax, CX + 1.3, (Y["conn"] - H["conn"] / 2 + Y["await"] + H["await"] / 2) / 2, "Yes")
lbl(ax, CX + 1.3, (Y["round"] - H["round"] / 2 + Y["log"] + H["log"] / 2) / 2, "Yes")

# --- cabang error (kolum kanan) ----------------------------------------
# E1 - kebenaran Bluetooth / adapter
e1 = Y["perm"]
errbox(ax, CX_SIDE, e1, W_SIDE, 8.4, "PERMISSION DENIED",
       "or Bluetooth off \u2014 explain\nwhy, open Settings, retry;\nno scan is possible without it")
poly_arrow(ax, [(CX + W_DEC / 2, e1), (CX_SIDE - W_SIDE / 2, e1)])
lbl(ax, CX + W_DEC / 2 + 0.8, e1 + 1.7, "No", fs=6.4)
poly_arrow(ax, [(CX_SIDE, e1 - 4.2), (CX_SIDE, Y["s1"]), (CX + W_PROC / 2, Y["s1"])])
lbl(ax, CX_SIDE + 0.9, Y["s1"] + 1.9, "after fixing", fs=5.9, color=GREY, bold=False)

# E2 - beg tak jumpa / sambungan gagal
e2 = Y["conn"]
errbox(ax, CX_SIDE, e2, W_SIDE, 9.0, "NO BAG IN RANGE",
       "scan found nothing, connect\ntimed out, or the link dropped\n\u2192 stay on Screen 1, rescan")
poly_arrow(ax, [(CX + W_DEC / 2, e2), (CX_SIDE - W_SIDE / 2, e2)])
lbl(ax, CX + W_DEC / 2 + 0.8, e2 + 1.7, "No", fs=6.4)
poly_arrow(ax, [(CX_SIDE, e2 + 4.5), (CX_SIDE, Y["scan"]), (CX + W_PROC / 2, Y["scan"])])
lbl(ax, CX_SIDE + 0.9, Y["scan"] + 1.9, "retry", fs=5.9, color=GREY, bold=False)

# E3 - tiada round / data basi
e3 = Y["round"]
errbox(ax, CX_SIDE, e3, W_SIDE, 9.6, "NO ROUND / STALE",
       "bag silent or zipper never\nclosed \u2192 show the last saved\nround marked 'Last sync:\n<age>', never a verdict")
poly_arrow(ax, [(CX + W_DEC / 2, e3), (CX_SIDE - W_SIDE / 2, e3)])
lbl(ax, CX + W_DEC / 2 + 0.8, e3 + 1.7, "No", fs=6.4)
poly_arrow(ax, [(CX_SIDE, e3 - 4.8), (CX_SIDE, Y["s2"]), (CX + W_PROC / 2, Y["s2"])])
lbl(ax, CX_SIDE + 0.9, Y["s2"] + 1.9, "cached round", fs=5.9, color=GREY, bold=False)

# --- cabang MISSING + alert (kolum kiri) -------------------------------
s3 = Y["absent"]
s3_h = 10.4
ax.add_patch(Rectangle((CX_L - W_SIDE / 2, s3 - s3_h / 2), W_SIDE, s3_h, fc=FILL_ERR,
                       ec=ERR, lw=LW, zorder=3))
ax.add_patch(Rectangle((CX_L - W_SIDE / 2, s3 + s3_h / 2 - 2.9), W_SIDE, 2.9, fc=ERR,
                       ec=ERR, lw=0.6, zorder=3.5))
ax.text(CX_L, s3 + s3_h / 2 - 1.45, "MISSING \u00b7 ALERT", ha="center", va="center",
        fontsize=6.2, weight="bold", color="white", zorder=4)
ax.text(CX_L, s3 - 1.2,
        "Screen 3 red card:\nitem \u00b7 last seen \u00b7\npocket \u00b7 RSSI\n"
        "+ banner now,\nOS alert in FYP2",
        ha="center", va="center", fontsize=5.7, color=BLACK, linespacing=1.26, zorder=4)
poly_arrow(ax, [(CX - W_DEC / 2, s3), (CX_L + W_SIDE / 2, s3)])
lbl(ax, CX - W_DEC / 2 - 0.8, s3 + 1.7, "Yes \u2014 absent", ha="right", fs=6.2)

# --- gabung ke nod "paparan semula" ------------------------------------
bus_y = Y["absent"] - H["absent"] / 2 - 2.3
ax.plot([CX, CX], [Y["absent"] - H["absent"] / 2, bus_y], color=BLACK, lw=LW, zorder=2)
ax.plot([CX_L, CX], [bus_y, bus_y], color=BLACK, lw=LW, zorder=2)
ax.plot([CX_L, CX_L], [s3 - s3_h / 2, bus_y], color=BLACK, lw=LW, zorder=2)
ax.annotate("", xy=(CX, Y["rerender"] + H["rerender"] / 2), xytext=(CX, bus_y),
            arrowprops=dict(arrowstyle="-|>", lw=LW, color=BLACK, shrinkA=0, shrinkB=0,
                            mutation_scale=10), zorder=2)
lbl(ax, CX + 1.3, (bus_y + Y["rerender"] + H["rerender"] / 2) / 2, "No \u2014 all present",
    fs=6.2)

# --- END + gelung round seterusnya -------------------------------------
end_y = Y["rerender"]
terminator(ax, CX_L, end_y, W_SIDE + 1.0, 6.8, "END \u00b7 app closed\nBLE link dropped", fs=6.5)
poly_arrow(ax, [(CX - W_PROC / 2, end_y), (CX_L + (W_SIDE + 1.0) / 2, end_y)])

ax.plot([CX + W_PROC / 2, LOOP_X], [end_y, end_y], color=BLACK, lw=LW, zorder=2)
ax.plot([LOOP_X, LOOP_X], [end_y, Y["await"]], color=BLACK, lw=LW, zorder=2)
poly_arrow(ax, [(LOOP_X, Y["await"]), (CX + W_PROC / 2, Y["await"])])
lbl(ax, LOOP_X - 1.3, (end_y + Y["await"]) / 2,
    "next zipper event or SCAN BAG AGAIN \u2192 a new round enters here",
    fs=5.7, color=GREY, bold=False, rot=90)

# --- kotak pilihan dari Screen 2 ---------------------------------------
opt_y = Y["s2"]
optbox(ax, CX_L, opt_y, W_SIDE - 1.0, 8.4, "OPTIONAL \u00b7 SCREEN 2",
       "edit checklist (+ ADD ITEM)\nhistory log \u00b7 settings\n(preferences kept locally)")
poly_arrow(ax, [(CX - W_PROC / 2, opt_y), (CX_L + (W_SIDE - 1.0) / 2, opt_y)],
           dashed=True, color=GREY)

# --- nota --------------------------------------------------------------
notes = [
    "Notes:  (1) Blocks trace to Proposal \u00a74.2 (Flutter checklist, missing-item alerts, event logs), \u00a76.2 dual-channel output and \u00a76.4 local packing lists + preferences.",
    "(2) An empty read is not a missing item: zero tags read means no valid round (tag-read failure) \u2192 NO SYNC / previous round; a missing item is one required tag absent from a valid round.",
    "(3) The bag decides present/absent and pushes the round; the app only mirrors it, never invents a verdict, and shows no verdict at all while a round is missing.",
    "(4) v1 ships three screens (Connect, Checklist, Missing item); the history view, settings and OS notification are the \u00a710.3 FYP2 build-out. BLE only \u2014 no Wi-Fi in v1.",
]
ny = 7.4
for n in notes:
    ax.text(5, ny, n, ha="left", va="center", fontsize=5.9, color=GREY)
    ny -= 1.9

with PdfPages(OUT_PDF) as pdf:
    pdf.savefig(fig)
plt.close(fig)
fig.savefig(OUT_PNG, dpi=300, facecolor="white")

doc = pymupdf.open(OUT_PDF)
print("pages:", doc.page_count, "| size: %.0f x %.0f pt" % (doc[0].rect.width, doc[0].rect.height))
doc[0].get_pixmap(dpi=110).save(CHECK)
print("PDF:", OUT_PDF)
print("PNG:", OUT_PNG)
