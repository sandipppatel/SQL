
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 10-12-2021
-- Description:	Save PayPal Response Information
-- =============================================
CREATE PROCEDURE[Usp_SC_Insert_PayPalResponse]
@SubscriptionPaypaResponseID AS INT = 0
,@OrderID VARCHAR(100)=NULL
,@SubscriptionID VARCHAR(100)=NULL
,@FacilitatorAccessToken VARCHAR(500)=NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 Insert into SubscriptionPaypalResponse(
			OrderID
			,SubscriptionID
			,FacilitatorAccessToken
			,CreatedDate
			)
		VALUES(
			@OrderID
			,@SubscriptionID
			,@FacilitatorAccessToken
			,GETUTCDATE()
			)
		SET @SubscriptionPaypaResponseID=IDENT_CURRENT('SubscriptionPaypalResponse');	

		SELECT @SubscriptionPaypaResponseID;
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

