

CREATE PROCEDURE [Beta_usp_GetAll_OfferLetterMaster_Ireland]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 06-Nov-2023
	-- Description	: Get All Record of dbo.OfferLetterMaster For Ireland Contract Generate
	--Parameters	: Exec [Beta_usp_GetAll_OfferLetterMaster_Ireland]
	-- =============================================
	@CompanyID tinyint=1	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT olm.OfferLetterID
			  ,olm.OfferLetterName
			  ,olm.OfferLetterNote
			  ,olm.CompanyID
			  ,olm.IsActive
			  ,olm.OfferLetterTypeID
			  ,oft.OfferLetterTypeText
			  ,cm.CompanyName
			  ,COUNT(0) OVER () AS TotalCount
		FROM OfferLetterMaster olm WITH (NOLOCK)
			 Inner join OfferLetterType oft WITH (NOLOCK) on oft.OfferLetterTypeID=olm.OfferLetterTypeID 
			 Inner join CompanyMaster cm WITH (NOLOCK) on cm.CompanyID=olm.CompanyID 
		WHERE olm.CompanyID=@CompanyID AND CountryID = 3
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

