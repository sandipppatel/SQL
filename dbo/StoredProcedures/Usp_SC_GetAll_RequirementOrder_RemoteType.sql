      
CREATE PROCEDURE[dbo].[Usp_SC_GetAll_RequirementOrder_RemoteType]      
-- =============================================      
-- Author:  Aravindhan      
-- Create date: 09-JUNE-2025    
-- Description: Get all status with count for my job order      
-- EXEC Usp_SC_GetAll_RequirementOrder_Department 110,3      
--=========Change history====================================      
    
---- SR.NO     Change Date           Changed By          Reason  
---  1		  14/07/2025			Aravindhan		   Included all count and whare clause condition changes
       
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
    
        -- Query: Requirement counts by Remote Option Type    
        SELECT    
           -- ROTM.RemoteOptionTypeID AS Id,    
            ROTM.DisplayCaption AS Label,    
            COUNT(RM.RequirementID) AS [Count]    
        FROM DBO.RequirementMaster RM WITH (NOLOCK)    
        LEFT JOIN RemoteOptionTypeMaster ROTM WITH (NOLOCK)    
            ON ROTM.RemoteOptionTypeID = RM.RemoteOptionTypeID    
        WHERE    
            RM.ClientID = @ClientID    
            AND RM.RemoteOptionTypeID IS NOT NULL    
            AND (    
                (@TalentChannelID = 0 AND RM.CompanyID IN (1, 14))    
                OR (@TalentChannelID <> 0 AND RM.CompanyID = @CompanyID)    
            )    
        GROUP BY    
            ROTM.RemoteOptionTypeID,    
            ROTM.DisplayCaption   
			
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

