

CREATE PROCEDURE [Beta_usp_Delete_RefTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete RefTypeMaster for individual 
	--Parameters	: Exec [Usp_Delete_RefTypeMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@RefTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM RefTypeMaster WITH (NOLOCK)
				WHERE RefTypeID = @RefTypeID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM RefTypeMaster
			WHERE RefTypeID = @RefTypeID AND CompanyID=@CompanyID

			SET @ID = @RefTypeID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

