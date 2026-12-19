//objectcomments Native account overview
forward
global type w_demo_overview from w_sheet_ancestor
end type
type dw_hero from datawindow within w_demo_overview
end type
type dw_recent from datawindow within w_demo_overview
end type
type dw_1 from w_sheet_ancestor`dw_1 within w_demo_overview
end type
type ddlb_scope from dropdownlistbox within w_demo_overview
end type
end forward

global type w_demo_overview from w_sheet_ancestor
int Width=4900
int Height=1940
boolean ToolBarVisible=false
boolean VScrollBar=true
string Title="总览"
dw_hero dw_hero
dw_recent dw_recent
ddlb_scope ddlb_scope
end type
global w_demo_overview w_demo_overview

type variables
boolean ib_ready
long il_checking_share = -1
end variables

forward prototypes
private function long of_retrieve_accounts ()
public subroutine of_refresh ()
public subroutine of_layout ()
public subroutine of_refresh_recent ()
private subroutine of_size_field (datawindow adw, string as_name, long al_x, long al_width)
private subroutine of_place_card (string as_card, long al_x, long al_y, long al_width)
private subroutine of_update_bars ()
private subroutine of_size_bar (string as_card, decimal ad_ratio)
end prototypes

private function long of_retrieve_accounts ();RESTClient lnv_rest
long ll_rows
string ls_url

ls_url = Trim(ProfileString(gs_inifile, "REST", "AccountsURL", ""))
IF Len(ls_url) = 0 THEN
    ll_rows = dw_1.Retrieve()
    IF ll_rows < 0 THEN dw_1.Modify("panel_hint.Text='读取失败'")
    RETURN ll_rows
END IF

dw_1.Reset()
lnv_rest = CREATE RESTClient
lnv_rest.SetRequestHeader("Accept", "application/json")
lnv_rest.TimeOut = 7
ll_rows = lnv_rest.Retrieve(dw_1, ls_url)
IF lnv_rest.GetResponseStatusCode() <> 200 THEN ll_rows = -1
DESTROY lnv_rest

IF ll_rows < 0 THEN
    dw_1.Reset()
    dw_1.Modify("panel_hint.Text='REST 读取失败'")
ELSE
    dw_1.GroupCalc()
END IF
RETURN ll_rows
end function

public subroutine of_refresh ();long ll_row, ll_accounts, ll_flow, ll_checking, ll_savings, ll_credit, ll_loans
decimal {2} ldc_total, ldc_checking, ldc_credit, ldc_loans, ldc_balance
date ld_today

ld_today = Today()
ll_accounts = of_retrieve_accounts()
of_refresh_recent()
ll_flow = dw_hero.Retrieve(RelativeDate(ld_today, -29), RelativeDate(ld_today, 1))
IF ll_flow <> 1 THEN
    dw_hero.Reset()
    dw_hero.InsertRow(0)
    dw_hero.Modify("inflow_value.Text='—' outflow_value.Text='—' " + &
        "inflow_note.Text='暂时无法读取' outflow_note.Text='暂时无法读取'")
ELSE
    dw_hero.Modify("inflow_value.Text='USD " + String(dw_hero.GetItemDecimal(1, "cash_in"), "#,##0.00") + &
        "' inflow_note.Text='" + String(dw_hero.GetItemNumber(1, "in_count")) + " 笔流入' " + &
        "outflow_value.Text='USD " + String(dw_hero.GetItemDecimal(1, "cash_out"), "#,##0.00") + &
        "' outflow_note.Text='" + String(dw_hero.GetItemNumber(1, "out_count")) + " 笔流出'")
END IF
dw_hero.Modify("as_of.Text='截至 " + String(ld_today, "yyyy-mm-dd") + "'")

il_checking_share = -1
IF ll_accounts < 0 THEN
    dw_hero.Modify("balance_value.Text='—' credit_value.Text='—' loan_value.Text='—' " + &
        "balance_note.Text='暂时无法读取' credit_note.Text='暂时无法读取' loan_note.Text='暂时无法读取'")
    of_update_bars()
    RETURN
END IF
FOR ll_row = 1 TO ll_accounts
    ldc_balance = dw_1.GetItemDecimal(ll_row, "book_balance")
    CHOOSE CASE Left(dw_1.GetItemString(ll_row, "account_code"), 2)
        CASE "CH"
            ll_checking ++
            ldc_checking += ldc_balance
            ldc_total += ldc_balance
        CASE "SA"
            ll_savings ++
            ldc_total += ldc_balance
        CASE "CC"
            ll_credit ++
            ldc_credit += Max(0, ldc_balance)
        CASE "LO"
            ll_loans ++
            ldc_loans += Max(0, ldc_balance)
    END CHOOSE
NEXT
IF ldc_total > 0 AND ldc_checking >= 0 AND ldc_checking <= ldc_total THEN
    il_checking_share = Round(ldc_checking * 100 / ldc_total, 0)
END IF
dw_hero.Modify("balance_value.Text='USD " + String(ldc_total, "#,##0.00") + &
    "' balance_note.Text='支票 " + String(ll_checking) + " 个 · 储蓄 " + &
    String(ll_savings) + " 个'")
dw_hero.Modify("credit_value.Text='USD " + String(ldc_credit, "#,##0.00") + &
    "' credit_note.Text='" + String(ll_credit) + " 个信用卡账户' " + &
    "loan_value.Text='USD " + String(ldc_loans, "#,##0.00") + &
    "' loan_note.Text='" + String(ll_loans) + " 个贷款账户'")
dw_1.Modify("panel_hint.Text='" + String(ll_accounts) + " 个账户 · 点击查看流水'")
of_update_bars()
end subroutine

public subroutine of_refresh_recent ();long ll_recent
string ls_scope

IF NOT ib_ready THEN RETURN
CHOOSE CASE ddlb_scope.Text
    CASE "现金账户"
        ls_scope = "CASH"
    CASE "信用卡"
        ls_scope = "CC"
    CASE "贷款"
        ls_scope = "LO"
    CASE ELSE
        ls_scope = "ALL"
END CHOOSE
ll_recent = dw_recent.Retrieve(ls_scope)
CHOOSE CASE ll_recent
    CASE IS < 0
        dw_recent.Modify("panel_hint.Text='读取失败'")
    CASE 0
        dw_recent.Modify("panel_hint.Text='暂无交易'")
    CASE ELSE
        dw_recent.Modify("panel_hint.Text='最近 " + String(ll_recent) + " 笔'")
END CHOOSE
end subroutine

private subroutine of_size_field (datawindow adw, string as_name, long al_x, long al_width);
adw.Modify(as_name + ".X=" + String(al_x) + " " + as_name + ".Width=" + String(al_width))
adw.Modify(as_name + "_t.X=" + String(al_x) + " " + as_name + "_t.Width=" + String(al_width))
end subroutine

private subroutine of_place_card (string as_card, long al_x, long al_y, long al_width);
string ls_x, ls_width
long ll_value_y, ll_note_y, ll_bar_y

IF as_card = "inflow" OR as_card = "outflow" THEN
    ll_value_y = al_y + 103
    ll_note_y = al_y + 244
    ll_bar_y = al_y + 336
ELSE
    ll_value_y = al_y + 112
    ll_note_y = al_y + 272
    ll_bar_y = al_y + 371
END IF

ls_x = String(al_x + 100)
ls_width = String(al_width - 200)
dw_hero.Modify(as_card + "_panel.X=" + String(al_x) + " " + &
    as_card + "_panel.Y=" + String(al_y) + " " + as_card + "_panel.Width=" + String(al_width))
dw_hero.Modify(as_card + "_label.X=" + ls_x + " " + as_card + "_label.Y=" + String(al_y + 35) + &
    " " + as_card + "_label.Width=" + ls_width + " " + as_card + "_value.X=" + ls_x + &
    " " + as_card + "_value.Y=" + String(ll_value_y) + " " + as_card + "_value.Width=" + ls_width + &
    " " + as_card + "_note.X=" + ls_x + " " + as_card + "_note.Y=" + String(ll_note_y) + &
    " " + as_card + "_note.Width=" + ls_width)
IF as_card = "credit" OR as_card = "loan" THEN RETURN
dw_hero.Modify(as_card + "_track.X=" + ls_x + " " + as_card + "_track.Y=" + String(ll_bar_y) + &
    " " + as_card + "_track.Width=" + ls_width + " " + as_card + "_fill.X=" + ls_x + &
    " " + as_card + "_fill.Y=" + String(ll_bar_y))
end subroutine

private subroutine of_size_bar (string as_card, decimal ad_ratio);long ll_width
ll_width = Round(Long(dw_hero.Describe(as_card + "_track.Width")) * ad_ratio, 0)
IF ll_width > 0 THEN
    dw_hero.Modify(as_card + "_fill.Width=" + String(ll_width) + " " + as_card + "_fill.Visible=1")
ELSE
    dw_hero.Modify(as_card + "_fill.Visible=0")
END IF
end subroutine

private subroutine of_update_bars ();decimal ldc_in, ldc_out, ldc_scale
IF il_checking_share < 0 THEN
    dw_hero.Modify("balance_track.Visible=0 balance_fill.Visible=0 balance_mix.Visible=0")
ELSE
    dw_hero.Modify("balance_track.Visible=1 balance_mix.Visible=1 balance_mix.Text='支票 " + &
        String(il_checking_share) + "%  ·  储蓄 " + String(100 - il_checking_share) + "%'")
    of_size_bar("balance", Dec(il_checking_share) / 100)
END IF

ldc_in = dw_hero.GetItemDecimal(1, "cash_in")
ldc_out = dw_hero.GetItemDecimal(1, "cash_out")
IF IsNull(ldc_in) THEN ldc_in = 0
IF IsNull(ldc_out) THEN ldc_out = 0
ldc_scale = Max(ldc_in, ldc_out)
IF ldc_scale > 0 THEN
    of_size_bar("inflow", ldc_in / ldc_scale)
    of_size_bar("outflow", ldc_out / ldc_scale)
ELSE
    dw_hero.Modify("inflow_fill.Visible=0 outflow_fill.Visible=0")
END IF
end subroutine

public subroutine of_layout ();long ll_workspace, ll_width, ll_x, ll_left, ll_right, ll_right_x, ll_recent_y
long ll_recent_height, ll_amount_width, ll_bottom, ll_account_width, ll_desc_width, ll_list_height, ll_content_bottom
long ll_hero_height, ll_card_width, ll_debt_width, ll_balance_width, ll_debt_x, ll_debt_y, ll_table_top
long ll_flow_width, ll_flow_y, ll_flow_title_y, ll_detail_height
CONSTANT long LC_GAP = 92
CONSTANT long LC_CARD_GAP = 68
CONSTANT long LC_HERO_TOP = 103
CONSTANT long LC_CARD_ROW = 476
CONSTANT long LC_MAX_WIDTH = 6400

ll_workspace = this.WorkSpaceWidth()
IF ll_workspace < 1850 THEN RETURN

ll_width = Min(LC_MAX_WIDTH, ll_workspace - 280)
ll_x = Long((ll_workspace - ll_width) / 2)
ll_bottom = this.WorkSpaceHeight() - 80

ll_card_width = ll_width - 8
IF ll_card_width >= 3650 THEN
    ll_balance_width = Long(ll_card_width * 0.42)
    ll_debt_x = ll_balance_width + LC_CARD_GAP
    ll_debt_width = Long((ll_card_width - ll_debt_x - LC_CARD_GAP) / 2)
    ll_debt_y = 0
    dw_hero.Modify("credit_value.Font.Height=-19 loan_value.Font.Height=-19")
ELSE
    ll_balance_width = ll_card_width
    ll_debt_x = 0
    ll_debt_width = Long((ll_card_width - LC_CARD_GAP) / 2)
    ll_debt_y = LC_CARD_ROW + 28
    dw_hero.Modify("credit_value.Font.Height=-15 loan_value.Font.Height=-15")
END IF
ll_flow_title_y = ll_debt_y + LC_CARD_ROW + 32
ll_flow_y = ll_flow_title_y + 89
ll_flow_width = Long((ll_card_width - LC_CARD_GAP) / 2)
ll_detail_height = ll_flow_y + 376
ll_hero_height = 190 + ll_detail_height + 12
ll_table_top = LC_HERO_TOP + ll_hero_height + 70
dw_hero.Move(ll_x, LC_HERO_TOP)
dw_hero.Resize(ll_width, ll_hero_height)
dw_hero.Modify("DataWindow.Detail.Height=" + String(ll_detail_height) + &
    " as_of.X=" + String(ll_card_width - 688) + " date_chip.X=" + String(ll_card_width - 728) + &
    " balance_mix.X=100 balance_mix.Width=" + String(ll_balance_width - 200) + &
    " cashflow_title.Y=" + String(ll_flow_title_y))
IF ll_card_width < 2400 THEN
    dw_hero.Modify("inflow_value.Font.Height=-15 outflow_value.Font.Height=-15")
ELSE
    dw_hero.Modify("inflow_value.Font.Height=-18 outflow_value.Font.Height=-18")
END IF
of_place_card("balance", 0, 0, ll_balance_width)
of_place_card("credit", ll_debt_x, ll_debt_y, ll_debt_width)
of_place_card("loan", ll_debt_x + ll_debt_width + LC_CARD_GAP, ll_debt_y, ll_debt_width)
of_place_card("inflow", 0, ll_flow_y, ll_flow_width)
of_place_card("outflow", ll_flow_width + LC_CARD_GAP, ll_flow_y, ll_flow_width)
of_update_bars()

IF ll_width >= 3710 THEN
    ll_left = Long((ll_width - LC_GAP) * 0.40)
    ll_right = ll_width - ll_left - LC_GAP
    ll_right_x = ll_x + ll_left + LC_GAP
    ll_recent_y = ll_table_top
    ll_list_height = Min(1818, Max(780, ll_bottom - ll_table_top))
ELSE
    ll_left = ll_width
    ll_right = ll_width
    ll_right_x = ll_x
    ll_list_height = 920
    ll_recent_y = ll_table_top + ll_list_height + LC_GAP
END IF

dw_1.Move(ll_x, ll_table_top)
dw_1.Resize(ll_left, ll_list_height)
ll_recent_height = Min(1125, Max(570, ll_bottom - ll_recent_y))
dw_recent.Move(ll_right_x, ll_recent_y)
dw_recent.Resize(ll_right, ll_recent_height)
ddlb_scope.Move(ll_right_x + ll_right - 640, ll_recent_y + 22)
ll_content_bottom = Max(ll_table_top + ll_list_height, ll_recent_y + ll_recent_height)
this.UnitsPerLine = Max(12, Round((ll_content_bottom - ll_bottom) / 100.0, 0) + 2)

ll_amount_width = 422
of_size_field(dw_1, "account_name", 57, ll_left - 570)
of_size_field(dw_1, "book_balance", ll_left - ll_amount_width - 71, ll_amount_width)
dw_1.Modify("row_rule.X2=" + String(ll_left - 62))

ll_desc_width = ll_right - ll_amount_width - 552
IF ll_right >= 2500 THEN
    ll_account_width = Min(790, Long(ll_desc_width * 0.40))
    ll_desc_width -= ll_account_width + 32
    of_size_field(dw_recent, "account_name", 474 + ll_desc_width + 32, ll_account_width)
    dw_recent.Modify("account_name.Visible=1 account_name_t.Visible=1")
ELSE
    dw_recent.Modify("account_name.Visible=0 account_name_t.Visible=0")
END IF
of_size_field(dw_recent, "posting_date", 56, 382)
of_size_field(dw_recent, "description", 474, ll_desc_width)
of_size_field(dw_recent, "trans_amount", ll_right - ll_amount_width - 71, ll_amount_width)
dw_recent.Modify("row_rule.X2=" + String(ll_right - 62))
end subroutine

event open;call super::open;
dw_recent.SetTransObject(SQLCA)
dw_hero.SetTransObject(SQLCA)
dw_hero.InsertRow(0)
dw_hero.Modify("DataWindow.Detail.Color=" + String(RGB(37, 37, 37)) + &
    " inflow_value.Color=" + String(RGB(148, 225, 188)) + &
    " outflow_value.Color=" + String(RGB(247, 180, 176)))
dw_hero.Modify("DataWindow.Header.Color=" + String(RGB(37, 37, 37)) + &
    " DataWindow.Color=" + String(RGB(37, 37, 37)))
dw_1.Modify("DataWindow.Header.Color=" + String(RGB(31, 40, 53)))
dw_recent.Modify("DataWindow.Header.Color=" + String(RGB(31, 40, 53)))
dw_1.Modify("DataWindow.Detail.Color='" + String(RGB(39, 49, 64)) + &
    "~tIf(Mod(GetRow(), 2) = 0, RGB(35, 45, 59), RGB(39, 49, 64))'")
dw_recent.Modify("DataWindow.Detail.Color='" + String(RGB(39, 49, 64)) + &
    "~tIf(Mod(GetRow(), 2) = 0, RGB(35, 45, 59), RGB(39, 49, 64))'")
dw_recent.Modify("trans_amount.Color='" + String(RGB(220, 227, 236)) + &
    "~tIf(Left(account_code, 2) = ~"CC~" Or Left(account_code, 2) = ~"LO~", RGB(220, 227, 236), " + &
    "If(trans_amount > 0, RGB(158, 225, 194), If(trans_amount < 0, RGB(245, 181, 176), RGB(220, 227, 236))))'")
ddlb_scope.SelectItem(1)
ib_ready = TRUE
of_layout()
end event

event activate;call super::activate;
IF ib_ready THEN of_refresh()
end event

event ct_menu_enable;
IF NOT IsValid(im_curr_menu) THEN RETURN
im_curr_menu.m_file.m_close.Enabled = ab_state
im_curr_menu.m_file.m_print.Enabled = FALSE
im_curr_menu.m_file.m_printpreview.Enabled = FALSE
im_curr_menu.m_maintain.m_add.Enabled = FALSE
im_curr_menu.m_maintain.m_delete.Enabled = FALSE
im_curr_menu.m_maintain.m_update.Enabled = FALSE
im_curr_menu.m_maintain.m_undelete.Enabled = FALSE
end event

event resize;
IF ib_ready THEN of_layout()
end event

on w_demo_overview.create
int li_current
call super::create
this.dw_hero=create dw_hero
this.dw_recent=create dw_recent
this.ddlb_scope=create ddlb_scope
li_current = UpperBound(this.Control)
this.Control[li_current + 1]=this.dw_hero
this.Control[li_current + 2]=this.dw_recent
this.Control[li_current + 3]=this.ddlb_scope
end on

on w_demo_overview.destroy
destroy(this.dw_hero)
destroy(this.dw_recent)
destroy(this.ddlb_scope)
call super::destroy
end on

type dw_hero from datawindow within w_demo_overview
int X=116
int Y=85
int Width=4550
int Height=1175
int TabOrder=0
boolean Border=false
boolean VScrollBar=false
boolean LiveScroll=true
string DataObject="d_demo_overview_hero"
end type

type dw_recent from datawindow within w_demo_overview
int X=1980
int Y=1348
int Width=2760
int Height=1125
int TabOrder=20
boolean Border=false
boolean VScrollBar=true
boolean LiveScroll=true
string DataObject="d_demo_recent"
end type

type dw_1 from w_sheet_ancestor`dw_1 within w_demo_overview
int X=116
int Y=1348
int Width=1760
int Height=1818
int TabOrder=10
boolean Border=false
boolean VScrollBar=true
boolean LiveScroll=true
string DataObject="d_demo_accounts"
end type

event dw_1::clicked;
IF row > 0 THEN
    w_acct_mgr_frame.of_open_account(this.GetItemString(row, "account_code"))
END IF
end event

event dw_recent::clicked;
IF row > 0 THEN
    w_acct_mgr_frame.of_open_account(this.GetItemString(row, "account_code"))
END IF
end event

type ddlb_scope from dropdownlistbox within w_demo_overview
int X=4000
int Y=1370
int Width=580
int Height=435
int TabOrder=30
boolean BringToTop=true
boolean Sorted=false
int TextSize=-9
string FaceName="Microsoft YaHei UI"
string AccessibleName="最近交易账户筛选"
string Item[]={"全部账户", "现金账户", "信用卡", "贷款"}
end type

event selectionchanged;
Parent.of_refresh_recent()
end event
