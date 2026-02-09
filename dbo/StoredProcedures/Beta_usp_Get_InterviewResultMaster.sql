


CREATE PROCEDURE [Beta_usp_Get_InterviewResultMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get Single Record of dbo.InterviewResultMaster
	-- Parameters	: Exec [usp_Get_InterviewResultMaster] 1
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for InterviewResultMaster table
	@CompanyID tinyint=1
	,@InterviewResultID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				InterviewResultID, 
  				InterviewResultText
  		FROM dbo.InterviewResultMaster WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	 InterviewResultID= @InterviewResultID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

