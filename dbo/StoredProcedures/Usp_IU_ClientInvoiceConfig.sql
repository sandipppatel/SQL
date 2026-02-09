

CREATE PROCEDURE [Usp_IU_ClientInvoiceConfig]
	-- =============================================
	-- Author		: SHAILESH DESAI
	-- Create date	: 04-OCT-2018
	-- Description	: Insert or update ClientInvoiceConfig
	-- Parameters	: Exec [Usp_IU_ClientInvoiceConfig]
	-- =============================================
	
	@ClientInvoiceConfigMasterID INT = 0,
	@ClientID INT = 0,
	@InvoiceTermID INT = 0,
	@TermsDays INT = 0,
	@InvoiceDiscountID INT = 0,
	@DiscountPercentage NUMERIC(9,2) = 0,
	@CreatedORModifiedBy INT = 0,
	@IsPreApplied BIT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT = 0 

		 IF ( NOT EXISTS ( SELECT 1 FROM ClientInvoiceConfigMaster WITH (NOLOCK)
						WHERE  ClientInvoiceConfigMasterID = @ClientInvoiceConfigMasterID
						))
					BEGIN
								 INSERT INTO [dbo].ClientInvoiceConfigMaster
										(ClientID
										,InvoiceTermID
										,TermsDays
										,InvoiceDiscountID
										,DiscountPercentage
										,[CreatedBy]
										,[CreatedDate]
										,IsPreApplied										
										 )
								   VALUES
										(@ClientID
										,@InvoiceTermID
										,@TermsDays
										,@InvoiceDiscountID
										,@DiscountPercentage
										,@CreatedORModifiedBy
										,GETDATE()
										,@IsPreApplied
										)

						SET @ID = IDENT_CURRENT('ClientInvoiceConfigMaster')

					END
			ELSE
					BEGIN				
						UPDATE [dbo].ClientInvoiceConfigMaster
						   SET ClientID = @ClientID
							 ,InvoiceTermID = @InvoiceTermID
							 ,TermsDays = @TermsDays
							 ,InvoiceDiscountID = @InvoiceDiscountID
							 ,DiscountPercentage = @DiscountPercentage
							 ,[ModifiedBy] = @CreatedORModifiedBy
							 ,[ModifiedDate] = GETDATE()
							 ,IsPreApplied = @IsPreApplied
						WHERE  ClientInvoiceConfigMasterID = @ClientInvoiceConfigMasterID
						 
						SELECT @ID = @ClientInvoiceConfigMasterID  

					END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

