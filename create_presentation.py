from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE
from pptx.enum.dml import MSO_THEME_COLOR
from pathlib import Path

prs = Presentation()
prs.slide_width = Inches(13.333)
prs.slide_height = Inches(7.5)

# Theme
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
        MSO_SHAPE.RECTANGLE, 0, 0, prs.slide_width, prs.slide_height
    )
    shape.fill.solid()
    shape.fill.fore_color.rgb = color
    shape.line.fill.background()
    slide.shapes._spTree.remove(shape._element)
    slide.shapes._spTree.insert(2, shape._element)

def add_text(slide, text, x, y, w, h, size=18, color=DARK,
             bold=False, align=None):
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
    add_text(slide, title, 0.55, 0.28, 12.1, 0.55, 27, NAVY, True)
    line = slide.shapes.add_shape(
        MSO_SHAPE.RECTANGLE, Inches(0.6), Inches(0.95),
        Inches(1.2), Inches(0.06)
    )
    line.fill.solid()
    line.fill.fore_color.rgb = TEAL
    line.line.fill.background()
    add_text(slide, f"INSY 8311  |  DIGITAL REMITTANCE SYSTEM     •     {number}/10",
             0.6, 7.12, 12.1, 0.22, 9, GREY)

def add_bullets(slide, items, x=0.85, y=1.45, w=11.6,
                font_size=20, gap=0.75):
    for i, item in enumerate(items):
        yy = y + i * gap
        dot = slide.shapes.add_shape(
            MSO_SHAPE.OVAL, Inches(x), Inches(yy + 0.13),
            Inches(0.13), Inches(0.13)
        )
        dot.fill.solid()
        dot.fill.fore_color.rgb = TEAL
        dot.line.fill.background()
        add_text(slide, item, x + 0.3, yy, w - 0.3, gap - 0.05,
                 font_size, DARK)

def add_card(slide, title, body, x, y, w, h):
    card = slide.shapes.add_shape(
        MSO_SHAPE.ROUNDED_RECTANGLE, Inches(x), Inches(y),
        Inches(w), Inches(h)
    )
    card.fill.solid()
    card.fill.fore_color.rgb = WHITE
    card.line.color.rgb = PALE
    add_text(slide, title, x + 0.18, y + 0.16, w - 0.36, 0.4,
             17, BLUE, True)
    add_text(slide, body, x + 0.18, y + 0.65, w - 0.36, h - 0.8,
             13, DARK)

def add_image_if_exists(slide, path, x, y, w, h):
    p = Path(path)
    if p.exists():
        slide.shapes.add_picture(str(p), Inches(x), Inches(y),
                                 width=Inches(w), height=Inches(h))
        return True
    return False

# 1. Title
s = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(s, NAVY)
add_text(s, "DIGITAL REMITTANCE\nSYSTEM", 0.9, 1.25, 11.5, 1.8,
         36, WHITE, True)
add_text(s, "Database Implementation and Live Remittance Analytics",
         0.95, 3.25, 11.2, 0.55, 21, RGBColor(170, 220, 225))
add_text(s, "INSY 8311 — Advanced Oracle PL/SQL", 0.95, 4.45,
         10.5, 0.4, 18, WHITE)
add_text(s, "Pierrine Nsabimana  |  Student ID: 26283  |  Group D",
         0.95, 5.05, 11, 0.4, 17, WHITE)
add_text(s, "December 2026", 0.95, 6.55, 5, 0.3, 12,
         RGBColor(190, 205, 220))

# 2. Problem and objectives
s = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(s)
add_header(s, "Problem Statement and Project Objectives", 2)
add_text(s, "THE CHALLENGE", 0.8, 1.35, 4, 0.35, 15, TEAL, True)
add_text(s, "Remittance pricing information can be difficult to compare across providers, corridors and time periods.",
         0.8, 1.8, 5.4, 1.5, 23, NAVY, True)
