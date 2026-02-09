CREATE PROCEDURE [USP_Get_CandidateResumeSummaryData]    
-- =============================================    
-- Author : Srishti Gaur    
-- Create date : 09-05-2024    
-- Description : Get resume summary info of candidates     
--EXCE [USP_Get_CandidateResumeSummaryData] @CandidateID=2276499,@SourceID=1    
-- ==============================================    
--DECLARE    
 @CandidateID        INT = 0     
,@SourceID           INT = 0    
    
AS    
BEGIN    
 BEGIN TRY    
  -- SET NOCOUNT ON added to prevent extra result sets from    
  SET NOCOUNT ON;    
    
  EXEC [AIDataLake].[DBO].[USP_Get_CandidateResumeMetaData] @CandidateID=@CandidateID,@SourceID=@SourceID    
  
    SET NOCOUNT OFF;    
 END TRY    
   BEGIN CATCH    
  EXEC dbo.uspErrorHandling    
   END CATCH;    
END

GO

