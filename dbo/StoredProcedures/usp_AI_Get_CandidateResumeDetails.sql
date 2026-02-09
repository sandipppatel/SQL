
CREATE PROCEDURE [usp_AI_Get_CandidateResumeDetails]
-- =============================================  
-- Author      : Mehul Prajapati  
-- Create date : 23-12-2024  
-- Description : Get Candidate Resume Details based on SourceID .   
-- Parameters : Exec [usp_AI_Get_CandidateResumeDetails]  
-- ============================================= 
    @CandidateID INT= NULL,
    @SourceID    INT= NULL
AS
BEGIN
      BEGIN TRY 
    SET NOCOUNT ON;

	IF @SourceID <> 0 OR @SourceID IS NOT NULL 
	  BEGIN
	    IF @SourceID=1
	    BEGIN
	      SELECT cm.CandidateID, cm.FirstName, cm.LastName, dcr.HTMLResumeContent
           FROM TalentArbor.dbo.CandidateMaster AS cm WITH (NOLOCK)
           INNER JOIN TalentArbor.dbo.DisplayCandidateResume AS dcr WITH (NOLOCK) 
		             ON dcr.CandidateID = cm.CandidateID
           WHERE cm.CandidateID = @CandidateID
	    END 
		ELSE
		 IF @SourceID=2
	    BEGIN
	      SELECT cm.CandidateID, cm.FirstName, cm.LastName, dcr.HTMLResumeContent
           FROM TalentArbor.dbo.CandidateMaster AS cm WITH (NOLOCK)
           INNER JOIN TalentArbor.dbo.DisplayCandidateResume AS dcr WITH (NOLOCK) 
		             ON dcr.CandidateID = cm.CandidateID
           WHERE cm.CandidateID = @CandidateID
	    END 
	   END

        END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO

