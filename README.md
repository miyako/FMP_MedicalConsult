# FMP_MedicalConsult

A 4D port of the Claris FileMaker sample app **「SOAP 相談記録表」**
(SOAP Consultation Record, app0119 by 株式会社Pepo), originally distributed at
<https://content.claris.com/jpapps/0119>.

The original is a counseling-record app with three screens: an assessment
sheet (アセスメントシート) per client, a consultation log (相談記録) written in
SOAP format (S/O/A/P), and an HTML export of a consultation record
(相談記録表のデータ出力).

## Running

Open `Project/FMP_MedicalConsult.4DProject` in 4D (developed and verified on
4D 21.2 LTS). On first launch, choose or create a data file inside `Data/`;
the app seeds itself from `Resources/sampleData.json` — the same 10 clients,
36 consultation records and 2 issue records shipped in the original `.fmp12`.

The main window is the consultant list (相談者一覧). Double-click a row (or
select it and press 編集) to open the assessment sheet, which also lists that
client's consultation records and issues. New/edit/delete are on the toolbar
and on each detail form. The export button on a consultation record writes a
printable `SOAP_YYYY-MM-DD_<id>.html` under `Data/Export/` and reveals it in
the Finder.

## Layout

```
Project/
  FMP_MedicalConsult.4DProject
  Sources/
    catalog.4DCatalog            # Consultant / Consultation / Issue / Setting
    Classes/                     # ORDA entities + formClass view models
    Forms/                       # ConsultantList, ConsultantDetail,
                                 # ConsultationDetail, IssueDetail
    Methods/                     # Start, EnsureSampleData, ExportConsultation,
                                 # NextConsultantNo, SafeText, SelfTest,
                                 # 4dcli capture helpers
    DatabaseMethods/onStartup.4dm
Resources/sampleData.json        # seed data extracted from the .fmp12
Data/                            # data file + Export/ output (git-ignored)
```

## Verification

* `Project/Sources/Methods/SelfTest.4dm` — headless smoke test; run with
  `tool4d --data Data/data.4DD --startup-method=SelfTest`. Prints
  `SELFTEST PASS` when every check succeeds.
* Form JSON validates against the 4D form schema (`tools/4dform/boon`).
* Runtime captures: `dialog_screenshot_with_data` with the `FormShotData`
  factory renders each form under the full 4D application.
