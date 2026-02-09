
CREATE PROCEDURE [Usp_SC_Get_SubmissionResumeByCandidate] 
/*
Author		:	Nehal
Created ON.	:	01/11/2016
Description :	usp_Get_SubmissionResumeByCandidate
Parameter	:	exec [Usp_SC_Get_SubmissionResumeByCandidate] 
					--Will provide you param soon   
*/ 
 @CandidateID INT = 0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON		
		SELECT 
			ResumeID,
			CandidateID,
			[FileName],
			FileExtension,
			FileType,
			FileContent,
			CreatedBy,
			CreatedDate,
			ModifiedBy,
			ModifiedDate
		FROM [dbo].SubmissionResume
		WHERE CandidateID = @CandidateID
	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

