CREATE PROCEDURE [Beta_usp_Get_CompanyMaster]
	-- =============================================
	-- Author: Haresh Kyada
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
			  ,cw.CompanyWebsiteText 
			  ,cl.CompanyLogoID
			  ,cl.CompanyLogoName
			  ,cl.CompanyLogoImage		
			  ,CAK.ClientKey
			   ,CAK.ClientSecret
			   ,CAK.IsActive as IsClientKeyActive	  
		FROM CompanyMaster cm WITH (NOLOCK)
		left outer join CompanyWebsite cw WITH (NOLOCK) on cm.CompanyID=cw.CompanyID		
		left outer join CompanyLogo cl WITH (NOLOCK) on cm.CompanyID=cl.CompanyID
		left outer join ClientApiKey CAK WITH (NOLOCK) on CAK.CompanyID=cm.CompanyID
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
		LEFT JOIN dbo.Beta_vw_AddressDetail am WITH (NOLOCK)
						on am.AddressID=cct.AddressID
		WHERE cct.CompanyID = @CompanyID

		Select csm.CompanyServerID
			  ,csm.ServerName
			  ,csm.Port
			  ,csm.MailProtocolID
			  ,MPM.ProtocolName
			  ,csm.IsSSLRequired
			  ,csm.IsActive
		from CompanyServerMaster csm WITH (NOLOCK)
			inner join MailProtocolMaster MPM WITH (NOLOCK)
				on MPM.MailProtocolID=csm.MailProtocolID
		WHERE csm.CompanyID = @CompanyID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

