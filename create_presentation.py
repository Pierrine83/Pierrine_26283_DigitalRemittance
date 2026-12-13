from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN
from pptx.enum.shapes import MSO_SHAPE
from pathlib import Path
from PIL import Image

prs = Presentation()
prs.slide_width = Inches(13.333)
prs.slide_height = Inches(7.5)

NAVY = RGBColor(17, 35, 62)
BLUE = RGBColor(35, 100, 160)
TEAL = RGBColor(25, 145, 145)
LIGHT = RGBColor(241, 246, 251)
WHITE = RGBColor(255, 255, 255)
DARK = RGBColor(35, 48, 62)
GREY = RGBColor(100, 115, 130)
PALE = RGBColor(220, 233, 245)

def add_bg(slide, color=LIGHT):
    shape = slide.shapes.add_shape(
        MSO_SHAPE.RECTANGLE, 0, 0,
        prs.slide_width, prs.slide_height
    )
    shape.fill.solid()
    shape.fill.fore_color.rgb = color
    shape.line.fill.background()
    slide.shapes._spTree.remove(shape._element)
    slide.shapes._spTree.insert(2, shape._element)

def add_text(slide, text, x, y, w, h, size=18,
             color=DARK, bold=False, align=None):
    box = slide.shapes.add_textbox(
        Inches(x), Inches(y), Inches(w), Inches(h)
    )
    tf = box.text_frame
    tf.word_wrap = True
    tf.margin_left = Inches(0.08)
    tf.margin_right = Inches(0.08)
    tf.margin_top = Inches(0.05)
    tf.margin_bottom = Inches(0.05)
    p = tf.paragraphs[0]
    p.text = text
    p.font.name = "Aptos"
    p.font.size = Pt(size)
    p.font.bold = bold
    p.font.color.rgb = color
    if align is not None:
        p.alignment = align
    return box

def add_header(slide, title, number):
    add_text(slide, title, 0.55, 0.25, 12.1, 0.6,
             26, NAVY, True)
    line = slide.shapes.add_shape(
        MSO_SHAPE.RECTANGLE, Inches(0.6), Inches(0.95),
        Inches(1.2), Inches(0.06)
    )
    line.fill.solid()
    line.fill.fore_color.rgb = TEAL
    line.line.fill.background()
    add_text(
        slide,
        f"INSY 8311  |  DIGITAL REMITTANCE SYSTEM     •     {number}/10",
        0.6, 7.12, 12.1, 0.22, 9, GREY
    )

def add_bullets(slide, items, x=0.85, y=1.45, w=11.6,
                font_size=19, gap=0.8):
    for i, item in enumerate(items):
        yy = y + i * gap
        dot = slide.shapes.add_shape(
            MSO_SHAPE.OVAL, Inches(x), Inches(yy + 0.13),
            Inches(0.13), Inches(0.13)
        )
        dot.fill.solid()
        dot.fill.fore_color.rgb = TEAL
        dot.line.fill.background()
        add_text(slide, item, x + 0.3, yy, w - 0.3,
                 gap - 0.05, font_size, DARK)

def add_card(slide, title, body, x, y, w, h,
             body_size=14):
    card = slide.shapes.add_shape(
        MSO_SHAPE.ROUNDED_RECTANGLE,
        Inches(x), Inches(y), Inches(w), Inches(h)
    )
    card.fill.solid()
    card.fill.fore_color.rgb = WHITE
    card.line.color.rgb = PALE
    add_text(slide, title, x + 0.18, y + 0.12,
             w - 0.36, 0.42, 17, BLUE, True)
    add_text(slide, body, x + 0.18, y + 0.62,
             w - 0.36, h - 0.72, body_size, DARK)

def add_image_contain(slide, path, x, y, w, h):
    p = Path(path)
    if not p.exists():
        return False
    with Image.open(p) as img:
        iw, ih = img.size
    scale = min(w / iw, h / ih)
    pw, ph = iw * scale, ih * scale
    px = x + (w - pw) / 2
    py = y + (h - ph) / 2
    slide.shapes.add_picture(
        str(p), Inches(px), Inches(py),
        width=Inches(pw), height=Inches(ph)
    )
    return True

# 1. TITLE
s = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(s, NAVY)
add_text(s, "DIGITAL REMITTANCE\nSYSTEM",
         0.9, 0.8, 11.5, 1.7, 37, WHITE, True)
add_text(s, "Database Implementation and Live Remittance Analytics",
         0.95, 2.7, 11.2, 0.5, 20,
         RGBColor(170, 220, 225))
add_text(s, "INSY 8311 — Advanced Oracle PL/SQL",
         0.95, 3.65, 10.5, 0.4, 18, WHITE)