add_card(s, "Project objectives",
         "• Organize remittance pricing data in a relational database\n"
         "• Apply data validation and integrity constraints\n"
         "• Implement reusable PL/SQL operations and analytics\n"
         "• Enforce security, auditing and access controls\n"
         "• Present insights through an interactive dashboard",
         6.6, 1.4, 5.8, 4.5)
add_text(s, "Project scope: a database and analytics prototype — not a production payment or wallet-processing application.",
         0.85, 6.25, 11.7, 0.55, 15, BLUE, True)

# 3. Dataset
s = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(s)
add_header(s, "Data Source and Data Understanding", 3)
add_card(s, "Selected datasource",
         "World Bank — Remittance Prices Worldwide (RPW)\n\n"
         "Source: World Bank Data Catalog\n"
         "License: Creative Commons Attribution 4.0 (CC BY 4.0)\n"
         "Dataset period: 2011–2025 Q3",
         0.75, 1.45, 5.8, 3.7)
add_card(s, "Dataset scale",
         "253,960 service observations\n\n"
         "507,920 price-tier records\n\n"
         "Data was staged, cleaned, validated and loaded into Oracle.",
         6.8, 1.45, 5.7, 3.7)
add_text(s, "The original Excel source is preserved in data/raw; processed data and quality evidence are maintained separately.",
         0.9, 5.65, 11.5, 0.75, 17, DARK)

# 4. Business process
s = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(s)
add_header(s, "Phase I — Business Process Modeling", 4)
add_text(s, "Digital Money Transfer and Transaction Processing",
         0.85, 1.35, 11.5, 0.55, 23, BLUE, True)
add_bullets(s, [
    "The process begins when a sender initiates a transfer request.",
    "The system validates transaction information and performs risk checks.",
    "Flagged transactions are directed for authorized review.",
    "Approved transactions proceed through the defined processing workflow.",
    "The process also models institutional bill-payment scenarios."
], y=2.05, gap=0.78, font_size=18)
add_text(s, "The business process model establishes the actors, decisions and sequence of activities for the system design.",
         0.85, 6.2, 11.5, 0.5, 15, GREY)

# 5. Database design
s = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(s)
add_header(s, "Phase II — Database Design", 5)
add_text(s, "Relational design and normalization organize the source data into related entities.",
         0.8, 1.25, 11.7, 0.55, 18, DARK)
if not add_image_if_exists(s, "docs/design/erd.png", 0.65, 1.9, 8.2, 4.75):
    add_card(s, "Core entities",
             "Country • Period • Provider • Corridor\n"
             "Service Observation • Price Tier\n"
             "Payment Instrument • Product\n"
             "Observation Note and related tables",
             0.8, 2.0, 7.4, 3.7)
add_card(s, "Design deliverables",
         "• Normalization documentation\n"
         "• Entity Relationship Diagram\n"
         "• Data dictionary\n"
         "• Constraints and indexes",
         9.05, 2.2, 3.5, 3.5)

# 6. Oracle implementation
s = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(s)
add_header(s, "Phases III–IV — Oracle Implementation", 6)
add_card(s, "Oracle environment",
         "Oracle Database XE 21c\n"
         "PDB: GROUPD_26283_PIERRINE_DR_DB\n"
         "Main schema: PIERRINE_ADMIN",
         0.75, 1.55, 5.7, 2.5)
add_card(s, "Implementation activities",
         "• PDB, users and tablespaces setup\n"
         "• Staging table creation and data loading\n"
         "• Data cleaning and transformation\n"
         "• Relational tables, constraints and indexes\n"
         "• Views and validation queries",
         6.8, 1.55, 5.7, 3.6)
add_text(s, "Final validation: 253,960 observations, 507,920 price tiers and zero orphan records.",
         0.9, 5.75, 11.6, 0.7, 19, TEAL, True)

