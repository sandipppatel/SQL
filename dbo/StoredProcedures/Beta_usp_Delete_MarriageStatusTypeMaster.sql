


CREATE PROCEDURE [Beta_usp_Delete_MarriageStatusTypeMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.MarriageStatusTypeMaster
	-- Parameters	: Exec [usp_Delete_MarriageStatusTypeMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
-- Parameters for MarriageStatusTypeMaster table
	@CompanyID tinyint=1
	,@MarriageStatusTypeID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM MarriageStatusTypeMaster WITH(NOLOCK)
				WHERE MarriageStatusTypeID = @MarriageStatusTypeID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM MarriageStatusTypeMaster
			WHERE MarriageStatusTypeID = @MarriageStatusTypeID AND CompanyID=@CompanyID

			SET @ID = @MarriageStatusTypeID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