add_text(s, "Pierrine Nsabimana  |  Student ID: 26283  |  Group D",
         0.95, 4.25, 11.5, 0.4, 17, WHITE)
add_text(s, "Instructor: Eric Maniraguha",
         0.95, 4.85, 10.5, 0.35, 16, WHITE)
add_text(s, "GitHub Repository:",
         0.95, 5.55, 2.0, 0.3, 12,
         RGBColor(170, 220, 225), True)
add_text(s,
         "github.com/Pierrine83/Pierrine_26283_DigitalRemittance",
         0.95, 5.9, 11.8, 0.35, 13, WHITE)
add_text(s, "December 2026",
         0.95, 6.65, 5, 0.3, 12,
         RGBColor(190, 205, 220))

# 2. PROBLEM
s = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(s)
add_header(s, "Problem Statement", 2)
add_text(s, "THE CHALLENGE", 0.85, 1.45, 4, 0.35,
         16, TEAL, True)
add_text(
    s,
    "Remittance pricing information can be difficult to compare across providers, corridors and time periods.",
    0.85, 2.0, 11.5, 1.2, 27, NAVY, True
)
add_bullets(s, [
    "Users need clearer information about remittance costs.",
    "Pricing data comes from many providers and transfer corridors.",
    "Large datasets require structured storage and reliable validation.",
    "Database access must be controlled and important activities audited."
], y=3.55, gap=0.68, font_size=18)

# 3. SOLUTION AND OBJECTIVES
s = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(s)
add_header(s, "Proposed Solution and Objectives", 3)
add_text(
    s,
    "Build an Oracle-based remittance information database with a live analytics dashboard.",
    0.85, 1.35, 11.6, 0.9, 23, BLUE, True
)
add_card(s, "Database solution",
         "Organize remittance information in a normalized relational database.\n\n"
         "Apply data validation, integrity constraints and reusable PL/SQL logic.",
         0.8, 2.65, 5.7, 2.6)
add_card(s, "Analytics innovation",
         "Use Python and Streamlit to connect to Oracle and explore remittance costs, "
         "compare providers and examine pricing information.",
         6.8, 2.65, 5.7, 2.6)
add_text(
    s,
    "The implemented prototype focuses on remittance information and analytics, not live money transfers.",
    0.9, 5.85, 11.5, 0.65, 16, TEAL, True
)

# 4. DATA AND DATABASE DESIGN
s = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(s)
add_header(s, "Data Source and Database Design", 4)
add_card(s, "World Bank datasource",
         "Remittance Prices Worldwide (RPW)\n"
         "Period: 2011–2025 Q3\n"
         "License: CC BY 4.0\n"
         "253,960 service observations\n"
         "507,920 price-tier records\n\n"
         "Original Excel dataset preserved in data/raw.",
         0.65, 1.35, 4.0, 4.8, 13)
add_text(s, "Entity Relationship Diagram",
         4.95, 1.3, 7.6, 0.4, 18, BLUE, True)
if not add_image_contain(
    s, "docs/design/erd.png", 4.75, 1.8, 7.95, 4.7
):
    add_text(s, "ERD image not found.",
             5.0, 2.5, 6, 0.5, 18, GREY)
add_text(
    s,
    "Design documentation: normalization, data dictionary, ERD and relational constraints.",
    0.85, 6.55, 11.8, 0.35, 13, GREY
)

# 5. BUSINESS PROCESS
s = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(s)
add_header(s, "Phase I — Business Process Modeling", 5)
add_text(
    s,
    "Digital Money Transfer and Transaction Processing",
    0.8, 1.15, 11.7, 0.45, 20, BLUE, True
)
if not add_image_contain(
    s, "docs/business_process/business_process_diagram.png",
    0.55, 1.7, 12.2, 4.95
):
    add_text(
        s,
        "Business process diagram image not found. "
        "Refer to docs/business_process/business_process_diagram.pdf.",
        0.9, 2.5, 11.5, 1.0, 18, GREY
    )
add_text(
    s,
    "The model defines actors, activities, decisions, validation and transaction review.",
    0.8, 6.7, 11.8, 0.3, 13, GREY
)

# 6. PL/SQL
s = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(s)
add_header(s, "PL/SQL Programming and Analytics", 6)
add_card(s, "Stored procedures",
         "PRC_ADD_PROVIDER\n"
         "PRC_UPDATE_OBSERVATION_ACCESS\n"
         "PRC_ADD_OBSERVATION_NOTE",
         0.7, 1.45, 3.9, 3.8)
add_card(s, "Functions and package",
         "FN_VALIDATE_CORRIDOR\n"
         "FN_GET_OBSERVATION_COST\n"
         "FN_GET_PROVIDER_AVG_COST\n\n"
         "PKG_PROVIDER_ANALYTICS",
         4.75, 1.45, 3.9, 3.8)