# 7. PL/SQL
s = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(s)
add_header(s, "Phase V — PL/SQL Programming and Analytics", 7)
add_card(s, "Stored procedures",
         "PRC_ADD_PROVIDER\n"
         "PRC_UPDATE_OBSERVATION_ACCESS\n"
         "PRC_ADD_OBSERVATION_NOTE",
         0.75, 1.45, 3.85, 3.6)
add_card(s, "Functions and package",
         "FN_VALIDATE_CORRIDOR\n"
         "FN_GET_OBSERVATION_COST\n"
         "FN_GET_PROVIDER_AVG_COST\n\n"
         "PKG_PROVIDER_ANALYTICS",
         4.75, 1.45, 3.85, 3.6)
add_card(s, "Analytical queries",
         "Provider cost ranking\n"
         "Previous observation comparison\n"
         "Running average cost\n\n"
         "Positive and negative tests",
         8.75, 1.45, 3.85, 3.6)
add_text(s, "Reusable PL/SQL logic supports consistent database operations and analytical processing.",
         0.9, 5.75, 11.6, 0.6, 17, BLUE, True)

# 8. Security and performance
s = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(s)
add_header(s, "Phase VI — Security, Auditing and Performance", 8)
add_bullets(s, [
    "DML guard triggers restrict protected data modifications on restricted days.",
    "Audit triggers record database activity in the audit log.",
    "PHASE6_READONLY has SELECT access to approved analytical views.",
    "Denied DML operations and audit evidence were tested.",
    "SQL Trace and TKPROF were used to examine query performance."
], y=1.45, gap=0.88, font_size=18)
add_text(s, "Security principle: the dashboard uses restricted read-only access and does not bypass database controls.",
         0.85, 6.15, 11.7, 0.6, 16, TEAL, True)

# 9. Innovation dashboard
s = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(s)
add_header(s, "Phase VII — Live Remittance Analytics Dashboard", 9)
add_text(s, "Python + Streamlit + python-oracledb",
         0.8, 1.25, 11.5, 0.45, 21, BLUE, True)
if not add_image_if_exists(s, "screenshots/35_phase7_dashboard_overview.png",
                           0.75, 1.9, 7.7, 4.5):
    add_card(s, "Dashboard capabilities",
             "• Remittance pricing overview\n"
             "• Provider cost comparisons\n"
             "• Provider cost rankings\n"
             "• Observation-level details",
             0.8, 2.0, 7.4, 3.6)
add_card(s, "Technology and access",
         "Python\nStreamlit\npython-oracledb\n\n"
         "Oracle read-only account\n"
         "Schema-qualified analytical views",
         8.8, 2.1, 3.7, 3.6)
add_text(s, "The dashboard presents insights from the project database; it does not execute real money transfers.",
         0.85, 6.55, 11.6, 0.35, 13, GREY)

# 10. Pipeline and conclusion
s = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(s)
add_header(s, "Data Pipeline, Results and Conclusion", 10)
if not add_image_if_exists(s, "docs/pipeline/data_pipeline.png",
                           0.65, 1.35, 7.0, 4.8):
    add_text(s, "Dataset → Data understanding → Database design → Oracle → PL/SQL → Security → Dashboard",
             0.8, 2.2, 6.5, 1.5, 21, BLUE, True)
add_card(s, "Project outcomes",
         "• Structured and validated remittance dataset\n"
         "• Relational Oracle database\n"
         "• Reusable PL/SQL operations and analytics\n"
         "• Security and audit controls\n"
         "• Working live analytics dashboard\n\n"
         "Future work: extend analytics and usability while maintaining database security.",
         7.9, 1.65, 4.7, 4.4)
add_text(s, "Thank you", 0.85, 6.35, 5, 0.45, 25, TEAL, True)

output = Path("docs/presentation/GrpD_26283_Pierrine_DigitalRemittance_presentation.pptx")
prs.save(output)
print(f"Presentation created: {output}")
print(f"Slides: {len(prs.slides)}")
