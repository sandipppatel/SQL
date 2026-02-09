  
CREATE PROCEDURE [USP_Get_ReqirementaMetaData_JD]    
-- =============================================    
-- Author : Sunil Jadhav    
-- Create date : 08-03-2024    
-- Description : Get JD of Metadata requirements     
-- EXEC [USP_Get_ReqirementaMetaData_JD]   117530, 0   
-- ==============================================    
-- DECLARE    
@RequirementID       INT =0     
,@SourceID           INT =1  
    
AS    
BEGIN    
 BEGIN TRY    
      
  SET NOCOUNT ON;    
      
 EXEC [AIDataLake].[DBO].[USP_Get_ReqirementaMetaData_JD] @RequirementID=@RequirementID, @SourceID=@SourceID    
    
  SET NOCOUNT OFF;    
 END TRY    
   BEGIN CATCH    
  EXEC dbo.uspErrorHandling    
   END CATCH;    
END

GO

