// Generated from d_code_table_maint by PowerBuilder .NET DataStore.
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
    [DataWindow("d_code_table_maint", DwStyle.Default)]
    [Table("check_codes")]
    #region DwSelectAttribute
    [DwSelect("SELECT 	check_codes.code_category, \r\n "
                  +"check_codes.code_value, \r\n "
                  +"check_codes.code_display, \r\n "
                  +"check_codes.acct_balance \r\n "
                  +"FROM 		check_codes \r\n "
                  +"WHERE 	check_codes.code_category = :code_argument \r\n "
                  +"ORDER BY check_codes.code_display ASC")]
    #endregion
    [DwParameter("code_argument", typeof(string))]
    [UpdateWhereStrategy(UpdateWhereStrategy.KeyColumns)]
    [DwKeyModificationStrategy(UpdateSqlStrategy.DeleteThenInsert)]
    public class D_Code_Table_Maint
    {
        [DwColumn("check_codes", "code_category")]
        public string Code_Category { get; set; }

        [Key]
        [StringLength(6)]
        [DwColumn("check_codes", "code_value")]
        public string Code_Value { get; set; }

        [StringLength(50)]
        [DwColumn("check_codes", "code_display")]
        public string Code_Display { get; set; }

        [DwColumn("check_codes", "acct_balance")]
        public decimal? Acct_Balance { get; set; }

    }

}
