CREATE PROCEDURE [dbo].[Beta_usp_GetAll_RiskStrategyMaster]    
-- =============================================    
-- Author: chaitali shinde    
-- Create date : 12th DEC 2025    
-- Description : Get all Records of RiskStrategyMaster for Mitigation Dropdown    
--Parameters : Exec [Beta_usp_GetAll_RiskStrategyMaster]    
-- =============================================    
AS    
     BEGIN    
         BEGIN TRY    
             SET NOCOUNT ON;    
             BEGIN    
                 SELECT [RiskStrategyID],    
                        [RiskStrategyName],    
                        [IsActive]    
                 FROM [dbo].[RiskStrategyMaster]  WITH (NOLOCK)    
                 WHERE IsActive = 1    
                 ORDER BY RiskStrategyName;    
             END;    
         END TRY    
         BEGIN CATCH    
             EXEC dbo.Usperrorhandling;    
         END CATCH;    
     END;

GO

