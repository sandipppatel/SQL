    
    
 CREATE PROCEDURE[dbo].[Usp_SC_GetAll_RequirementOrder_Department]    
-- =============================================    
-- Author:  Aravindhan    
-- Create date: 09-JUNE-2025  
-- Description: Get all status with count for my job order    
-- EXEC Usp_SC_GetAll_RequirementOrder_Department 110,3    
--=========Change history====================================    
  
---- SR.NO     Change Date           Changed By          Reason                  
     
---- =============================================    
@ClientID AS INT = 0,    
@TalentChannelID  AS INT  = 0    
AS    
BEGIN  
    BEGIN TRY  
        SET NOCOUNT ON;  
  
        DECLARE @CompanyID INT = 0;  
  
        -- Set CompanyID based on TalentChannelID  
     SELECT @CompanyID = CompanyID From LinkedServerMaster where TalentChannelID = @TalentChannelID 
  
        -- Main query to count Requirements by Department  
        SELECT  
            --DM.DepartmentID AS Id,  
            DM.DepartmentName AS Label,  
            COUNT(RM.RequirementID) AS [Count]  
        FROM DBO.RequirementMaster RM WITH (NOLOCK)  
        LEFT JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID  
        LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID = RM.DepartmentID  
        WHERE  
            RM.ClientID = @ClientID  
            AND DM.DepartmentID IS NOT NULL  
            AND (  
                (@TalentChannelID = 0 AND RM.CompanyID IN (1, 14))  
                OR (@TalentChannelID <> 0 AND RM.CompanyID = @CompanyID)  
            )  
        GROUP BY  
            DM.DepartmentID,  
            DM.DepartmentName  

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
    END CATCH  
END

GO

