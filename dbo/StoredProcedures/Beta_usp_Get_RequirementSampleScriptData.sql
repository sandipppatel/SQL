  
-- =============================================  
-- Author        : Final Patel  
-- Create date   : 2025-04-09  
-- Description   : Get sample script-related data like Job Title and Address details by RequirementID  
-- Parameters    : EXEC [dbo].[Beta_usp_GetRequirementSampleScriptData] @RequirementID = 1  
-- =============================================  
  
CREATE PROCEDURE [dbo].[Beta_usp_Get_RequirementSampleScriptData]  
    @RequirementID INT  
AS  
BEGIN  
    SET NOCOUNT ON;  
   
    SELECT    
        JT.JobTitleText,  
        RL.AddressID,  
        AM.Address1,   
        AM.FullAddress,   
        AM.BaseAddress,   
        AM.MainAddress  
    FROM RequirementMaster RM WITH (NOLOCK)  
    INNER JOIN JobTitleMaster JT WITH (NOLOCK) ON RM.JobTitleId = JT.JobTitleId  
    LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID  
    LEFT JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID  
    WHERE RM.RequirementID = @RequirementID;  
END;

GO

