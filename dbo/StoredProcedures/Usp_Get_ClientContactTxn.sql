

CREATE PROCEDURE [Usp_Get_ClientContactTxn]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 24-Jan-16
	-- Description	: ClientContactTxn for individual ClientContactTxnID
	--Parameters	: Exec [Usp_Get_ClientContactTxn] @ClientContactTxnID=1
	-- =============================================
	@ClientContactTxnID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientContactTxnID
			,ClientID
			,ClientContactName
			,Email
			,ContactNumber=stuff(stuff(ContactNumber, 4, 0, '-'), 8, 0, '-')
			,Title	
			,IsActive
			,ISNULL(Address1,'') AS Address1
			,ISNULL(ZCM.ZipCode,'') AS ZIPCode
			,ISNULL(CM.CityName,'') AS CityName
			,ISNULL(SM.StateShortName,'') AS StateShortName
		FROM ClientContactTxn CCT WITH (NOLOCK)
		LEFT JOIN AddressMaster AM WITH (NOLOCK) ON CCT.AddressID = AM.AddressID
		LEFT JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON  ZCM.ZIPCodeID = AM.ZIPCodeID
		LEFT JOIN CityMaster CM WITH (NOLOCK) ON  CM.CityID = ZCM.CityID
		LEFT JOIN StateMaster SM WITH (NOLOCK) ON  CM.StateID = SM.StateID
		WHERE ClientContactTxnID = @ClientContactTxnID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

