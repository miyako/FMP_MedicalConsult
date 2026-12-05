#!/usr/bin/env python3
"""Generates the .4DForm files for the FMP_MedicalConsult port.

Run from the repository root:  python3 scripts/gen_forms.py
"""
import json, os

ROOT = os.path.join(os.path.dirname(__file__), "..", "Project", "Sources", "Forms")

def base(title, method=None, formClass=None, events=None, dest="detailScreen",
         w=0, h=0, minW=0, minH=0, sizingX="variable", sizingY="variable",
         colorScheme="light", pages=None):
    d = {
        "$4d": {"version": "1", "kind": "form"},
        "windowSizingX": sizingX,
        "windowSizingY": sizingY,
        "windowMinWidth": minW,
        "windowMinHeight": minH,
        "windowMaxWidth": 32767,
        "windowMaxHeight": 32767,
        "rightMargin": 16,
        "bottomMargin": 16,
        "events": events or ["onLoad"],
        "windowTitle": title,
        "destination": dest,
        "colorScheme": colorScheme,
        "geometryStamp": 1,
        "pages": pages if pages is not None else [{"objects": {}}, {"objects": {}}],
    }
    if method:
        d["method"] = method
    if formClass:
        d["formClass"] = formClass
    return d

def text(name, x, y, t, w=120, h=20, size=12, bold=False, color=None):
    o = {"type": "text", "left": x, "top": y, "width": w, "height": h,
         "text": t, "fontSize": size}
    if bold: o["fontBold"] = True
    if color: o["fontColor"] = color
    return (name, o)

def inp(name, x, y, w, h, ds, hint=None, multiline=False, enterable=True,
        datefmt=None, timefmt=None, method=None, events=None, choices=None,
        combo=False, disabled=False):
    o = {"type": "combo" if combo else "input",
         "left": x, "top": y, "width": w, "height": h,
         "dataSource": ds, "enterable": enterable}
    if hint: o["dataSourceTypeHint"] = hint
    if multiline:
        o["multiline"] = "yes"
        o["wordwrap"] = "normal"
    if datefmt: o["dateFormat"] = datefmt
    if timefmt: o["timeFormat"] = timefmt
    if choices is not None:
        o["choiceList"] = choices
        if not combo:
            o["saveAs"] = "value"
    if combo and choices is not None:
        o["choiceList"] = choices
    if method:
        o["method"] = method
    if events:
        o["events"] = events
    if disabled:
        o["enterable"] = False
        o["focusable"] = False
        o["hideFocusRing"] = True
    return (name, o)

def btn(name, x, y, w, label, method, h=26):
    return (name, {"type": "button", "left": x, "top": y, "width": w,
                   "height": h, "text": label,
                   "method": method, "events": ["onClick"]})

def lb(name, x, y, w, h, ds, cols, current=None, sel_events=None):
    o = {"type": "listbox", "left": x, "top": y, "width": w, "height": h,
         "dataSource": ds, "listboxType": "collection",
         "selectionMode": "single",
         "resizingMode": "legacy", "rowHeight": "26px",
         "verticalAlign": "middle", "scrollbarHorizontal": "hidden",
         "columns": cols}
    if current:
        o["currentItemSource"] = current
    if sel_events:
        o["events"] = sel_events
    return (name, o)

def col(name, ds, width, header, minw=None, hint=None, multiline=False):
    c = {"name": name, "dataSource": ds, "width": width,
         "minWidth": minw or width, "truncateMode": "none",
         "header": {"name": "h_" + name, "text": header}}
    if hint: c["dataSourceTypeHint"] = hint
    if multiline:
        c["wordwrap"] = "normal"
        c["enterable"] = False
    else:
        c["enterable"] = False
    return c

def rect(name, x, y, w, h, color="#E8EEF5"):
    return (name, {"type": "rectangle", "left": x, "top": y, "width": w,
                   "height": h, "fillColor": color})

def group(name, x, y, w, h, title):
    return (name, {"type": "groupBox", "left": x, "top": y, "width": w,
                   "height": h, "text": title})

