
CREATE PROCEDURE [Usp_Get_ClientMaster]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 24-Jan-16
	-- Description	: ClientMaster for individual ClientID
	--Parameters	: Exec [Usp_Get_ClientMaster] @ClientID=1
	-- =============================================
	@ClientID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT CM.ClientID
			,CM.ClientName
			,CM.CompanyID
			,CM.Email
			,Mobile=stuff(stuff(CM.Mobile, 4, 0, '-'), 8, 0, '-')
			,Office=stuff(stuff(CM.Office, 4, 0, '-'), 8, 0, '-')
			,Fax=stuff(stuff(CM.Fax, 4, 0, '-'), 8, 0, '-')
			,CM.IsDisplayCareerPage
			,CM.IsActive
			,CM.ClientAccountTypeID
			,CM.IsSubmissionConfirmationRequired
			,CM.CoolingOffPeriod
			,Cm.DrugTestCheckUrl
			,CM.BackGroundCheckUrl
			,Location=CA.Address1
			,CA.ZIPCode	
			,CA.ZIPCodeID
			,MainLocation=concat(nullif(CA.CityName,''),+ ',' + CA.StateShortName)
			,web.ClientWebsiteID
			,web.ClientWebsiteText
			,cra.ClientCRAID
			--,cra.CRAID
			,cra.ClientCRAEmail 
			,ch.ClientHoldingID
			,ch.ResourceCoordinatorID
			,ch.AccountManagerID
			,ch.TeamLeadID
			,ch.BusinessDevelopmentManagerID
			,ch.RangamCareID
			,cm.ClientPortalID
			,cm.MSPMasterID
		FROM ClientMaster cm WITH (NOLOCK)
		LEFT OUTER JOIN ClientWebsite web WITH (NOLOCK) ON web.ClientID = cm.ClientID
		LEFT OUTER JOIN ClientAddressTxn catxn  WITH (NOLOCK) 
			ON catxn.ClientID = cm.ClientID	
		LEFT OUTER JOIN vw_AddressDetail CA  WITH (NOLOCK) 
			ON CA.AddressID= catxn.AddressID

		LEFT OUTER JOIN ClientCRA cra WITH (NOLOCK) 
			ON cra.ClientID=cm.ClientID
		LEFT OUTER JOIN ClientHolding ch WITH (NOLOCK) 
			ON ch.ClientID=cm.ClientID
			WHERE cm.ClientID=@ClientID 
	
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

