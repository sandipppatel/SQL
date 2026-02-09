CREATE PROCEDURE [Usp_Get_VendorMaster]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 18-Jan-16
	-- Description	: Get  Record of dbo.VendorMaster
	--Parameters	: Exec [Usp_Get_VendorMaster] 930
	-- =============================================
	@VendorID INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT VM.VendorID
			,VM.VendorName
			,VM.OrganizationName
			,VM.Email
			,VM.IsSubContractor
			,VM.IsActive
			,VM.VendorTypeID
			,VM.CompanyID
			,VM.IsBlackListed
			,Mobile=stuff(stuff(VM.Mobile, 4, 0, '-'), 8, 0, '-')
			,Office=stuff(stuff(VM.Office, 4, 0, '-'), 8, 0, '-')
			,Fax=stuff(stuff(VM.Fax, 4, 0, '-'), 8, 0, '-')
			,VM.IsSubscribed
			,VM.CreatedBy
			,CreatedDate=CONVERT(VARCHAR(20),VM.CreatedDate,101)
			,VM.ModifiedBy
			,ModifiedDate=CONVERT(VARCHAR(20),VM.ModifiedDate,101)
			,VW.VendorWebsiteText
			,VT.VendorTINumber
			,VAN.VendorAliasText
			,Location=VAD.Address1
			,VAD.ZIPCode        
			,VAD.ZIPCodeID        
			,MainLocation =concat(nullif(VAD.CityName,''),+ ',' + VAD.StateShortName,+ ',' + CNT.CountryShortName)			
			,SubContractor=isnull(STUFF((
						SELECT ', ' + str(sc.ClientID)
						FROM VendorAsSubContractor sc WITH (NOLOCK)
						WHERE sc.VendorID=VM.VendorID
						FOR XML Path('')
						), 1, 1, ''),'') 
        FROM VendorMaster VM WITH (NOLOCK)
			LEFT JOIN VendorAliasName VAN WITH(NOLOCK)
				ON VAN.VendorID=VM.VendorID
			LEFT JOIN VendorTIN VT WITH(NOLOCK)
				ON VT.VendorID=VM.VendorID
			LEFT JOIN VendorWebsite VW WITH(NOLOCK)
				ON VW.VendorID=VM.VendorID
			LEFT JOIN VendorAddressTxn VAT WITH(NOLOCK)
				ON VAT.VendorID=VM.VendorID
			LEFT JOIN vw_AddressDetail VAD WITH(NOLOCK)
				ON VAD.AddressID=VAT.AddressID	
			LEFT JOIN StateMaster SM WITH(NOLOCK)
				ON SM.StateID=VAD.StateID	
			LEFT JOIN CountryMaster CNT WITH(NOLOCK)
				ON CNT.CountryID = SM.CountryID				
		WHERE VM.VendorID=@VendorID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

