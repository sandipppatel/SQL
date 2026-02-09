CREATE PROCEDURE [Usp_Get_OfferLetterMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: OfferLetterMaster for individual OfferLetterID
	--Parameters	: Exec [Usp_Get_OfferLetterMaster] @OfferLetterID=1
	-- =============================================
	@OfferLetterID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT OfferLetterID
			,OfferLetterName
			,OfferLetterNote
			,CompanyID
			,IsActive
			,OfferLetterTypeID
		FROM OfferLetterMaster WITH (NOLOCK)
		WHERE OfferLetterID = @OfferLetterID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

