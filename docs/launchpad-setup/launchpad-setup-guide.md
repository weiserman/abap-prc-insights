# PRC Insights: launchpad setup guide

How to put the four PRC Insights apps on the SAP Fiori launchpad: semantic object, technical catalog with target mappings and tiles, business catalog, space and page, role.

Every step below was carried out on S/4HANA 2025 (SAP_BASIS 816, SAPUI5 1.136, client 100) on 30 December 2026, in the browser. The screenshots are from that run. Nothing in ABAP Processing Center itself is touched: all objects are new and carry the `ZPRC_INSIGHTS` / `ZPRC_INS` prefix.

Not tested: S/4HANA 2023. Section 9 lists what to check there.

## 1. What you build

| Layer | Object | Name used here | Tool |
|---|---|---|---|
| Semantic object | Customer semantic object | `PRCInsights` | `/UI2/SEMOBJ` |
| Technical catalog | 4 target mappings + 4 tiles | `ZPRC_INSIGHTS_TC` | `/UI2/FLPAM` |
| Business catalog | References to the 4 tiles and target mappings | `ZPRC_INSIGHTS_BC` | `/UI2/FLPCM_CONF` |
| Space and page | One space, one page, one section | `ZPRC_INSIGHTS_SPACE`, `ZPRC_INSIGHTS_PAGE` | Manage Launchpad Spaces / Pages |
| Role | Catalog + space + start authorization for the OData service | `ZPRC_INSIGHTS` | `PFCG` |

The four apps:

| Tile title | Action | SAPUI5 component ID | BSP application | Tile subtitle | Tile icon |
|---|---|---|---|---|---|
| Processing Center Overview | `display` | `zprc.ins.ovp` | `ZPRC_INS_OVP` | Processes, Steps and Runs | `sap-icon://overview-chart` |
| Analyze Processes | `analyzeInstances` | `zprc.ins.inst` | `ZPRC_INS_INST` | Status and Processing Time | `sap-icon://process` |
| Analyze Process Steps | `analyzeSteps` | `zprc.ins.step` | `ZPRC_INS_STEP` | Errors and Duration | `sap-icon://activities` |
| Analyze Processing Runs | `analyzeRuns` | `zprc.ins.run` | `ZPRC_INS_RUN` | Status and Duration | `sap-icon://history` |

The semantic object is `PRCInsights` for all four. Do not change the action names: the cards of the overview page navigate to `PRCInsights-analyzeInstances`, `-analyzeSteps` and `-analyzeRuns`, so a renamed action breaks the card navigation.

## 2. Before you start

- The four BSP applications are deployed and the OData V2 service binding `ZUI_PRC_INS_OVERVIEW_O2` is published.
- Your user may run `/UI2/SEMOBJ`, `/UI2/FLPAM`, `/UI2/FLPCM_CONF`, `PFCG` and the apps Manage Launchpad Spaces and Manage Launchpad Pages.
- The launchpad runs in spaces mode. Section 9 says what to do if it does not.
- Decide the package and the transport requests:
  - On a system where the content must be transported, use a transportable package (for example `ZPRC_INSIGHTS`) and one workbench request for everything in sections 3 to 5.
  - On this system the package is the local package `$ZPRC_INSIGHTS`. Section 4 explains what that changes.

## 3. Register the semantic object

Do this first. If you skip it, the Launchpad App Manager shows the warning "Invalid semantic object PRCInsights" on every save.

1. Start transaction `/UI2/SEMOBJ`. Confirm the message "Caution: The table is cross-client".
2. Choose **New Entries** and enter:

   | Field | Value |
   |---|---|
   | Semantic Object | `PRCInsights` |
   | Semantic Object Name | `PRC Insights` |
   | Semantic Object Description | `ABAP Processing Center Insights` |

   ![New semantic object](img/05-semobj-new-entry.jpg)

3. Choose **Save**. The system asks for a workbench request and proposes the one you used last. Do not put the entry into a request that belongs to ABAP Processing Center itself: choose **Create Request** and give it its own description, for example "PRC Insights: Launchpad Content".

   ![Workbench request for the semantic object](img/06-semobj-request.jpg)

