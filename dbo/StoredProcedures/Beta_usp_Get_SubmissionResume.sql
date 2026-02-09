

CREATE PROCEDURE [Beta_usp_Get_SubmissionResume] 
/*
Author		:	Nehal
Created ON.	:	01/11/2016
Description :	usp_Get_SubmissionResume
Parameter	:	exec [usp_Get_SubmissionResume]
					--Will provide you param soon   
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

