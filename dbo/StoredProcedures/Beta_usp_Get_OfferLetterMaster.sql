

CREATE PROCEDURE [Beta_usp_Get_OfferLetterMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: OfferLetterMaster for individual OfferLetterID
	--Parameters	: Exec [Usp_Get_OfferLetterMaster] @OfferLetterID=1
	-- =============================================
	@CompanyID tinyint=1
	,@OfferLetterID INT = 0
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
		WHERE CompanyID=@CompanyID
			AND	 OfferLetterID = @OfferLetterID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

