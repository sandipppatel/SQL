CREATE PROCEDURE [Usp_Delete_OfferLetterMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: Delete OfferLetterMaster for individual 
	--Parameters	: Exec [Usp_Delete_OfferLetterMaster] 0
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@OfferLetterID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM OfferLetterMaster WITH (NOLOCK)
				WHERE OfferLetterID = @OfferLetterID
				)
		BEGIN
			DELETE
			FROM OfferLetterMaster
			WHERE OfferLetterID = @OfferLetterID

			SET @ID = @OfferLetterID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

