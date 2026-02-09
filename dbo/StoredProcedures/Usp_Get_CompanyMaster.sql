CREATE PROCEDURE [Usp_Get_CompanyMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 18-01-2016
	-- Description	: CompanyMaster for individual CompanyID
	--Parameters	: Exec [Usp_Get_CompanyMaster] @CompanyID=1
	-- =============================================
	@CompanyID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT cm.CompanyID
			  ,cm.CompanyCode
			  ,cm.CompanyName
			  ,cm.IsActive
			  ,cms.CompanyMarketingSignatureText
			  ,cw.CompanyWebsiteText 
			  ,cl.CompanyLogoID
			  ,cl.CompanyLogoName
			  ,cl.CompanyLogoImage
			  ,STUFF((SELECT ', ' + CAST(BusinessTypeID AS VARCHAR(10)) 
					  FROM CompanyBusinessTypeTxn cbt
					    WHERE cbt.CompanyID = cm.CompanyID
					  FOR XML PATH(''), TYPE)
			   .value('.','NVARCHAR(MAX)'),1,2,' ') CompanyBusinessTypeTxns
		FROM CompanyMaster cm WITH (NOLOCK)
		left outer join CompanyWebsite cw WITH (NOLOCK) on cm.CompanyID=cw.CompanyID
		left outer join CompanyMarketingSignature cms WITH (NOLOCK) on cm.CompanyID=cms.CompanyID
		left outer join CompanyLogo cl WITH (NOLOCK) on cm.CompanyID=cl.CompanyID
		WHERE cm.CompanyID = @CompanyID

		Select  cct.CompanyContactTxnID
			   ,cct.ContactPersonName
			   ,cct.OfficeNumber
			   ,cct.Fax
			   ,am.Address1
			   ,am.ZIPCode
			   ,am.ZIPCodeID
			   ,isnull(am.CityName,'')+','+isnull(am.StateShortName,'') as FullAddress 
		FROM CompanyContactTxn cct WITH (NOLOCK)
		LEFT JOIN dbo.vw_AddressDetail am WITH (NOLOCK)
						on am.AddressID=cct.AddressID
		WHERE cct.CompanyID = @CompanyID

		Select csm.CompanyServerID
			  ,csm.ServerName
			  ,csm.Port
			  ,csm.IsSMTPOrPOP3
			  ,csm.IsSSLRequired
			  ,csm.IsActive
		from CompanyServerMaster csm WITH (NOLOCK)
		WHERE csm.CompanyID = @CompanyID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