def write(form, page0, pages):
    path = os.path.join(ROOT, form, "form.4DForm")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    d = base(**FORMS[form]["meta"])
    d["pages"] = [{"objects": page0}] + pages
    with open(path, "w", encoding="utf-8") as f:
        json.dump(d, f, ensure_ascii=False, indent=2)
    os.makedirs(os.path.join(ROOT, form, "ObjectMethods"), exist_ok=True)
    for m in FORMS[form].get("objmethods", {}):
        with open(os.path.join(ROOT, form, "ObjectMethods", m + ".4dm"), "w", encoding="utf-8") as f:
            f.write(FORMS[form]["objmethods"][m])
    if FORMS[form].get("method"):
        with open(os.path.join(ROOT, form, "method.4dm"), "w", encoding="utf-8") as f:
            f.write(FORMS[form]["method"])

FORMS = {}

# ---------------------------------------------------------------- ConsultantList
FORMS["ConsultantList"] = {
 "meta": dict(title="相談者一覧", formClass="ConsultantListForm",
             events=["onLoad","onValidate","onClick","onDoubleClick","onTimer","onSelectionChange","onDataChange"],
             method="method.4dm"),
 "objmethods": {
   "Input": """// Search field - debounce via timer, like the original keyword search.
var $event:=FORM Event
Case of
	: ($event.code=On After Keystroke)
		SET TIMER(0)
		Form.search:=Get edited text
		SET TIMER(Form.delaySearch)
End case
""",
   "bSearch": """Form.loadConsultants()
""",
   "bNew": """Form.onNew()
""",
   "bEdit": """Form.onEdit()
""",
   "bDelete": """Form.onRemove()
""",
 },
 "method": """var $event:=FORM Event
Case of
	: ($event.code=On Load)
		SET WINDOW TITLE("SOAP 相談記録表")
		LISTBOX SELECT ROWS(*; "lbConsultants"; Form.consultants.slice(0; 1); lk replace selection)
		OBJECT SET ENABLED(*; "bEdit"; Form.selected#Null)
		OBJECT SET ENABLED(*; "bDelete"; Form.selected#Null)

	: ($event.code=On Selection Change)
		If ($event.objectName="lbConsultants")
			OBJECT SET ENABLED(*; "bEdit"; Form.selected#Null)
			OBJECT SET ENABLED(*; "bDelete"; Form.selected#Null)
		End if

	: ($event.code=On Double Clicked)
		If ($event.objectName="lbConsultants")
			Form.onEdit()
		End if

	: ($event.code=On Timer)
		SET TIMER(0)
		Form.loadConsultants()
		LISTBOX SELECT ROWS(*; "lbConsultants"; Form.consultants.slice(0; 1); lk replace selection)
End case
""",
}

page0 = dict(objects=dict([
    rect("bg", 0, 0, 780, 540, "#F5F7FA"),
    text("lblTitle", 20, 14, "相談者一覧", 200, 24, 16, True),
    text("lblSearch", 20, 46, "検索:", 60, 20),
    inp("Input", 80, 44, 220, 24, "Form.search", "text",
        method="ObjectMethods/Input.4dm", events=["onAfterKeystroke"]),
    btn("bSearch", 310, 42, 70, "検索", "ObjectMethods/bSearch.4dm"),
    btn("bNew", 640, 14, 60, "新規", "ObjectMethods/bNew.4dm"),
    btn("bEdit", 706, 14, 60, "編集", "ObjectMethods/bEdit.4dm"),
    btn("bDelete", 640, 46, 60, "削除", "ObjectMethods/bDelete.4dm"),
]))
page1 = dict(objects=dict([
    lb("lbConsultants", 20, 80, 740, 440, "Form.consultants", [
        col("no", "This.consultantNo", 70, "ID", 70),
        col("name", "This.name", 170, "氏名", 120),
        col("kana", "This.nameKana", 170, "氏名かな", 120),
        col("age", "This.age", 50, "年齢", 50, "integer"),
        col("gender", "This.gender", 50, "性別", 50),
        col("tel", "This.tel", 150, "電話番号", 110),
    ], current="Form.selected"),
]))
write("ConsultantList", page0["objects"], [page1])

