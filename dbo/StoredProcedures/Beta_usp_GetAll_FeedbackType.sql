


CREATE PROCEDURE [Beta_usp_GetAll_FeedbackType]
-- =============================================
-- Author		: Riyaz
-- Create date	: 4-14-2016
-- Description	: Get All Record of dbo.FeedbackType
-- Parameters	: Exec [usp_GetAll_FeedbackType] 1,0,'l1','VisaName',1
-- =============================================
 -- Parameters for FeedbackType table

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	SELECT 
		FeedbackTypeID
		,FeedbackTypeText
		FROM FeedbackTypeMaster WITH(NOLOCK)

	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

