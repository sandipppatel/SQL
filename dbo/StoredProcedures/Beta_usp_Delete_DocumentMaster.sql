

CREATE PROCEDURE [Beta_usp_Delete_DocumentMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete DocumentMaster for individual 
	--Parameters	: Exec [Usp_Delete_DocumentMaster] 4567
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@DocumentID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM DocumentMaster WITH (NOLOCK)
				WHERE DocumentID = @DocumentID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM DocumentMaster
			WHERE DocumentID = @DocumentID AND CompanyID=@CompanyID

			SET @ID = @DocumentID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

