


CREATE PROCEDURE [Beta_usp_Delete_InterviewResultMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.InterviewResultMaster
	-- Parameters	: Exec [usp_Delete_InterviewResultMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for InterviewResultMaster
	@CompanyID tinyint=1
	,@InterviewResultID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM InterviewResultMaster WITH(NOLOCK)
				WHERE InterviewResultID = @InterviewResultID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM InterviewResultMaster
			WHERE InterviewResultID = @InterviewResultID AND CompanyID=@CompanyID

			SET @ID = @InterviewResultID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

