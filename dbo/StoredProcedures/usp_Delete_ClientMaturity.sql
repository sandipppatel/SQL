

CREATE PROCEDURE [usp_Delete_ClientMaturity]
	-- =============================================
	-- Author: Shailesh Desai
	-- Create date	: 19-10-2016
	-- Description	: Delete ClientMaturity for individual 
	--Parameters	: Exec [Usp_Delete_ClientMaturity] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@ClientMaturityID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM ClientMaturity WITH (NOLOCK)
				WHERE ClientMaturityID = @ClientMaturityID
				)
		BEGIN
			DELETE
			FROM ClientMaturity
			WHERE ClientMaturityID = @ClientMaturityID

			SET @ID = @ClientMaturityID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

