CREATE PROCEDURE [usp_Get_OfferLetterType]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: OfferLetterType for individual OfferLetterTypeID
	--Parameters	: Exec [Usp_Get_OfferLetterType] @OfferLetterTypeID=1
	-- =============================================
	@OfferLetterTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT OfferLetterTypeID
			,OfferLetterTypeText
		FROM OfferLetterType WITH (NOLOCK)
		WHERE OfferLetterTypeID = @OfferLetterTypeID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