# ---------------------------------------------------------------- ConsultantDetail
consultant_page1 = []
def field_row(objs, y, label, prop, w=200, hint=None, fmt=None, x=170, lw=140):
    objs.append(text("l_"+prop, x-lw, y+3, label, lw, 20))
    o = inp("i_"+prop, x, y, w, 24, "Form."+prop, hint, datefmt=fmt)
    objs.append(o)

p1 = []
field_row(p1, 60,  "相談者ID", "consultantNo", 80, "integer", x=170)
p1.append(inp("i_consultantNo2", 0, 0, 0, 0, "Form.consultantNo")) # placeholder removed below
p1.pop()
# make consultantNo read-only: replace enterable
p1[1][1]["enterable"]=False; p1[1][1]["focusable"]=False; p1[1][1]["hideFocusRing"]=True
field_row(p1, 92,  "氏名", "name")
field_row(p1, 124, "氏名かな", "nameKana")
field_row(p1, 156, "生年月日", "birthDate", 130, "date", "systemShort")
field_row(p1, 188, "年齢", "age", 80, "integer")
field_row(p1, 220, "性別", "gender", 80)
field_row(p1, 252, "電話番号", "tel", 160)
field_row(p1, 284, "郵便番号", "postalCode", 100)
field_row(p1, 316, "住所", "address", 420)
field_row(p1, 348, "受付日", "receptionDate", 130, "date", "systemShort")
field_row(p1, 380, "担当者", "staff", 120)
field_row(p1, 412, "当初相談経路", "route", 120)
field_row(p1, 444, "主訴", "chiefComplaint", 420)
p1.append(text("l_topics", 30, 480, "相談内容", 140, 20))
p1.append(inp("i_topics", 170, 478, 560, 90, "Form.consultationTopics", "text", multiline=True))
p1.append(text("l_dup", 30, 578, "氏名（重複検索用）", 140, 20))
p1.append(inp("i_dup", 170, 576, 200, 24, "Form.duplicateNameSearch", "text"))
consultant_page1 = dict(objects=dict(p1))

# page2 assessment
p2 = []
p2.append(group("g_family", 20, 56, 480, 210, "家族状況"))
field_row(p2, 92,  "婚姻状況", "familyMarital", 140, x=50)
field_row(p2, 124, "子ども有無", "familyChildren", 100, x=50)
field_row(p2, 156, "子ども扶養", "familyDependents", 100, x=50)
p2.append(text("l_famdetail", 50, 190, "詳細", 100, 20))
p2.append(inp("i_famdetail", 150, 188, 330, 70, "Form.familyDetail", "text", multiline=True))
p2.append(group("g_econ", 520, 56, 480, 210, "経済状況"))
field_row(p2, 92,  "世帯収入", "economyHouseholdIncome", 200, x=550)
field_row(p2, 124, "本人収入有無", "economySelfIncome", 100, x=550)
field_row(p2, 156, "収入種類", "economyIncomeType", 160, x=550)
p2.append(text("l_incmon", 550, 190, "月額", 60, 20))
p2.append(inp("i_incmon", 610, 188, 300, 70, "Form.economyIncomeMonthly", "text", multiline=True))
field_row(p2, 268, "債務有無", "economyDebt", 100, x=550)
p2.append(text("l_debt", 550, 300, "債務詳細", 80, 20))
p2.append(inp("i_debt", 630, 298, 280, 60, "Form.economyDebtDetail", "text", multiline=True))
p2.append(group("g_job", 20, 280, 480, 190, "職業"))
field_row(p2, 316, "就労状況", "jobStatus", 200, x=50)
field_row(p2, 348, "職業", "occupation", 200, x=50)
field_row(p2, 380, "業務内容", "jobDuties", 200, x=50)
field_row(p2, 412, "雇用形態", "employmentType", 160, x=50)
field_row(p2, 444, "勤務期間(年)", "workYears", 80, "integer", x=50)
field_row(p2, 444, "勤務期間(月)", "workMonths", 80, "integer", x=200)
p2.append(group("g_urg", 520, 280, 480, 130, "緊急支援"))
field_row(p2, 316, "必要性有無", "urgentNeeded", 100, x=550)
p2.append(text("l_urgdet", 550, 348, "詳細", 60, 20))
p2.append(inp("i_urgdet", 610, 346, 300, 60, "Form.urgentDetail", "text", multiline=True))
p2.append(group("g_health", 20, 490, 980, 130, "健康・その他"))
p2.append(text("l_health", 50, 522, "健康特記事項", 100, 20))
p2.append(inp("i_health", 150, 520, 560, 90, "Form.healthNotes", "text", multiline=True))
p2.append(text("l_issuenote", 730, 522, "課題備考", 80, 20))
p2.append(inp("i_issuenote", 810, 520, 170, 90, "Form.issueNotes", "text", multiline=True))
consultant_page2 = dict(objects=dict(p2))

