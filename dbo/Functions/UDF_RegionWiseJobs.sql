CREATE FUNCTION [dbo].[UDF_RegionWiseJobs]  
(   
    @ClientID INT  = 0, @CompanyID INT = 0, @CountryID int  = 0   
)  
RETURNS @RequirementIDtable TABLE (RequirementID INT)  
/*  
--------------------------  
Owner : Sandip Patel.  
Created On : 05-Nov-2025  
Description : Fetch only Region Wise jobs.  
Select * from [dbo].[UDF_RegionWiseJobs](227,14)  
-------------------------  
*/  
AS  
BEGIN  
  
   IF @ClientID is null  
   BEGIN  
    SET @ClientID = 0   
   END  
    
   INSERT INTO @RequirementIDtable(RequirementID)  
   SELECT DISTINCT RM.RequirementID  
   FROM RequirementMaster RM WITH (NOLOCK)        
   INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID     
   LEFT JOIN [vw_SC_RequirementLocation] rl WITH (NOLOCK) ON rl.RequirementID = RM.RequirementID  
   WHERE IsDisplayOnRangamSite = 1   
   AND ( StatusID  = 1     
       OR (StatusID = 10 and    
            CAST(RM.CreatedDate as date) > DATEADD(month,-6, getdate())    )    
       )  
   AND (( @ClientID = 0 and 1=1  ) OR ( @ClientID > 0 and RM.ClientID = @ClientID))  
   AND RM.CompanyID = @CompanyID  
   AND (( @CountryID = 0 and 1=1  ) OR ( @CountryID > 0 and rl.CountryID = @CountryID))  
     
return    
end

GO

