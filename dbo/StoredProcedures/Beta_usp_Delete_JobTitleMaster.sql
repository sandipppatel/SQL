


CREATE PROCEDURE [Beta_usp_Delete_JobTitleMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.JobTitleMaster
	-- Parameters	: Exec [usp_Delete_JobTitleMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for JobTitleMaster table
	@CompanyID tinyint=1
	,@JobTitleID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM JobTitleMaster WITH(NOLOCK)
				WHERE JobTitleID = @JobTitleID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM JobTitleMaster
			WHERE JobTitleID = @JobTitleID AND CompanyID=@CompanyID

			SET @ID = @JobTitleID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

