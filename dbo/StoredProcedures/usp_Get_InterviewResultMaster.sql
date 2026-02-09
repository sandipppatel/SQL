CREATE PROCEDURE [usp_Get_InterviewResultMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 20-01-2016
-- Description	: Get Single Record of dbo.InterviewResultMaster
-- Parameters	: Exec [usp_Get_InterviewResultMaster] 1
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for InterviewResultMaster table
 @InterviewResultID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				InterviewResultID, 
  				InterviewResultText
  		FROM dbo.InterviewResultMaster WITH(NOLOCK)
  		WHERE InterviewResultID= @InterviewResultID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

