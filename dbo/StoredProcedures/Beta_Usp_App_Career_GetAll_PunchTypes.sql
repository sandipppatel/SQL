CREATE PROCEDURE [Beta_Usp_App_Career_GetAll_PunchTypes]    
-- =============================================    
-- Author:  Toseef    
-- Create date: 21 Feb 2024    
-- Description: Get all Punch Type    
-- EXEC Beta_Usp_App_Career_GetAll_PunchTypes    
-- =============================================    
AS    
BEGIN    
SET NOCOUNT ON;    
 BEGIN TRY    
   SELECT     
   PunchTypeID    
   ,PunchTypeText    
  FROM [dbo].[PunchTypeMaster] WITH(NOLOCK)     
  WHERE IsActive = 1    
 END TRY    
 BEGIN CATCH    
     EXEC uspErrorHandling;    
 END CATCH;    
SET NOCOUNT OFF;    
END

GO

