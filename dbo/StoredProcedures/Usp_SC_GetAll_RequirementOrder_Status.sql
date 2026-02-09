    
      
      
CREATE PROCEDURE[dbo].[Usp_SC_GetAll_RequirementOrder_Status]      
-- =============================================      
-- Author:  Suchit Khunt      
-- Create date: 01-04-2022      
-- Description: Get all status with count for my job order      
-- EXEC [Usp_SC_GetAll_RequirementOrder_Status] 514 ,3      
-- =============================================      
-- Change history       
-- SR.NO     Change Date           Changed By          Reason                    
-- 1        14/04/2022            Sunil Jadhav       SourcePros Data Marge To SourceAbled Data       
-- =============================================      
      
--DECLARE       
@ClientID AS INT = 0,       
@TalentChannelID  AS INT  = 0      
AS      
BEGIN      
 BEGIN TRY      
   SET NOCOUNT ON;      
      
  DECLARE @CompanyID INT = 0;    
    
-- Set CompanyID based on TalentChannelID    
       SELECT @CompanyID = CompanyID From LinkedServerMaster where TalentChannelID = @TalentChannelID  
      
    
      SELECT       
      -- SM.StatusID AS Id,       
       SM.StatusName AS Label,       
       Count(rm.RequirementId) AS [Count]      
      FROM DBO.RequirementMaster RM WITH (NOLOCK)      
      LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID      
      LEFT OUTER JOIN StatusMaster SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID      
      LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID        
   WHERE     
   RM.ClientID = @ClientID    
   AND SM.StatusID IS NOT NULL     
   AND SM.StatusID NOT IN (17, 6)    
   AND (    
    (@TalentChannelID = 0 AND RM.CompanyID IN (1, 14))     
    OR (@TalentChannelID <> 0 AND RM.CompanyID = @CompanyID)    
   )           
       Group BY SM.StatusID, SM.StatusName  
	   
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
	   ORDER BY    
            COUNT(RM.RequirementID) DESC;  
   SET NOCOUNT OFF;      
 END TRY      
 BEGIN CATCH      
  EXEC uspErrorHandling;      
    END CATCH;      
END

GO