Result here: entry `PRCInsights` in table `/UI2/SEMOBJC`, recorded in request `S4HK911140`.

## 4. Create the technical catalog, target mappings and tiles

Tool: SAP Fiori Launchpad App Manager, transaction `/UI2/FLPAM`.

How to start it: the transaction opens a Web Dynpro application in a separate browser window. Started from SAP GUI for HTML, that window did not open here. In that case call the application directly:

```
https://<host>:<port>/sap/bc/webdynpro/sap/sui_tm_mm_app?sap-client=<client>&sap-language=EN&sap-wd-configId=SUI_TM_MM_APP
```

### 4.1 Create the catalog

1. Open the tab **Technical Catalogs** and choose **New Standard Catalog**.
2. Enter:

   | Field | Value |
   |---|---|
   | Technical Catalog ID | `ZPRC_INSIGHTS_TC` |
   | Title | `PRC Insights: Technical Catalog` |
   | Package | your package |
   | Transport Request | your workbench request (empty for a local package) |

   ![New standard catalog](img/01-flpam-new-catalog.jpg)

3. Confirm. The catalog editor opens in a new browser tab.

### 4.2 Add the four apps

Repeat for each row of the table in section 1.

1. Choose **Add App > SAPUI5 Fiori App**. A new row appears and the tab **Target Application Fields** shows empty fields.
2. Enter Semantic Object `PRCInsights`, the Action, the tile title as Description and the SAPUI5 Component ID, then press Enter.

   ![Target application fields](img/02-flpam-target-application.jpg)

   The ICF path (`/sap/bc/ui5_ui5/sap/zprc_ins_ovp` and so on) is filled automatically from the component ID. Desktop and Tablet stay ticked. A static tile with the description as its title is created automatically.

3. Choose **Save**.
   - With a transportable package: confirm the package and request.
   - With a local package: the dialog "Select Transport Request" rejects **OK** with "Fill out all required entry fields". Choose **Local Object** instead. The app descriptor item is then stored in `$TMP`, not in your local package. On later saves the dialog proposes `$TMP` and **OK** works.

   Each save shows the warning "Transaction code does not exist". It can be ignored: these apps have no transaction code.

After the fourth app the catalog looks like this:

![Catalog with four apps](img/04-flpam-catalog-complete.jpg)

### 4.3 Complete the tiles

The tile editor is touchy. This order works every time:

1. Save, so that nothing is pending. The catalog switches to display mode.
2. Choose **Edit** (top left).
3. Select the app row, open the tab **Tiles**, select the tile and choose **Edit Tile**.
4. Enter Tile Subtitle, Tile Keywords and Tile Icon from the table in section 1, and press Enter in the last field.

   ![Tile details](img/03-flpam-tile-details.jpg)

5. Choose **Done**, then **Save**.
6. Repeat from step 2 for the next tile.

What goes wrong otherwise:

- In display mode the button reads **Display Tile** and the fields are read-only.
- If you open the tile of an app row that was never saved, or go on editing after an intermediate save, the fields accept input but **Done** stays inactive. Choose **Cancel**, save, choose **Edit** and start again.
- If you select another row while changes are pending, the app asks "Unsaved data exists. Save now?". After that save, the edit session is used up in the same way.

Keywords used here: "Processing Center, PRC" plus "monitoring", "processes", "steps, errors" or "runs, jobs".

Result here: catalog `ZPRC_INSIGHTS_TC` in `$ZPRC_INSIGHTS`, four launchpad app descriptor items in `$TMP`.

## 5. Create the business catalog

Tool: Launchpad Content Manager, cross-client, transaction `/UI2/FLPCM_CONF`. Loading takes about half a minute.

1. On the tab **Catalogs** choose **Create**. Enter ID `ZPRC_INSIGHTS_BC` and title `Processing Center Insights`, then **Continue**.

   ![Create catalog](img/07-flpcm-create-catalog.jpg)

2. In the dialog "Create Object Directory Entry" enter the package and save. A transportable package then asks for the workbench request. Here the local package `$ZPRC_INSIGHTS` was accepted as it is.

   ![Package of the business catalog](img/08-flpcm-package.jpg)

