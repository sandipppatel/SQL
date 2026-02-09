

CREATE PROCEDURE [Usp_Get_ClientHiringManagerMaster]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 25-Jan-16
	-- Description	: ClientHiringManagerMaster for individual ClientHiringManagerID
	--Parameters	: Exec [Usp_Get_ClientHiringManagerMaster] @ClientHiringManagerID=1
	-- =============================================
	@ClientHiringManagerID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT cm.ClientHiringManagerID
			,ClientHiringManagerName
			,clm.ClientID
			,DepartmentID
			,cm.Title
			,cm.Email
			,Phone=stuff(stuff(Phone, 4, 0, '-'), 8, 0, '-')
			,Fax=stuff(stuff(cm.Fax, 4, 0, '-'), 8, 0, '-')
			,Extension
			,CA.AddressID
			,Location=CA.Address1
			,CA.ZIPCode	
			,CA.ZIPCodeID
			,MainLocation=concat(nullif(CA.CityName,''),+ ',' + CA.StateShortName)
			,clm.ClientName
			,cm.IsActive
		FROM ClientHiringManagerMaster cm WITH (NOLOCK)
		LEFT OUTER JOIN ClientHiringManagerContactTxn catxn  WITH (NOLOCK) 
			ON catxn.ClientHiringManagerID = cm.ClientHiringManagerID
		inner JOIN ClientMaster clm  WITH (NOLOCK) 
			ON clm.ClientID = cm.ClientID
		LEFT OUTER JOIN vw_AddressDetail CA  WITH (NOLOCK) 
			ON CA.AddressID= catxn.AddressID
		WHERE cm.ClientHiringManagerID = @ClientHiringManagerID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