# page3 consultations
p3 = []
p3.append(lb("lbConsultations", 20, 56, 960, 480, "Form.consultations", [
    col("date", "This.consultDate", 100, "日付", 100, "date"),
    col("time", "This.startTime", 80, "時刻", 80, "time"),
    col("format", "This.format", 70, "形態", 70),
    col("staff", "This.staff", 90, "担当者", 90),
    col("soapS", "This.soapS", 140, "S", 100),
    col("soapO", "This.soapO", 140, "O", 100),
    col("soapA", "This.soapA", 140, "A", 100),
    col("soapP", "This.soapP", 140, "P", 100),
    col("content", "This.content", 200, "内容", 140, None, True),
], current="Form.selectedConsultation"))
p3 += [
    btn("bNewConsultation", 20, 550, 110, "新規記録", "ObjectMethods/bNewConsultation.4dm"),
    btn("bEditConsultation", 140, 550, 80, "編集", "ObjectMethods/bEditConsultation.4dm"),
    btn("bDeleteConsultation", 230, 550, 80, "削除", "ObjectMethods/bDeleteConsultation.4dm"),
    btn("bExportConsultation", 320, 550, 110, "記録表を出力", "ObjectMethods/bExportConsultation.4dm"),
]
consultant_page3 = dict(objects=dict(p3))

# page4 issues
p4 = []
p4.append(lb("lbIssues", 20, 56, 960, 480, "Form.issues", [
    col("issue", "This.issue", 220, "課題", 160),
    col("plan", "This.plan", 220, "プラン", 160),
    col("detail", "This.detail", 220, "詳細", 160),
    col("note", "This.note", 220, "備考", 160),
], current="Form.selectedIssue"))
p4 += [
    btn("bNewIssue", 20, 550, 110, "新規課題", "ObjectMethods/bNewIssue.4dm"),
    btn("bEditIssue", 140, 550, 80, "編集", "ObjectMethods/bEditIssue.4dm"),
    btn("bDeleteIssue", 230, 550, 80, "削除", "ObjectMethods/bDeleteIssue.4dm"),
]
consultant_page4 = dict(objects=dict(p4))

# page0: tab + bottom buttons (shared)
p0 = []
p0.append(("tabMain",{"type":"tab","left":20,"top":10,"width":560,"height":28,
           "labels":["基本情報","アセスメント","相談記録","課題"],
           "action":"gotoPage"}))
p0.append(text("t_consultantNo", 600, 14, "相談者ID: ", 90, 20))
p0.append(inp("i_no_display", 690, 12, 60, 24, "Form.consultantNo", "integer",
              enterable=False, disabled=True))
p0 += [
    btn("bSave", 820, 620, 80, "保存", "ObjectMethods/bSave.4dm"),
    btn("bClose", 908, 620, 72, "閉じる", "ObjectMethods/bClose.4dm"),
]
consultant_page0 = dict(objects=dict(p0))

