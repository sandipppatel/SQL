

CREATE PROCEDURE [NotUse_Usp_Get_InvoiceSummaryFromReport]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 21-02-2017
	-- Description	: get specified Client Wise Invoice summary from report.....
	--Parameters	: Exec [Usp_Get_InvoiceSummaryFromReport]  0,2500,20
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@ClientID INT = 0
	,@InvoiceMasterID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;



;with cte
as (
		Select  InvoiceMasterID,
				InvoiceNo,
				InvoiceDate as Date,
				DueDate,
				CASE WHEN (DATEDIFF(DAY,DATEADD(dd,ISNULL(Terms,0),InvoiceDate) ,GETDATE())) > 0 
						THEN 
							(DATEDIFF(DAY,DATEADD(dd,ISNULL(Terms,0),InvoiceDate) ,GETDATE()))
						ELSE 
							0
					END
				AS Aging,
				--0 as Aging,
				Amount,
				OpenBalance = Amount- (select PaymetApplied From InvoiceMaster  WITH (NOLOCK) Where InvoiceMasterID = CID.InvoiceMasterID),
				CID.ClientID,
				CM.ClientName,
				CM.Mobile,
				CM.Fax,
				CM.Email,
				AM.Address1,
				AM.Address2,
				CTM.CityName,
				SM.StateShortName,
				ZM.ZIPCode,
				ISNULL(AM.Address1,'') +' '+ RTRIM(ISNULL(CTM.CityName,'')) +' '+ RTRIM(ISNULL(SM.StateShortName,'')) +' '+ RTRIM(ISNULL(ZM.ZIPCode,'')) as ClientAddress,
				COUNT(1)OVER() AS TotalCount
			FROM vw_ClientAllInvoiceDetail	CID WITH (NOLOCK)	
				INNER JOIN ClientMaster CM WITH (NOLOCK) ON CID.CLIENTID= CM.ClientID
				INNER JOIN ClientAddressTxn CAT WITH (NOLOCK) ON CAT.CLIENTID= CM.ClientID
				INNER JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = CAT.AddressID
				INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID =AM.ZIPCodeID
				INNER JOIN CityMaster CTM WITH (NOLOCK) ON  CTM.CityID = ZM.CityID
				INNER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CTM.StateID
				)

				
				Select  InvoiceMasterID,
				InvoiceNo,
				Date,
				DueDate,
				Aging,
				--0 as Aging,
				Amount,
				OpenBalance,
				ClientID,
				ClientName,
				Mobile,
				Fax,
				Email,
				Address1,
				Address2,
				CityName,
				StateShortName,
				ZIPCode,
				ClientAddress,
				TotalCount
				from cte

				Where 
					InvoiceMasterID = @InvoiceMasterID
					AND ClientID = @ClientID

	 
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

