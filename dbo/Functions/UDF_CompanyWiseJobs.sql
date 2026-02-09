CREATE FUNCTION [dbo].[UDF_CompanyWiseJobs]
( 
    @CompanyID INT  = 0
)
RETURNS @RequirementIDtable TABLE (RequirementID INT)
/*
--------------------------
Owner : Sandip Patel.
Created On : 05-Nov-2025
Description : Fetch only Company Wise jobs.
Select * from [dbo].[UDF_CompanyWiseJobs](null)
-------------------------
*/
AS
BEGIN

  
   INSERT INTO @RequirementIDtable(RequirementID)
   SELECT DISTINCT RM.RequirementID
   FROM RequirementMaster RM WITH (NOLOCK)      
   INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID      
   WHERE IsDisplayOnRangamSite = 1 
   AND ( StatusID  = 1   
       OR (StatusID = 10 and  
            CAST(RM.CreatedDate as date) > DATEADD(month,-6, getdate())    )  
       )
    AND (((@CompanyID IS NULL OR @CompanyID = 0) and 1 = 1)
                            OR 
             (@CompanyID IS NOT NULL and @CompanyID > 0 and RM.CompanyID = @CompanyID))

   
return  
end

GO

