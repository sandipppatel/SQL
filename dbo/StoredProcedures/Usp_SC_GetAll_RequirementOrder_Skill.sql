      
      
CREATE PROCEDURE [dbo].[Usp_SC_GetAll_RequirementOrder_Skill]      
 -- =============================================        
-- Author:  Aravindhan         
-- Create date: 11-June-2025        
-- Description: Get all status with count for my job order        
-- EXEC [Usp_SC_GetAll_RequirementOrder_Skill] 514 ,3        
-- =============================================        
-- Change history         
-- SR.NO     Change Date           Changed By          Reason   
--	1		 02-Jul-2025			Aravindhan			To Display count on ALL
      
-- =============================================     
      
@ClientID AS INT = 0,      
@TalentChannelID  AS INT  = 0      
      
AS      
BEGIN    
    BEGIN TRY    
        SET NOCOUNT ON;    
    
        DECLARE @CompanyID INT = 0;   
		
		SELECT @CompanyID = CompanyID From LinkedServerMaster where TalentChannelID = @TalentChannelID
               
  
     SELECT    
       TRIM(value) AS Label,    
       COUNT(DISTINCT RM.RequirementID) AS [Count]
	    
   FROM DBO.RequirementMaster RM WITH (NOLOCK)          
   LEFT JOIN DBO.RequirementSkill RS WITH (NOLOCK)       
       ON RS.RequirementID = RM.RequirementID       
   CROSS APPLY STRING_SPLIT(RS.Skills, ',')    
   WHERE RM.ClientId = @ClientID  
    AND (    
                   (@TalentChannelID = 0 AND RM.CompanyID IN (1, 14))     
                   OR (@TalentChannelID <> 0 AND RM.CompanyID = @CompanyID)    
               )    
   GROUP BY TRIM(value) 
   
UNION ALL

-- Total count as "All"
SELECT 
    'ALL' AS Label,
    COUNT(DISTINCT RM.RequirementID) AS [Count]
FROM DBO.RequirementMaster RM WITH (NOLOCK)
WHERE RM.ClientId = @ClientID  
  AND (    
        (@TalentChannelID = 0 AND RM.CompanyID IN (1, 14))     
        OR (@TalentChannelID <> 0 AND RM.CompanyID = @CompanyID)    
      )
   ORDER BY Count DESC; 
   

    
        SET NOCOUNT OFF;    
    END TRY    
    BEGIN CATCH    
        EXEC uspErrorHandling;    
    END CATCH;    
END

GO

