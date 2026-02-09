


CREATE PROCEDURE [Beta_usp_Delete_JobSearchPriorityMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.JobSearchPriorityMaster
	-- Parameters	: Exec [usp_Delete_JobSearchPriorityMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for JobSearchPriorityMaster table
	@CompanyID tinyint=1
	,@JobSearchPriorityID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM JobSearchPriorityMaster WITH(NOLOCK)
				WHERE JobSearchPriorityID = @JobSearchPriorityID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM JobSearchPriorityMaster
			WHERE JobSearchPriorityID = @JobSearchPriorityID AND CompanyID=@CompanyID

			SET @ID = @JobSearchPriorityID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

