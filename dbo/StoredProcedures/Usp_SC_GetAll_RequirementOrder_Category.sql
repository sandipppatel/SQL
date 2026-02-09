    
 CREATE PROCEDURE[dbo].[Usp_SC_GetAll_RequirementOrder_Category]    
-- =============================================    
-- Author:  Suchit Khunt    
-- Create date: 04-04-2022    
-- Description: Get all category with count for my job order    
-- EXEC Usp_SC_GetAll_RequirementOrder_Category 110,2    
-- =============================================    
---- Change history     
---- SR.NO     Change Date           Changed By          Reason                  
---- 1        14/04/2022            Sunil Jadhav       SourcePros Data Marge To SourceAbled Data    
---  2		  11/07/2025			Aravindhan		   Included all count and whare clause condition changes
---- =============================================    
@ClientID AS INT = 0,    
@TalentChannelID  AS INT  = 0    
    
AS    
BEGIN    
 BEGIN TRY    
 SET NOCOUNT ON;   
  DECLARE @CompanyID INT = 0;     
   
  SELECT @CompanyID = CompanyID From LinkedServerMaster where TalentChannelID = @TalentChannelID 
 
   
   SELECT -- CM.CategoryID AS Id,     
    CM.CategoryName AS Label,     
    Count(RM.RequirementId) AS [Count]    
            FROM TalentArbor.dbo.RequirementMaster RM WITH (NOLOCK)         
            LEFT OUTER JOIN CategoryMaster CM WITH (NOLOCK) ON CM.CategoryID = RM.CategoryID    
   INNER JOIN LinkedServerMaster LSM WITH(NOLOCK)  
    ON LSM.CompanyID=RM.CompanyID  
   WHERE RM.ClientId = @ClientID AND RM.CategoryID IS NOT NULL    
    --AND ((@TalentChannelID=2 AND RM.CompanyID=14 )OR (@TalentChannelID=3 AND RM.CompanyID=1)OR(@TalentChannelID=0 AND 1=1))  
	 AND (      
                   (@TalentChannelID = 0 AND RM.CompanyID IN (1, 14))       
                   OR (@TalentChannelID <> 0 AND RM.CompanyID = @CompanyID)      
               )      
    Group BY CM.CategoryID, CM.CategoryName  
	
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
   

   ORDER BY Count(RM.RequirementID) DESC   
    
    
       SET NOCOUNT OFF;    
    END TRY    
    BEGIN CATCH    
  EXEC uspErrorHandling;    
    END CATCH;    
END

GO

