
CREATE PROCEDURE[Usp_SC_IU_DisplayCandidateResume]    
-- =============================================    
-- Author:  Ravisha    
-- Create date: 18 Dec 2024    
-- Description: Insert/update display candidate resume : HTML content    
-- =============================================    
 -- Add the parameters for the stored procedure here    
 @CandidateID INT = 0,    
 @HTMLResumeContent NVARCHAR(MAX) = NULL    
AS    
BEGIN    
 -- SET NOCOUNT ON added to prevent extra result sets from    
 -- interfering with SELECT statements.    
 SET NOCOUNT ON;    
    
    -- Insert statements for procedure here    
 BEGIN TRY    
  IF NOT EXISTS    
        (    
   SELECT 1 FROM TalentArbor.dbo.DisplayCandidateResume WITH (NOLOCK) WHERE CandidateID = @CandidateID)     
   AND @HTMLResumeContent IS NOT NULL AND @HTMLResumeContent <> ''    
            BEGIN    
    --insert    
    INSERT INTO TalentArbor.Dbo.DisplayCandidateResume    
    (HTMLResumeContent,    
     CandidateID    
    )    
    VALUES    
    (@HTMLResumeContent,    
     @CandidateID    
    );    
            END;    
            --UPDATE    
            ELSE IF @HTMLResumeContent IS NOT NULL AND @HTMLResumeContent <> ''    
            BEGIN    
                UPDATE TalentArbor.Dbo.DisplayCandidateResume    
                  SET    
                      HTMLResumeContent = @HTMLResumeContent    
                WHERE CandidateID = @CandidateID;    
            END;    
    
    
   DECLARE @ResumeLabel VARCHAR(500) = NULL    
   IF EXISTS(SELECT 1 FROM TalentArbor.Dbo.SubmissionResume WITH(NOLOCK) WHERE CandidateID = @CandidateID)    
   BEGIN    
    SELECT @ResumeLabel = [FileName] FROM TalentArbor.Dbo.SubmissionResume WITH(NOLOCK) WHERE CandidateID = @CandidateID ORDER BY 1 DESC    
   END    
    
   IF NOT EXISTS(SELECT 1 FROM TalentArbor.Dbo.CandidateResume WITH (NOLOCK) WHERE CandidateID = @CandidateID)    
   BEGIN    
    INSERT INTO TalentArbor.Dbo.CandidateResume    
     (ResumeLabel,    
      CreatedDate,    
      CandidateID    
     )    
     VALUES    
     (@ResumeLabel,    
      GETDATE(),    
      @CandidateID    
     );    
   END;    
    
   SELECT 1    
 END TRY    
 BEGIN CATCH    
  EXEC uspErrorHandling    
  SELECT 0    
 END CATCH    
      
 SET NOCOUNT OFF;    
END

GO

