

CREATE PROCEDURE [Beta_usp_Get_OfferLetterType]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: OfferLetterType for individual OfferLetterTypeID
	--Parameters	: Exec [Usp_Get_OfferLetterType] @OfferLetterTypeID=1
	-- =============================================
	@CompanyID tinyint=1
	,@OfferLetterTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT OfferLetterTypeID
			,OfferLetterTypeText
		FROM OfferLetterType WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 OfferLetterTypeID = @OfferLetterTypeID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

