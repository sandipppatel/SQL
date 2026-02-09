
CREATE VIEW [dbo].[Vw_CostPerHiredConfig]
AS
--with CostVal as (
SELECT 'Monthly' as PeriodType,  
		CTM.CostType,  
		Year,
		CostPerHireID,  
		CPHT.CostPerHireTypeText , 
		case when PeriodTypeID = 3 then  (sum(Amount)/12)
			when PeriodTypeID=2 then  (sum(Amount)/4) 
			else sum(Amount) end as Amount 
			 ,1 as IsActive
from CostPerHireConfig CPHC WITH(NOLOCK)
    INNER JOIN CostPerHireType CPHT WITH(NOLOCK) ON CPHC.CostPerHireTypeID = CPHT.CostPerHireTypeID
    LEFT join CostTypeMaster CTM  WITH(NOLOCK) ON CTM.CostTypeID = CPHT.CostTypeID
    --Where Year = 2020
group by  CTM.CostType,Year,CostPerHireID,PeriodTypeID, CPHT.CostPerHireTypeText

GO

