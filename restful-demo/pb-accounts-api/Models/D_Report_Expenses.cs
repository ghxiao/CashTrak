// Generated from d_report_expenses by PowerBuilder .NET DataStore.
#nullable disable
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Runtime.Serialization;
using SnapObjects.Data;
using DWNet.Data;
using Newtonsoft.Json;
using System.Collections;

namespace CashTrak.Accounts
{
    [DataWindow("d_report_expenses", DwStyle.Grid)]
    #region DwSelectAttribute
    [DwSelect("SELECT check_detail.exp_category1, check_detail.posting_date, check_detail.exp_amount \r\n "
                  +"FROM check_detail \r\n "
                  +"WHERE check_detail.exp_category1 <> 'X' \r\n "
                  +"UNION ALL \r\n "
                  +"SELECT check_history.exp_category1, check_history.posting_date, check_history.exp_amount \r\n "
                  +"FROM check_history \r\n "
                  +"WHERE check_history.exp_category1 <> 'X'")]
    #endregion
    public class D_Report_Expenses
    {
        [DwColumn("check_detail", "exp_category1")]
        public string Exp_Category1 { get; set; }

        [DwColumn("check_detail", "posting_date", TypeName = "timestamp without time zone")]
        public DateTime? Posting_Date { get; set; }

        [DwColumn("check_detail", "exp_amount")]
        public decimal? Exp_Amount { get; set; }

    }

}