3. The new catalog is selected. In the lower table choose **Add Tiles/Target Mappings > Add Tiles/TMs to Selected Catalog**.
4. Search for `PRCInsights`, select all four rows (click the first, Shift-click the last) and choose **Add Tile/TM Reference**.

   ![Select the four tiles and target mappings](img/09-flpcm-add-references.jpg)

5. Check the message "4 tiles and 4 target mappings were added to the catalog 'ZPRC_INSIGHTS_BC'".

   ![Business catalog with four references](img/10-flpcm-catalog-complete.jpg)

The business catalog holds references only. Tile texts and icons stay in the technical catalog, so later changes are made in one place.

## 6. Create the space and the page

Tool: the app Manage Launchpad Spaces, intent `#FLPSpace-manage`.

1. Choose **Create**, tick **Also create a page** and enter:

   | Field | Value |
   |---|---|
   | Space ID | `ZPRC_INSIGHTS_SPACE` |
   | Space Title | `Processing Center Insights` |
   | Space Description | `Overview and analysis of ABAP Processing Center` |
   | Page ID | `ZPRC_INSIGHTS_PAGE` |
   | Page Title | `Processing Center Insights` |
   | Page Description | `Overview and analysis apps` |

   ![Create space with page](img/11-space-create.jpg)

2. Choose **Create**, then **Save**.
3. On the tab **Pages** choose the arrow at the end of the page row. Manage Launchpad Pages opens with the page.
4. Choose **Edit** and enter the section title `Monitoring and Analysis`.
5. The tile list on the right is empty at this point: "Derived from Roles" finds nothing because no role contains the space yet. Open **Manually Selected**, choose the overflow button (three dots) **> Select Catalogs**, search for `ZPRC_INSIGHTS_BC`, tick it and choose **Select**.
6. Choose **Add** for each tile, in the order you want them on the page: Processing Center Overview, Analyze Processes, Analyze Process Steps, Analyze Processing Runs.

   ![Page with four tiles](img/12-page-content.jpg)

   The screenshot still shows the first icon of the tile Analyze Process Steps. It was changed to `sap-icon://activities` afterwards, because it looked the same as the icon of Analyze Processes.

7. Choose **Save**. The page header shows "Not Assigned to Role" until section 7 is done.

No transport request was asked for in this step on this system. How the space and the page reach a follow-on system was not checked; clarify that before you plan a transport.

Alternative: add the page to an existing space (for example the space that already holds the ABAP Processing Center apps) instead of creating a new space. A separate space was chosen here so that the add-on can be removed without touching anything else.

## 7. Create the role

Tool: transaction `PFCG`.

1. Enter role `ZPRC_INSIGHTS`, choose **Single Role**, enter the description `Processing Center Insights` and save.
2. Tab **Menu**: open the dropdown next to **Transaction** and choose **SAP Fiori Launchpad > Launchpad Catalog**. Enter Catalog ID `ZPRC_INSIGHTS_BC`, leave **Include Applications** ticked and choose **Continue**.

   ![Assign the catalog](img/13-pfcg-catalog.jpg)

3. Select the node **Role Menu** again, open the same dropdown and choose **SAP Fiori Launchpad > Launchpad Space**. Enter Space ID `ZPRC_INSIGHTS_SPACE` and choose **Continue**.

   ![Role menu with catalog and space](img/14-pfcg-menu.jpg)

4. Save.
5. Tab **Authorizations**: choose **Propose Profile Name**, then **Change Authorization Data** (confirm the save). Because the catalog was added with **Include Applications**, the role already contains authorization object `S_SERVICE` with the hash values of the OData service of the apps. Choose **Generate** and go back.

   ![Proposed start authorization](img/15-pfcg-authorizations.jpg)

6. Tab **User**: enter the users, save, choose **User Comparison > Full Comparison**, save again.

The role gives access to the launchpad content and lets the user call the OData service. It contains no authorization for ABAP Processing Center itself. Which processes a user sees in the apps is decided by the access controls of the Insights CDS views. They inherit their conditions from the ABAP Processing Center views, so a user sees in the apps what the Processing Center authorizations allow.

## 8. Test

1. Reload the launchpad (F5). The space "Processing Center Insights" appears in the menu bar.

   ![Space in the launchpad](img/16-launchpad-space.jpg)

