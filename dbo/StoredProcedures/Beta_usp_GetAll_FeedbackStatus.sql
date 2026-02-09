


CREATE PROCEDURE [Beta_usp_GetAll_FeedbackStatus]
-- =============================================
-- Author		: Riyaz
-- Create date	: 4-14-2016
-- Description	: Get All Record of dbo.FeedbackStatus
-- Parameters	: Exec [usp_GetAll_VisaMaster] 1,0,'l1','VisaName',1
-- =============================================
 -- Parameters for FeedbackStatus table

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	SELECT FeedbackStatusID
			,FeedbackStatus  FROM FeedbackStatus WITH(NOLOCK)
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

