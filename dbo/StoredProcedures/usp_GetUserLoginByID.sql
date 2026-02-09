
CREATE PROCEDURE  [usp_GetUserLoginByID]
-- =============================================
-- Author:		Shailesh Desai
-- Create date: 22 Mar 2023
-- Description:get GetUserLogin by Id
-- Parameters	:	Exec [usp_GetUserLoginByID] 2
-- =============================================
-- ==============================================
-- Add the parameters for the stored procedure here	
@UserID    INT           = 0
AS
BEGIN
	BEGIN TRY
			-- SET NOCOUNT ON added to prevent extra result sets from			
			SET NOCOUNT ON;
		
		IF(@UserID<>0)
					
				BEGIN				
			
					SELECT DISTINCT TOP 1 um.UserID,
						um.CompanyID,
						--CASE WHEN @IsDevTeam = 1 THEN 0 ELSE 1 END AS IsTwoStepEnable,
						0 AS IsTwoStepEnable,
						--CASE WHEN ISNULL(Client.IsTwoStepEnableForUser,0) = 0 AND ISNULL(um.IsTwoStepEnable,0) = 0 THEN 0 ELSE 1 END AS IsTwoStepEnable,
						ClientAccountTypeID = um.CompanyID,
						um.UserEmail,
						um.Password,
						LM.LocationName AS OfficeLocation,
						um.RoleID AS RoleID,
						um.IsActive AS IsActive,
						RemoteAccess = um.IsRemote,
						um.IsCallScriptEnabled,
						um.DisplayUserName,
						RM.RoleName,
						um.Extension,
						um.CellPhone,
						um.WorkPhone,
						CASE
							WHEN CUT.ClientID IS NOT NULL
							THEN client.ClientName
							ELSE com.CompanyName
						END AS CompanyName,
						uct.UserCompanyTxnID,
						UserCompanyIsActive = um.IsActive,
						uct.IsDefaultLogin,
						ISNULL(FEM.FromEmailID, 1) AS FromEmailID,
						FromEmail = FEM.Email,
						SMTPUserName = FEM.UserName,
						SMTPPassword = FEM.Password,
						csm.CompanyServerID,
						SMTPServerName = csm.ServerName,
						SMTPPort = csm.Port,
						csm.IsSMTPOrPOP3,
						csm.IsSSLRequired,
						AM.Address1,
						ZM.ZIPCode,
						cm.CityName,
						sm.StateName,
						sm.StateShortName,
						cct.OfficeNumber,
						cct.Fax,
						Cw.CompanyWebsiteText,						
						CUT.ClientID AS ClientID,
						CASE
							WHEN EXISTS
							(
								SELECT 1
								FROM ClientLogoTxn WITH (NOLOCK)
								WHERE ClientID = CUT.ClientID
									AND IsActive = 1
							)
							THEN 1
							ELSE 0
						END AS HasLogo,
						(
							SELECT LogoImage
							FROM ClientLogoTxn WITH (NOLOCK)
							WHERE ClientID = CUT.ClientID
								AND IsActive = 1
						) AS LogoImage,
						(
							SELECT LogoType
							FROM ClientLogoTxn WITH (NOLOCK)
							WHERE ClientID = CUT.ClientID
								AND IsActive = 1
						) AS LogoType,
						(
							SELECT LogoName
							FROM ClientLogoTxn WITH (NOLOCK)
							WHERE ClientID = CUT.ClientID
								AND IsActive = 1
						) AS LogoName,																		
						AllowTraditionalStaffing = ISNULL(CLient.AllowTraditionalStaffing,0) --Added by Ravisha for cab 8457 on 11/10/2022
						,FinanceClientID = (SELECT ISNULL(FCM.FinanceClientID,0) FROM FinanceSourceProsClientMapping FSM WITH(NOLOCK) 
						JOIN FinanceClientMaster FCM WITH(NOLOCK) ON FSM.FinanceClientID = FCM.FinanceClientID 
						WHERE FSM.ClientID = Client.ClientID)
						,UM.PasswordHashEncoded
					FROM UserMaster um WITH (NOLOCK)
						INNER JOIN RoleMaster RM WITH (NOLOCK) ON rm.RoleID = um.RoleID
						LEFT JOIN LocationMaster LM WITH (NOLOCK) ON lm.LocationId = um.LocationId
						LEFT JOIN UserCompanyTxn uct WITH (nolock) ON uct.UserID = um.UserID
						LEFT JOIN FromEmailMaster FEM WITH (nolock) ON FEM.FromEmailID = uct.FromEmailID
																						AND fem.IsActive = 1
						LEFT JOIN CompanyServerMaster csm WITH (nolock) ON csm.CompanyServerID = FEM.CompanyServerID
																							AND csm.IsActive = 1
						LEFT JOIN CompanyMaster com WITH (NOLOCK) ON com.CompanyID = um.CompanyID
						LEFT JOIN CompanyWebsite CW WITH (NOLOCK) ON CW.CompanyID = um.CompanyID
						LEFT JOIN
						(
							SELECT AddressID,
								OfficeNumber,
								Fax,
								CompanyID
							FROM CompanyContactTxn
							WHERE CompanyContactTxnID IN
							(
								SELECT MIN(CompanyContactTxnID)
								FROM CompanyContactTxn
								GROUP BY CompanyID
							)
						) CCT ON CCT.CompanyID = com.CompanyID
						LEFT JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = CCT.AddressID
						LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = am.ZIPCodeID
						LEFT JOIN CityMaster CM WITH (NOLOCK) ON CM.CityID = ZM.CityID
						LEFT JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CM.StateID
						LEFT JOIN ClientUserTxn CUT WITH (NOLOCK) ON CUT.UserID = um.UserID
						LEFT JOIN ClientMaster Client WITH (NOLOCK) ON Client.ClientID = CUT.ClientID AND Client.IsActive = 1
						
					WHERE um.UserID = @UserID;				   
				    
				END		
			
	END TRY
	BEGIN CATCH
		EXEC dbo.uspErrorHandling;
	END CATCH;
END;

GO

