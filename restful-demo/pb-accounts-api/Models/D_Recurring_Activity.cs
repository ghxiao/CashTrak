// Generated from d_recurring_activity by PowerBuilder .NET DataStore.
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
    [DataWindow("d_recurring_activity", DwStyle.Default)]
    [Table("check_recurring")]
    #region DwSelectAttribute
    [DwSelect("SELECT	check_recurring.account_code, \r\n "
                  +"check_recurring.exp_category1, \r\n "
                  +"check_recurring.exp_category2, \r\n "
                  +"check_recurring.last_posting_date, \r\n "
                  +"check_recurring.frequency, \r\n "
                  +"check_recurring.pay_date1, \r\n "
                  +"check_recurring.pay_date2, \r\n "
                  +"check_recurring.description, \r\n "
                  +"check_recurring.trans_amount, \r\n "
                  +"check_recurring.memo_fld, \r\n "
                  +"check_recurring.post_type, \r\n "
                  +"check_recurring.tax_exempt, \r\n "
                  +"check_recurring.notification_days \r\n "
                  +"FROM 	check_recurring")]
    #endregion
    [UpdateWhereStrategy(UpdateWhereStrategy.KeyColumns)]
    [DwKeyModificationStrategy(UpdateSqlStrategy.DeleteThenInsert)]
    public class D_Recurring_Activity
    {
        [Key]
        [DwColumn("check_recurring", "account_code")]
        public string Account_Code { get; set; }

        [DwColumn("check_recurring", "exp_category1")]
        public string Exp_Category1 { get; set; }

        [DwColumn("check_recurring", "exp_category2")]
        public string Exp_Category2 { get; set; }

        [DwColumn("check_recurring", "last_posting_date", TypeName = "timestamp without time zone")]
        public DateTime? Last_Posting_Date { get; set; }

        [StringLength(1)]
        [DwColumn("check_recurring", "frequency")]
        public string Frequency { get; set; }

        [DwColumn("check_recurring", "pay_date1")]
        public string Pay_Date1 { get; set; }

        [DwColumn("check_recurring", "pay_date2")]
        public string Pay_Date2 { get; set; }

        [Key]
        [StringLength(50)]
        [DwColumn("check_recurring", "description")]
        public string Description { get; set; }

        [Key]
        [DwColumn("check_recurring", "trans_amount")]
        public decimal? Trans_Amount { get; set; }

        [StringLength(40)]
        [DwColumn("check_recurring", "memo_fld")]
        public string Memo_Fld { get; set; }

        [DwColumn("check_recurring", "post_type")]
        public string Post_Type { get; set; }

        [DwColumn("check_recurring", "tax_exempt")]
        public string Tax_Exempt { get; set; }

        [DwColumn("check_recurring", "notification_days")]
        public int? Notification_Days { get; set; }

    }

}
