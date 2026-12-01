// Generated from d_demo_accounts by PowerBuilder .NET DataStore.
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
    [DataWindow("d_demo_accounts", DwStyle.Default)]
    #region DwSelectAttribute
    [DwSelect("SELECT c.code_value AS account_code, c.code_display AS account_name, \r\n "
                  +"CAST(COALESCE(c.acct_balance, 0) + COALESCE(SUM(t.trans_amount), 0) AS numeric(17,2)) AS book_balance, \r\n "
                  +"CAST(CASE LEFT(c.code_value, 2) WHEN 'CH' THEN '支票与储蓄' WHEN 'SA' THEN '支票与储蓄' \r\n "
                  +"WHEN 'CC' THEN '信用卡' WHEN 'LO' THEN '贷款' ELSE '其他账户' END AS varchar(24)) AS account_group \r\n "
                  +"FROM check_codes c LEFT JOIN check_detail t ON t.account_code = c.code_value \r\n "
                  +"WHERE c.code_category = 'ACCT' \r\n "
                  +"GROUP BY c.code_value, c.code_display, c.acct_balance \r\n "
                  +"ORDER BY CASE LEFT(c.code_value, 2) WHEN 'CH' THEN 1 WHEN 'SA' THEN 1 \r\n "
                  +"WHEN 'CC' THEN 2 WHEN 'LO' THEN 3 ELSE 4 END, c.code_value")]
    #endregion
    public class D_Demo_Accounts
    {
        [DwColumn("account_code")]
        public string Account_Code { get; set; }

        [DwColumn("account_name")]
        public string Account_Name { get; set; }

        [DwColumn("book_balance")]
        public decimal? Book_Balance { get; set; }

        [DwColumn("account_group")]
        public string Account_Group { get; set; }

    }

}
