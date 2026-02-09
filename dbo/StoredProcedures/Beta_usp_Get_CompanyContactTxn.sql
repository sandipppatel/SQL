

CREATE PROCEDURE [Beta_usp_Get_CompanyContactTxn]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 19-01-2016
	-- Description	: CompanyContactTxn for individual CompanyContactTxnID
	--Parameters	: Exec [Usp_Get_CompanyContactTxn] @CompanyContactTxnID=1
	-- =============================================
	@CompanyContactTxnID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		Select  cct.CompanyContactTxnID
			   ,cct.ContactPersonName
			   ,cct.OfficeNumber
			   ,cct.Fax
			   ,cct.CompanyID
			   ,am.AddressID
			   ,am.Address1
			   ,am.ZIPCode
			   ,am.ZIPCodeID
			   ,isnull(am.CityName,'')+','+isnull(am.StateShortName,'') as FullAddress 
		FROM CompanyContactTxn cct WITH (NOLOCK)
		LEFT JOIN dbo.Beta_vw_AddressDetail am WITH (NOLOCK)
						on am.AddressID=cct.AddressID
		WHERE cct.CompanyContactTxnID = @CompanyContactTxnID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