FORMS["ConsultantDetail"] = {
 "meta": dict(title="アセスメントシート", formClass="ConsultantDetailForm",
             events=["onLoad","onValidate","onClick","onDoubleClick","onSelectionChange","onPageChange"],
             method="method.4dm", minW=1000, minH=680),
 "objmethods": {
   "bSave": "Form.save()\n",
   "bClose": "Form.close()\n",
   "bNewConsultation": "Form.onNewConsultation()\n",
   "bEditConsultation": "Form.onEditConsultation()\n",
   "bDeleteConsultation": "Form.onRemoveConsultation()\n",
   "bExportConsultation": "Form.onExportConsultation()\n",
   "bNewIssue": "Form.onNewIssue()\n",
   "bEditIssue": "Form.onEditIssue()\n",
   "bDeleteIssue": "Form.onRemoveIssue()\n",
 },
 "method": """var $event:=FORM Event
Case of
	: ($event.code=On Load)
		SET WINDOW TITLE("アセスメントシート")
		OBJECT SET ENABLED(*; "bEditConsultation"; Form.selectedConsultation#Null)
		OBJECT SET ENABLED(*; "bDeleteConsultation"; Form.selectedConsultation#Null)
		OBJECT SET ENABLED(*; "bExportConsultation"; Form.selectedConsultation#Null)
		OBJECT SET ENABLED(*; "bEditIssue"; Form.selectedIssue#Null)
		OBJECT SET ENABLED(*; "bDeleteIssue"; Form.selectedIssue#Null)

	: ($event.code=On Selection Change)
		Case of
			: ($event.objectName="lbConsultations")
				OBJECT SET ENABLED(*; "bEditConsultation"; Form.selectedConsultation#Null)
				OBJECT SET ENABLED(*; "bDeleteConsultation"; Form.selectedConsultation#Null)
				OBJECT SET ENABLED(*; "bExportConsultation"; Form.selectedConsultation#Null)
			: ($event.objectName="lbIssues")
				OBJECT SET ENABLED(*; "bEditIssue"; Form.selectedIssue#Null)
				OBJECT SET ENABLED(*; "bDeleteIssue"; Form.selectedIssue#Null)
		End case

	: ($event.code=On Double Clicked)
		Case of
			: ($event.objectName="lbConsultations")
				Form.onEditConsultation()
			: ($event.objectName="lbIssues")
				Form.onEditIssue()
		End case
End case
""",
}
write("ConsultantDetail", consultant_page0["objects"], [consultant_page1, consultant_page2, consultant_page3, consultant_page4])

# ---------------------------------------------------------------- ConsultationDetail
STAFF = ["山田","加藤","佐々木","酒井","里村","太田","小田","小池","吉田","菊池"]
FORMAT = ["来所","電話","同行"]

p0 = dict(objects=dict([
    text("t_who", 20, 12, "", 500, 20, 12, True, "#33475B"),
    btn("bSave", 560, 560, 80, "保存", "ObjectMethods/bSave.4dm"),
    btn("bExport", 450, 560, 100, "記録表を出力", "ObjectMethods/bExport.4dm"),
    btn("bClose", 648, 560, 72, "閉じる", "ObjectMethods/bClose.4dm"),
]))
p0["objects"]["t_who"] = dict(p0["objects"]["t_who"])

p1 = []
p1.append(text("l_date", 20, 52, "日付", 80, 20))
p1.append(inp("i_date", 100, 50, 130, 24, "Form.consultDate", "date", datefmt="systemShort"))
p1.append(text("l_time", 250, 52, "開始時刻", 80, 20))
p1.append(inp("i_time", 330, 50, 100, 24, "Form.startTime", "time", timefmt="HH_MM"))
p1.append(text("l_format", 450, 52, "形態", 60, 20))
p1.append(inp("i_format", 510, 50, 90, 24, "Form.format", choices=FORMAT))
p1.append(text("l_staff", 20, 84, "担当者", 80, 20))
p1.append(inp("i_staff", 100, 82, 140, 24, "Form.staff", combo=True, choices=STAFF))
p1.append(text("l_content", 20, 116, "内容", 80, 20))
p1.append(inp("i_content", 100, 114, 600, 110, "Form.content", "text", multiline=True))
# SOAP section
p1 += [
    rect("soapBg", 20, 236, 700, 320, "#FBFCFE"),
    text("t_soap", 30, 242, "SOAP", 80, 20, 13, True),
    text("l_s", 30, 270, "S（Subjective）", 160, 20),
    inp("i_soapS", 30, 292, 680, 60, "Form.soapS", "text", multiline=True),
    text("l_o", 30, 358, "O（Objective）", 160, 20),
    inp("i_soapO", 30, 380, 680, 60, "Form.soapO", "text", multiline=True),
    text("l_a", 30, 446, "A（Assessment）", 160, 20),
    inp("i_soapA", 30, 468, 680, 60, "Form.soapA", "text", multiline=True),
    text("l_p", 30, 534, "P（Plan）", 160, 20),
    inp("i_soapP", 30, 556, 680, 60, "Form.soapP", "text", multiline=True),
]
# move buttons: they were placed y560 overlapping soapP; reposition in p0 already at 560 -- conflict.
# Instead put buttons on page0 bottom area y=620? Form is 640 high; adjust below.
consultation_page0 = dict(objects=dict(p0["objects"]))
consultation_page1 = dict(objects=dict(p1))

