CREATE PROCEDURE [dbo].[Beta_usp_GetAll_ClientDomains_PA]
	/*
Author		: Drashti Patel
Created On	: Feb 3rd 2025
Description	: Client Domain list for Powr Automate
Parameters	: EXEC  [dbo].[Beta_usp_GetAll_ClientDomains_PA] 762
*/
@DomainNamesCount INT = 0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON;

			CREATE TABLE #DomainData (
			    Domain NVARCHAR(500),
				ClientID INT,
				ClientName Varchar(500),
				AccountManagerID INT, 
				UserEmail Varchar(500),
				DLEMail Varchar(255)
				--ClientVM Varchar(500),
				--MSP Varchar(500)
			);

			INSERT INTO #DomainData (Domain,ClientID,ClientName,AccountManagerID,UserEmail,DLEMail)--,ClientVM,MSP)
			SELECT DISTINCT Domain, ClientID, ClientName, AccountManagerID, UserEmail, DLEMail FROM --,ClientVM, MSP
			((SELECT DISTINCT CCT.ClientID, CM.ClientName
						,RIGHT(CCT.Email, LEN(CCT.Email) - CHARINDEX('@', CCT.Email)) AS Domain, CH.AccountManagerID, UM.UserEmail, CRA.ClientCRAEmail AS DLEMail--, NULL AS ClientVM, NULL AS MSP
				FROM ClientContactTxn CCT WITH (NOLOCK)
					INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID=CCT.ClientID
					LEFT JOIN ClientHolding CH WITH (NOLOCK) ON CH.ClientID = CM.ClientID
					LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = CH.AccountManagerID
					LEFT JOIN ClientCRA CRA WITH (NOLOCK) ON CRA.ClientID = CM.ClientID
				WHERE CCT.CompanyID=1  AND CCT.IsActive=1 AND CM.IsActive=1)
			UNION ALL 
			(SELECT CM.ClientID,ClientName,RIGHT(Email, LEN(Email) - CHARINDEX('@', Email)) AS Domain, CH.AccountManagerID, UM.UserEmail, CRA.ClientCRAEmail AS DLEMail FROM ClientMaster CM WITH (NOLOCK) --, CPM.ClientPortalName AS ClientVM, MSP.MSPName AS MSP
			 LEFT JOIN ClientHolding CH WITH (NOLOCK) ON CH.ClientID = CM.ClientID
			 LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = CH.AccountManagerID
			 LEFT JOIN ClientPortalMaster CPM WITH (NOLOCK) ON CPM.ClientPortalID = CM.ClientPortalID
			 LEFT JOIN ClientCRA CRA WITH (NOLOCK) ON CRA.ClientID = CM.ClientID
			 --LEFT JOIN MSPMaster MSP WITH (NOLOCK) ON MSP.MSPMasterID = CM.MSPMasterID
				Where CM.ISActive = 1)) AS ClientDomainList
			WHERE domain IS NOT NULL AND domain <>''
			ORDER BY Domain;

			IF(@DomainNamesCount <> (SELECT COUNT(1) FROM #DomainData))
			SELECT * FROM #DomainData  order by UserEmail,domain,ClientID ;
			ELSE
			SELECT 0;

		SET NOCOUNT OFF;
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

