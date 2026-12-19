// Generated from d_tax_deductions by PowerBuilder .NET DataStore.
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
    [DataWindow("d_tax_deductions", DwStyle.Default)]
    #region DwSelectAttribute
    [DwSelect("SELECT 	check_codes.code_display, \r\n "
                  +"check_detail.exp_amount, \r\n "
                  +"check_detail.posting_date, \r\n "
                  +"1 \r\n "
                  +"FROM 		check_codes, check_detail \r\n "
                  +"WHERE 	( check_detail.exp_category2 = check_codes.code_value ) \r\n "
                  +"AND 		( check_detail.tax_exempt = 'Y' ) \r\n "
                  +"AND 		( check_detail.exp_category1 <> 'X' ) \r\n "
                  +" \r\n "
                  +"UNION \r\n "
                  +" \r\n "
                  +"SELECT 	check_codes.code_display, \r\n "
                  +"check_history.exp_amount, \r\n "
                  +"check_history.posting_date, \r\n "
                  +"2 \r\n "
                  +"FROM 		check_codes, check_history \r\n "
                  +"WHERE 	( check_codes.code_value = check_history.exp_category2 ) \r\n "
                  +"AND 		( check_history.tax_exempt = 'Y' ) \r\n "
                  +"AND 		( check_history.exp_category1 <> 'X' )")]
    #endregion
    [DwParameter("sel_year", typeof(double?))]
    [DwSort("check_codes_code_display A")]
    public class D_Tax_Deductions
    {
        [StringLength(50)]
        [DwColumn("check_codes", "code_display")]
        public string Check_Codes_Code_Display { get; set; }

        [DwColumn("check_detail", "exp_amount")]
        public decimal? Check_Detail_Exp_Amount { get; set; }

        [DwColumn("check_detail", "posting_date", TypeName = "timestamp without time zone")]
        public DateTime? Check_Detail_Posting_Date { get; set; }

        [DwColumn("compute_0004")]
        public int? Compute_0004 { get; set; }

    }

}
