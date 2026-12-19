// Generated from d_demo_recent by PowerBuilder .NET DataStore.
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
    [DataWindow("d_demo_recent", DwStyle.Default)]
    #region DwSelectAttribute
    [DwSelect("SELECT t.posting_date, \r\n "
                  +"CAST(CASE WHEN t.post_type='D' THEN '存款' WHEN t.post_type='W' THEN '取款' ELSE COALESCE(NULLIF(TRIM(t.description), ''), '交易') END AS varchar(80)) AS description, \r\n "
                  +"t.trans_amount, CAST(c.code_display AS varchar(80)) AS account_name, t.account_code \r\n "
                  +"FROM check_detail t JOIN check_codes c ON c.code_value = t.account_code \r\n "
                  +"WHERE c.code_category = 'ACCT' AND ( \r\n "
                  +":account_scope = 'ALL' \r\n "
                  +"OR (:account_scope = 'CASH' AND LEFT(c.code_value, 2) IN ('CH','SA')) \r\n "
                  +"OR (:account_scope IN ('CC','LO') AND LEFT(c.code_value, 2) = :account_scope) \r\n "
                  +") \r\n "
                  +"ORDER BY t.posting_date DESC, t.account_code, t.check_number, t.trans_number, t.description, t.trans_amount \r\n "
                  +"LIMIT 8")]
    #endregion
    [DwParameter("account_scope", typeof(string))]
    public class D_Demo_Recent
    {
        [DwColumn("posting_date", TypeName = "timestamp without time zone")]
        public DateTime? Posting_Date { get; set; }

        [DwColumn("description")]
        public string Description { get; set; }

        [DwColumn("trans_amount")]
        public decimal? Trans_Amount { get; set; }

        [DwColumn("account_name")]
        public string Account_Name { get; set; }

        [DwColumn("account_code")]
        public string Account_Code { get; set; }

    }

}
