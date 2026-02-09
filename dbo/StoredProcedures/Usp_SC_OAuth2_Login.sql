
CREATE PROCEDURE[Usp_SC_OAuth2_Login]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 2022-07-12
-- Description:	OAuth2.0 Login
-- EXEC Usp_SC_OAuth2_Login 'wtcrangam@gmail.com', 'Google'
-- =============================================
@Email AS VARCHAR(250) = NULL,
@Provider AS VARCHAR(25) = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT TOP 1 
			UM.UserID,
			UM.DisplayUserName,
			UM.IsActive,
			UM.UserEmail, 
			UM.WorkPhone AS PhoneNumber,
			CUTxn.ClientID,
			CM.ClientName,
			UPT.ValueText AS HomePagePref,
			AD.FullAddress AS FullAddress,
			AD.ZIPCode,
			RM.RoleID,
			RM.RoleName,
			RM.CompanyUserTypeID,
			CAT.ClientID AS SPClientID,
			LS.TimeZone,
			LS.DateFormat,
			LS.TimeFormat,
			LS.Language,
			CUTxn.ClientHiringManagerID,
			SpUm.UserID AS SourceProsUserId,
			TalentChannelIDs =  (SELECT STUFF((SELECT DISTINCT ',' + CAST(TC.TalentChannelID AS VARCHAR(8)) + '#!#' + TC.DatabaseDisplayName 
									FROM ClientTalentChannelTxn CTCT WITH(NOLOCK) 
									INNER JOIN TalentChannel TC WITH(NOLOCK) ON CTCT.TalentChannelID = TC.TalentChannelID
								WHERE CTCT.IsActive = 1 AND CTCT.ClientID = CM.ClientID 
								FOR XML PATH('')), 1, 1, ''))
			,Identifier=ISNULL(TZ.Identifier,'Eastern Standard Time')
		FROM
			OAuth2Identity OAuth WITH(NOLOCK)
			INNER JOIN UserMaster UM WITH(NOLOCK) ON OAuth.UserID = UM.UserID
			INNER JOIN ClientUserTxn CUTxn WITH(NOLOCK) ON UM.UserID = CUTxn.UserID
			INNER JOIN ClientMaster CM WITH(NOLOCK) ON CUTxn.ClientID = CM.ClientID
			INNER JOIN RoleMaster RM WITH(NOLOCK) ON UM.RoleID = RM.RoleID
			LEFT JOIN UserPreferenceTxn UPT  WITH(NOLOCK) ON UM.UserID = UPT.UserID and UPT.KeyText = 'HomePagePreference'
			LEFT JOIN clientaddresstxn CA on CA.ClientID =CM.ClientID
			LEFT JOIN [vw_SC_AddressDetail] AD on CA.AddressID=AD.AddressID	 
			LEFT JOIN TalentArbor.dbo.ClientAtsTxn CAT WITH(NOLOCK) ON CUTxn.ClientID =  CAT.MappingClientID
			LEFT JOIN LocalSettings LS WITH(NOLOCK) ON LS.USERID = CUTxn.UserID
			LEFT JOIN TimeZone TZ WITH(NOLOCK) ON TZ.Id=LS.TimeZone
			LEFT JOIN TalentArbor.dbo.Usermaster SpUm WITH(NOLOCK) ON SpUm.UserEmail =  Um.UserEmail
		WHERE 
			OAuth.Email = @Email AND OAuth.Provider = @Provider
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