add_card(s, "Analytical processing",
         "Provider cost ranking\n"
         "Previous observation comparison\n"
         "Running average cost\n\n"
         "Bulk collection and tests",
         8.8, 1.45, 3.8, 3.8)
add_text(
    s,
    "Reusable PL/SQL components support consistent database operations and analytical processing.",
    0.9, 5.85, 11.6, 0.6, 17, BLUE, True
)

# 7. SECURITY, TRIGGERS AND AUDITING
s = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(s)
add_header(s, "Triggers, Security and Auditing", 7)
add_bullets(s, [
    "DML guard triggers restrict protected modifications on restricted days.",
    "Audit triggers record database activity and denied operations.",
    "PHASE6_READONLY is granted SELECT access to approved analytical views only.",
    "Denied INSERT, UPDATE and DELETE operations were tested and audit evidence captured.",
    "SQL injection prevention: use parameterized queries and avoid unsafe dynamic SQL.",
    "Static code inspection found no EXECUTE IMMEDIATE or DBMS_SQL usage."
], y=1.35, gap=0.78, font_size=17)
add_text(
    s,
    "The dashboard connects using a restricted read-only account and does not bypass database controls.",
    0.85, 6.35, 11.8, 0.45, 15, TEAL, True
)

# 8. LIVE INNOVATION
s = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(s)
add_header(s, "Innovation — Live Remittance Analytics Dashboard", 8)
add_text(
    s,
    "Python + Streamlit + python-oracledb",
    0.8, 1.15, 11.5, 0.4, 20, BLUE, True
)
if not add_image_contain(
    s, "screenshots/35_phase7_dashboard_overview.png",
    0.65, 1.75, 8.0, 4.8
):
    add_text(s, "Dashboard overview screenshot not found.",
             1.0, 2.5, 6.8, 0.8, 18, GREY)
add_card(s, "Live capabilities",
         "Remittance pricing overview\n\n"
         "Provider cost comparison\n\n"
         "Provider cost ranking\n\n"
         "Observation-level details\n\n"
         "Live Oracle view access",
         8.9, 1.9, 3.7, 4.1, 14)
add_text(
    s,
    "Live application connected to the Oracle project database.",
    0.85, 6.65, 11.6, 0.3, 14, TEAL, True
)

# 9. RESULTS AND DATA PIPELINE
s = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(s)
add_header(s, "Project Results and Data Pipeline", 9)
if not add_image_contain(
    s, "docs/pipeline/data_pipeline.png",
    0.45, 1.25, 7.4, 5.35
):
    add_text(
        s,
        "World Bank dataset → Data understanding → Design → Oracle → "
        "PL/SQL → Security → Analytics",
        0.8, 2.1, 6.7, 1.5, 19, BLUE, True
    )
add_card(s, "Project results",
         "253,960 observations loaded\n\n"
         "507,920 price-tier records\n\n"
         "Zero orphan records\n\n"
         "PL/SQL operations and analytics tested\n\n"
         "Security and audit controls demonstrated\n\n"
         "Live dashboard connected to Oracle",
         8.0, 1.45, 4.65, 4.85, 13)

# 10. CONCLUSION AND FUTURE WORK
s = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(s, NAVY)
add_text(s, "Conclusion and Future Work",
         0.8, 0.65, 11.8, 0.7, 30, WHITE, True)
add_text(s, "PROJECT ACHIEVEMENTS",
         0.9, 1.8, 5.5, 0.4, 17,
         RGBColor(100, 220, 210), True)
add_bullets(s, [
    "Structured and validated remittance pricing database.",
    "Relational design and reusable Oracle PL/SQL components.",
    "Database security, auditing and performance analysis.",
    "Live analytics dashboard for exploring remittance information."
], x=0.95, y=2.35, w=11.4, font_size=17, gap=0.7)
add_text(s, "FUTURE WORK",
         0.9, 5.35, 4.0, 0.35, 17,
         RGBColor(100, 220, 210), True)
add_text(
    s,
    "Extend analytical capabilities, improve user experience and consider "
    "future integration with operational remittance services.",
    0.9, 5.8, 11.5, 0.65, 17, WHITE
)
add_text(s, "THANK YOU",
         0.9, 6.75, 5.0, 0.4, 22,
         RGBColor(100, 220, 210), True)

output = Path(
    "docs/presentation/GrpD_26283_Pierrine_DigitalRemittance_presentation.pptx"
)
output.parent.mkdir(parents=True, exist_ok=True)
prs.save(output)

print(f"Presentation created: {output}")
print(f"Slides: {len(prs.slides)}")
