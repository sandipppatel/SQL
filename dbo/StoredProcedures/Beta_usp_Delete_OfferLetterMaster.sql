

CREATE PROCEDURE [Beta_usp_Delete_OfferLetterMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete OfferLetterMaster for individual 
	--Parameters	: Exec [Usp_Delete_OfferLetterMaster] 0
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@OfferLetterID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM OfferLetterMaster WITH (NOLOCK)
				WHERE OfferLetterID = @OfferLetterID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM OfferLetterMaster
			WHERE OfferLetterID = @OfferLetterID AND CompanyID=@CompanyID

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

