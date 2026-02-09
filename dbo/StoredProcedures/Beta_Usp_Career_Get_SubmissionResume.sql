


CREATE PROCEDURE [Beta_Usp_Career_Get_SubmissionResume] 
/*
Author		:	Apeksha Patel
Created ON.	:	20-March-2019
Description :	Beta_Usp_Career_Get_SubmissionResume
Parameter	:	exec [Beta_Usp_Career_Get_SubmissionResume]
					   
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

