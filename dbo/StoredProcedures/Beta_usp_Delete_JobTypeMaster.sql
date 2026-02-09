


CREATE PROCEDURE [Beta_usp_Delete_JobTypeMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.JobTypeMaster
	-- Parameters	: Exec [usp_Delete_JobTypeMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for JobTypeMaster table
	@CompanyID tinyint=1
	,@JobTypeID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM JobTypeMaster WITH(NOLOCK)
				WHERE JobTypeID = @JobTypeID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM JobTypeMaster
			WHERE JobTypeID = @JobTypeID AND CompanyID=@CompanyID

			SET @ID = @JobTypeID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

