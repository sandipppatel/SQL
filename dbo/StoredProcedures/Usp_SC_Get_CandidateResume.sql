

CREATE PROCEDURE [Usp_SC_Get_CandidateResume]
-- =============================================
-- Author:		Aravindhan R
-- Create date: 10-May-2022
-- Description: Get candidateNotes By CandidateID
-- EXEC Usp_SC_Get_CandidateResume 5158
-- ============================================= 
@CandidateID AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT SR.ResumeID
			  ,SR.CandidateID
			  ,SR.FileName
			  ,SR.FileExtension
			  ,SR.FileType
			  ,SR.FileContent
			  ,SR.CreatedDate
			  ,SR.ModifiedBy
			  ,SR.ModifiedDate
			  ,SR.CompanyID
			  ,SR.IsActive
		FROM [dbo].SubmissionResume SR WITH (NOLOCK) 
           where SR.CandidateID = @CandidateID
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

