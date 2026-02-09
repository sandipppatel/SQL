
CREATE PROCEDURE [Usp_SC_Get_SubmissionResume] 
/*
Author		:	Aravindhan
Created ON.	:	20-May-2022
Description :	Gets the details 
Parameter	:	Usp_SC_Get_SubmissionResume 100167

*/ 
 @ResumeID INT = 0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
		SELECT 
					SR.ResumeID,
					SR.CandidateID,
					SR.[FileName],
					SR.FileExtension,
					SR.FileType,
					SR.FileContent,
					SR.CreatedBy,
					SR.CreatedDate,
					SR.ModifiedBy,
					SR.ModifiedDate
				FROM [dbo].SubmissionResume SR WITH (NOLOCK)
				WHERE SR.ResumeID = @ResumeID
	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

