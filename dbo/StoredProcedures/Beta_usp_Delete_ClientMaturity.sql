

CREATE PROCEDURE [Beta_usp_Delete_ClientMaturity]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete ClientMaturity for individual 
	--Parameters	: Exec [Usp_Delete_ClientMaturity] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@ClientMaturityID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM ClientMaturity WITH (NOLOCK)
				WHERE ClientMaturityID = @ClientMaturityID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM ClientMaturity
			WHERE ClientMaturityID = @ClientMaturityID AND CompanyID=@CompanyID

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

