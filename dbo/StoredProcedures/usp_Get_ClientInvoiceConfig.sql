



CREATE PROCEDURE [usp_Get_ClientInvoiceConfig]
	-- =============================================
	-- Author		: SHAILESH DESAI
	-- Create date	: 04-OCT-2018
	-- Description	: ClientInvoiceConfig for individual ClientInvoiceConfigMasterID
	--Parameters	: Exec [usp_Get_ClientInvoiceConfig] @ClientInvoiceConfigMasterID=1
	-- =============================================
	
	@ClientInvoiceConfigMasterID  INT = 0
	,@ClientID  INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF(@ClientInvoiceConfigMasterID <> 0)
		BEGIN
			SELECT ClientInvoiceConfigMasterID
						,ClientID					
						,CICM.InvoiceTermID
						,TermsDays
						,CICM.InvoiceDiscountID
						,DiscountPercentage									
						,CICM.CompanyID
						,CICM.IsPreApplied				
			FROM ClientInvoiceConfigMaster CICM WITH(NOLOCK)			 
			WHERE CICM.ClientInvoiceConfigMasterID = @ClientInvoiceConfigMasterID		
		END
		Else IF(@ClientID <> 0)
		BEGIN
			SELECT ClientInvoiceConfigMasterID
						,ClientID					
						,CICM.InvoiceTermID
						,TermsDays
						,CICM.InvoiceDiscountID
						,DiscountPercentage									
						,CICM.CompanyID
						,CICM.IsPreApplied				
			FROM ClientInvoiceConfigMaster CICM WITH(NOLOCK)			 
			WHERE CICM.ClientID = @ClientID
		END

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

