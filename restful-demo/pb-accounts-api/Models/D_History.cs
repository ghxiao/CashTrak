// Generated from d_history by PowerBuilder .NET DataStore.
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
    [DataWindow("d_history", DwStyle.Grid)]
    #region DwSelectAttribute
    [DwSelect("SELECT 	check_history.account_code, \r\n "
                  +"check_history.posting_date, \r\n "
                  +"check_history.check_number, \r\n "
                  +"check_history.trans_number, \r\n "
                  +"check_history.description, \r\n "
                  +"check_history.trans_amount, \r\n "
                  +"check_history.exp_category1, \r\n "
                  +"check_history.exp_category2 \r\n "
                  +"FROM 		check_history \r\n "
                  +"ORDER BY check_history.posting_date ASC, \r\n "
                  +"check_history.check_number ASC, \r\n "
                  +"check_history.trans_number ASC, \r\n "
                  +"check_history.description ASC")]
    #endregion
    public class D_History
    {
        [DwColumn("check_history", "account_code")]
        public string Account_Code { get; set; }

        [DwColumn("check_history", "posting_date", TypeName = "timestamp without time zone")]
        public DateTime? Posting_Date { get; set; }

        [StringLength(5)]
        [DwColumn("check_history", "check_number")]
        public string Check_Number { get; set; }

        [StringLength(5)]
        [DwColumn("check_history", "trans_number")]
        public string Trans_Number { get; set; }

        [StringLength(50)]
        [DwColumn("check_history", "description")]
        public string Description { get; set; }

        [DwColumn("check_history", "trans_amount")]
        public decimal? Trans_Amount { get; set; }

        [DwColumn("check_history", "exp_category1")]
        public string Exp_Category1 { get; set; }

        [DwColumn("check_history", "exp_category2")]
        public string Exp_Category2 { get; set; }

    }

}
