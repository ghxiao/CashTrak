// Generated from d_statement by PowerBuilder .NET DataStore.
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
    [DataWindow("d_statement", DwStyle.Default)]
    [Table("check_detail")]
    #region DwSelectAttribute
    [DwSelect("SELECT 	check_detail.balance_type, \r\n "
                  +"check_detail.exp_category1, \r\n "
                  +"check_detail.exp_category2, \r\n "
                  +"check_detail.posting_date, \r\n "
                  +"check_detail.check_number, \r\n "
                  +"check_detail.trans_number, \r\n "
                  +"check_detail.account_code, \r\n "
                  +"check_detail.description, \r\n "
                  +"check_detail.trans_amount, \r\n "
                  +"check_detail.memo_fld, \r\n "
                  +"check_detail.post_type, \r\n "
                  +"check_detail.tax_exempt, \r\n "
                  +"check_detail.exp_amount, \r\n "
                  +"check_codes.acct_balance \r\n "
                  +"FROM 		check_detail, check_codes \r\n "
                  +"WHERE 	( check_detail.account_code = check_codes.code_value ) \r\n "
                  +"AND 		( check_detail.account_code = :acct_code_arg ) \r\n "
                  +"ORDER BY check_detail.posting_date ASC, \r\n "
                  +"check_detail.check_number ASC, \r\n "
                  +"check_detail.trans_number ASC, \r\n "
                  +"check_detail.description ASC")]
    #endregion
    [DwParameter("acct_code_arg", typeof(string))]
    [UpdateWhereStrategy(UpdateWhereStrategy.KeyColumns)]
    [DwKeyModificationStrategy(UpdateSqlStrategy.Update)]
    public class D_Statement
    {
        [DwColumn("check_detail", "balance_type")]
        public string Balance_Type { get; set; }

        [PropertySave(SaveStrategy.Ignore)]
        [DwColumn("check_detail", "exp_category1")]
        public string Exp_Category1 { get; set; }

        [PropertySave(SaveStrategy.Ignore)]
        [DwColumn("check_detail", "exp_category2")]
        public string Exp_Category2 { get; set; }

        [Key]
        [Required]
        [DwColumn("check_detail", "posting_date", TypeName = "timestamp without time zone")]
        public DateTime? Posting_Date { get; set; }

        [Key]
        [StringLength(5)]
        [DwColumn("check_detail", "check_number")]
        public string Check_Number { get; set; }

        [Key]
        [StringLength(5)]
        [DwColumn("check_detail", "trans_number")]
        public string Trans_Number { get; set; }

        [Key]
        [PropertySave(SaveStrategy.Ignore)]
        [DwColumn("check_detail", "account_code")]
        public string Account_Code { get; set; }

        [Key]
        [StringLength(50)]
        [Required]
        [DwColumn("check_detail", "description")]
        public string Description { get; set; }

        [Key]
        [Required]
        [DwColumn("check_detail", "trans_amount")]
        public decimal? Trans_Amount { get; set; }

        [PropertySave(SaveStrategy.Ignore)]
        [DwColumn("check_detail", "memo_fld")]
        public string Memo_Fld { get; set; }

        [PropertySave(SaveStrategy.Ignore)]
        [DwColumn("check_detail", "post_type")]
        public string Post_Type { get; set; }

        [PropertySave(SaveStrategy.Ignore)]
        [DwColumn("check_detail", "tax_exempt")]
        public string Tax_Exempt { get; set; }

        [DwColumn("check_detail", "exp_amount")]
        public decimal? Exp_Amount { get; set; }

        [PropertySave(SaveStrategy.Ignore)]
        [DwColumn("check_codes", "acct_balance")]
        public decimal? Start_Balance { get; set; }

    }

}
