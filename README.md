# PRC Insights

An analytical dashboard for [ABAP Processing Center](https://github.com/brandeis-consulting/abap-prc) (ABAP-PRC). It shows, for every process you run on the framework: how many are open or failed, how long they take, where they fail, and what the runs did.

- **Works with any process.** Nothing is configured per process. Whatever ABAP-PRC records shows up.
- **No change to ABAP-PRC.** It reads only the three views the framework releases.
- **SAP standard only.** CDS views and SAP Fiori elements. No ABAP class, no custom UI5 code.

![Processing Center Overview](docs/img/01-overview-page.jpg)

![Analyze Processes](docs/img/03-analyze-processes.jpg)

The screenshots show example data from a demo process.

This is an independent community project, not part of ABAP-PRC.

## Install

You need ABAP-PRC 1.0.0 and [abapGit](https://abapgit.org).

1. **Pull.** In abapGit choose **New Online**, enter `https://github.com/weiserman/abap-prc-insights` and a package (for example `$ZPRC_INSIGHTS`), then **Pull**.
2. **Activate the service.** Check that the OData V2 service binding `ZUI_PRC_INS_OVERVIEW_O2` is published.
3. **Add the tiles.** Create the launchpad content with the [launchpad setup guide](docs/launchpad-setup/launchpad-setup-guide.md). abapGit cannot transport launchpad catalogs, so this step is manual.

That is all. The dashboard fills itself from the processes that exist in your system.

Tested on S/4HANA 2025 (SAP_BASIS 816, SAPUI5 1.136). The apps also ran against SAPUI5 1.120, the version line of S/4HANA 2023. Not tested yet: an S/4HANA 2023 backend, and a pull of this repository into a second system. Please open an issue if a step fails.

## What you get

**Processing Center Overview**, an overview page with eleven cards and three filters (process type, start date, status):

| Group | Cards |
|---|---|
| Processes | Open Processes, Processes by Type, Processes Needing Attention, New Processes, Age of Open Processes, Processing Time |
| Steps | Step Duration, Steps Performed, Most Frequent Errors |
| Runs | Processing Runs, Latest Runs |

A click on a card opens one of three analysis pages with visual filters, a chart and a table: **Analyze Processes**, **Analyze Process Steps** and **Analyze Processing Runs**.

Users see only the processes they are allowed to see in ABAP-PRC itself: the access controls inherit from the framework's views.

## How it works

ABAP-PRC stores what it needs to run a process. The dashboard derives the rest in CDS:

- **Status:** completed (state `FINISHED`), failed (last step in error and automatic retries used up), retrying (last step in error), waiting (not to be processed before a future time), otherwise in progress.
- **Processing time:** from creation to the last change, for completed processes. For open processes the same field gives the age.
- **Step duration:** the time since the previous step of the same object was written. It includes waiting time.
- **Errors:** the header message of each step.

## Objects

All objects are in `src/`, in abapGit format.

| Layer | Objects |
|---|---|
| Basic views | `ZI_PRC_INS_Instance`, `ZI_PRC_INS_StepStart`, `ZI_PRC_INS_Step` |
| Cubes | `ZI_PRC_INS_InstanceCube`, `ZI_PRC_INS_StepCube`, `ZI_PRC_INS_RunCube` |
| Consumption views | `ZC_PRC_INS_InstanceOverview`, `ZC_PRC_INS_AttentionInstance`, `ZC_PRC_INS_StepOverview`, `ZC_PRC_INS_RunOverview` |
| Access controls | one per view except the helper `ZI_PRC_INS_StepStart` |
| Service | definition `ZUI_PRC_INS_OVERVIEW`, OData V2 binding `ZUI_PRC_INS_OVERVIEW_O2` |
| Apps | `ZPRC_INS_OVP` (overview page), `ZPRC_INS_INST`, `ZPRC_INS_STEP`, `ZPRC_INS_RUN` (analytical list pages) |

It reads `ZR_PRC_ProcessedObject`, `ZR_PRC_ProcessedStep` and `ZR_PRC_RunTP` of ABAP-PRC and nothing else of the framework.

## Limits

- English texts only.
- OData V2 only.
- Not yet tested with a user who has only the dashboard role.

## License

[MIT](LICENSE), the same license as ABAP Processing Center.
