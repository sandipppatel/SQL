


CREATE PROCEDURE [dbo].[Usp_Client_ContactDetails]
	/*
Author		: nikita
Created On	: 29/09/2015
Description	: Client ContactDetails...............
Updated By  : Shailesh Desai Get Record Based on Filter Search on 10-Aug-2017
Parameters	:
			EXEC  [dbo].[Usp_Client_ContactDetails]
				@PageNo = 1,
				@PageSize = 50,
				@ClientID=115		
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@ClientID int =null
	,@SearchString VARCHAR(100) = NULL
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON


		DECLARE @firstRecord INT
		
		SET @firstRecord = (@pageNo - 1) * @pageSize

		
		--SELECT  ClientContactTxnID
		--	,ClientID
		--	,ClientContactName
		--	,Email
		--	,ContactNumber=stuff(stuff(ContactNumber, 4, 0, '-'), 8, 0, '-')	
		--	,CreatedBy
		--	,CreatedDate
		--	,ModifiedBy
		--	,COUNT(ClientContactTxnID) over() AS TotalCount
		-- from ClientContactTxn	with (nolock)
		--where ClientID=@ClientID	
		
		
		
		SELECT  ClientContactTxnID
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
			,CreatedBy
			,CCt.CreatedDate
			,ModifiedBy
			,COUNT(ClientContactTxnID) OVER() AS TotalCount
		FROM ClientContactTxn	CCT WITH (NOLOCK)
		LEFT JOIN AddressMaster AM WITH (NOLOCK) ON CCT.AddressID = AM.AddressID
		LEFT JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON  ZCM.ZIPCodeID = AM.ZIPCodeID
		LEFT JOIN CityMaster CM WITH (NOLOCK) ON  CM.CityID = ZCM.CityID
		LEFT JOIN StateMaster SM WITH (NOLOCK) ON  CM.StateID = SM.StateID
		WHERE ClientID = @ClientID AND	(((@SearchString <> '' AND @SearchString IS NOT NULL)
                                         AND ClientContactName LIKE '%' + @SearchString + '%' 
                           )OR ((@SearchString IS NULL OR  @SearchString = '' )
                                         AND (1 = 1))
                     )
			
		ORDER BY ClientContactTxnID ASC Offset @firstRecord rows
		FETCH NEXT @pageSize rows ONLY;

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

