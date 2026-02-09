CREATE FUNCTION [dbo].[UDF_EMEARegionJobs]
( )
RETURNS @RequirementIDtable TABLE (RequirementID INT)
/*
--------------------------
Owner : Sandip Patel.
Created On : 05-Nov-2025
Description : Fetch only ENEA country's jobs.
Select * from [dbo].[UDF_EMEARegionJobs]()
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
   AND RM.CountryID NOT IN (1, 2, 6, 4, 33, 34, 35)

   
return  
end

GO