2. Open each of the four tiles.
3. In the overview page click the header of the card "Processes by Type". The app Analyze Processes opens in place.

   ![Analysis page opened from a card](img/17-analysis-page.jpg)

Results of this run (S/4HANA 2025, user with role `ZPRC_INSIGHTS`):

| Check | Result |
|---|---|
| Space and four tiles visible after reload | Pass |
| Tile Processing Center Overview opens `#PRCInsights-display` | Pass |
| Card header opens Analyze Processes | Pass |
| Tile Analyze Process Steps opens `#PRCInsights-analyzeSteps` | Pass |
| Tile Analyze Processing Runs opens `#PRCInsights-analyzeRuns` | Pass |

Limits of this test: the test user also has `SAP_ALL`, so the run does not prove that role `ZPRC_INSIGHTS` alone is sufficient. Test once with a user that has only this role and a basic launchpad role.

If a tile or text does not change after you edited it:

- Tile texts and icons: reload the launchpad with F5.
- App titles and card titles after a new deployment: the browser keeps `i18n/i18n_en.properties` of each app. Clear the browser cache or reload that file once.

## 9. S/4HANA 2023

Not tested. The same tools exist there: `/UI2/SEMOBJ`, `/UI2/FLPAM`, `/UI2/FLPCM_CONF`, Manage Launchpad Spaces and Pages, and the PFCG menu entries for catalog and space. Check these points when you repeat the setup on a 2023 system:

- Is spaces mode active? If the launchpad still shows the classic home page with groups, spaces have to be enabled in the launchpad settings (`/UI2/FLP_CUS_CONF` for the client) before section 6 has any effect.
- Does the Launchpad App Manager behave the same in section 4.3? The edit-session behaviour described there was seen on 2025 only.
- Repeat the tests of section 8 on the SAPUI5 version of that system.

## 10. Remove everything again

In reverse order:

1. `PFCG`: remove the users from role `ZPRC_INSIGHTS`, delete the role.
2. Manage Launchpad Pages / Spaces: delete `ZPRC_INSIGHTS_PAGE` and `ZPRC_INSIGHTS_SPACE`.
3. `/UI2/FLPCM_CONF`: delete catalog `ZPRC_INSIGHTS_BC`.
4. `/UI2/FLPAM`: delete the four apps in `ZPRC_INSIGHTS_TC`, then the catalog.
5. `/UI2/SEMOBJ`: delete `PRCInsights`.

## Appendix: objects created on the test system

| Object | Name | Package / request |
|---|---|---|
| Semantic object | `PRCInsights` | request `S4HK911140` (task `S4HK911141`) |
| Technical catalog (UIAC) | `ZPRC_INSIGHTS_TC` | `$ZPRC_INSIGHTS` |
| App descriptor item (UIAD), display | `6045BDA6D0961FD2818B4CBEA36B4000` | `$TMP` |
| App descriptor item (UIAD), analyzeInstances | `6045BDA6D0961FD2818B5EC59CF58000` | `$TMP` |
| App descriptor item (UIAD), analyzeSteps | `6045BDA6D0961FD2818B645AB2A34000` | `$TMP` |
| App descriptor item (UIAD), analyzeRuns | `6045BDA6D0961FD2818B6914591A0000` | `$TMP` |
| Business catalog (WDCC) | `ZPRC_INSIGHTS_BC` | `$ZPRC_INSIGHTS` |
| Space | `ZPRC_INSIGHTS_SPACE` | client 100, no request |
| Page | `ZPRC_INSIGHTS_PAGE` | client 100, no request |
| Role | `ZPRC_INSIGHTS`, profile `T-SH110829` | client 100, assigned to the test user |

## Appendix: wording used in the apps

The apps avoid the technical terms of the framework.

| Framework term | Wording in the apps |
|---|---|
| Instance | Process |
| Process name | Process Type |
| Processed object ID | Business Object |
| State | Current Step |
| Creation date / created by | Started On / Started By |
| Cycle time | Processing Time |
| Step lead time | Duration |
| Step executions | Steps Performed |
| Failed steps | Errors |
| Simulation | Test Mode |