FORMS["ConsultationDetail"] = {
 "meta": dict(title="相談記録", formClass="ConsultationDetailForm",
             events=["onLoad","onValidate","onClick"],
             method="method.4dm", minW=740, minH=640),
 "objmethods": {
   "bSave": "Form.save()\n",
   "bClose": "Form.close()\n",
   "bExport": "Form.onExport()\n",
 },
 "method": """var $event:=FORM Event
Case of
	: ($event.code=On Load)
		SET WINDOW TITLE("相談記録")
		If (Form.consultantName#"")
			OBJECT SET TITLE(*; "t_who"; Form.consultantName)
		End if
End case
""",
}
# fix button positions: put them on page0 at y=560 is inside soap area; move form taller
# simplest: place buttons at bottom y=600 on page0 (shared) -- but page1 content ends 616.
# Rebuild page0 buttons at y=620? window minH 640 -> bottom margin 16 -> content to 624.
# soapP input ends at 616; overlap. Shift soap block up is complex; instead enlarge form to 700
# and put buttons y=660 on page0.
consultation_page0["objects"]["bSave"]["top"]=660
consultation_page0["objects"]["bExport"]["top"]=660
consultation_page0["objects"]["bClose"]["top"]=660
FORMS["ConsultationDetail"]["meta"]["minH"]=720
write("ConsultationDetail", consultation_page0["objects"], [consultation_page1])

# ---------------------------------------------------------------- IssueDetail
p0 = dict(objects=dict([
    text("t_who", 20, 12, "", 400, 20, 12, True, "#33475B"),
    btn("bSave", 420, 360, 80, "保存", "ObjectMethods/bSave.4dm"),
    btn("bClose", 508, 360, 72, "閉じる", "ObjectMethods/bClose.4dm"),
]))
p1 = []
p1.append(text("l_issue", 20, 50, "課題", 80, 20))
p1.append(inp("i_issue", 100, 48, 560, 70, "Form.issue", "text", multiline=True))
p1.append(text("l_plan", 20, 126, "プラン", 80, 20))
p1.append(inp("i_plan", 100, 124, 560, 70, "Form.plan", "text", multiline=True))
p1.append(text("l_detail", 20, 202, "詳細", 80, 20))
p1.append(inp("i_detail", 100, 200, 560, 70, "Form.detail", "text", multiline=True))
p1.append(text("l_note", 20, 278, "備考", 80, 20))
p1.append(inp("i_note", 100, 276, 560, 70, "Form.note", "text", multiline=True))
issue_page0 = dict(objects=dict(p0["objects"]))
issue_page1 = dict(objects=dict(p1))

FORMS["IssueDetail"] = {
 "meta": dict(title="課題", formClass="IssueDetailForm",
             events=["onLoad","onValidate","onClick"],
             method="method.4dm", minW=700, minH=460),
 "objmethods": {
   "bSave": "Form.save()\n",
   "bClose": "Form.close()\n",
 },
 "method": """var $event:=FORM Event
Case of
	: ($event.code=On Load)
		SET WINDOW TITLE("課題")
		If (Form.consultantName#"")
			OBJECT SET TITLE(*; "t_who"; Form.consultantName)
		End if
End case
""",
}
write("IssueDetail", issue_page0["objects"], [issue_page1])
