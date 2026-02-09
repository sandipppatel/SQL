CREATE PROCEDURE [Beta_usp_IU_SubmissionResumeTxn] 
--Author		: Haresh Kyada
--Created On	: 09/30/2021
--Description	: submission resume on current requirement
@SubmissionResumeTxnID INT=0
,@SubmissionID INT=0
,@ResumeID INT=0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	
		IF @SubmissionID>0
			BEGIN
				IF NOT EXISTS(SELECT 1 FROM SubmissionResumeTxn WITH(NOLOCK)
						WHERE SubmissionID=@SubmissionID)						
					BEGIN
						INSERT INTO SubmissionResumeTxn(
							SubmissionID
							,ResumeID
							)
						VALUES(@SubmissionID
							,@ResumeID							
							)											
					END
				ELSE 
					BEGIN
						UPDATE SubmissionResumeTxn SET ResumeID=@ResumeID 
						WHERE SubmissionID=@SubmissionID
					END
			END		
		SELECT @SubmissionID
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

