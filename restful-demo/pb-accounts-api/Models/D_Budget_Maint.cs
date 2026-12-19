// Generated from d_budget_maint by PowerBuilder .NET DataStore.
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
    [DataWindow("d_budget_maint", DwStyle.Grid)]
    [Table("check_budget")]
    #region DwSelectAttribute
    [DwSelect("SELECT 	check_budget.exp_category1, \r\n "
                  +"check_budget.exp_category2, \r\n "
                  +"check_budget.month, \r\n "
                  +"check_budget.year, \r\n "
                  +"check_budget.month_budget, \r\n "
                  +"check_budget.year_budget \r\n "
                  +"FROM 		check_budget")]
    #endregion
    [DwSort("year A lookupdisplay(  exp_category1  ) A lookupdisplay(  exp_category2  ) A month A")]
    [UpdateWhereStrategy(UpdateWhereStrategy.KeyColumns)]
    [DwKeyModificationStrategy(UpdateSqlStrategy.DeleteThenInsert)]
    public class D_Budget_Maint
    {
        [Key]
        [StringLength(10)]
        [DwColumn("check_budget", "exp_category1")]
        public string Exp_Category1 { get; set; }

        [StringLength(10)]
        [DwColumn("check_budget", "exp_category2")]
        public string Exp_Category2 { get; set; }

        [Key]
        [DwColumn("check_budget", "month")]
        public int? Month { get; set; }

        [Key]
        [DwColumn("check_budget", "year")]
        public int? Year { get; set; }

        [DwColumn("check_budget", "month_budget")]
        public decimal? Month_Budget { get; set; }

        [DwColumn("check_budget", "year_budget")]
        public decimal? Year_Budget { get; set; }

    }

}
