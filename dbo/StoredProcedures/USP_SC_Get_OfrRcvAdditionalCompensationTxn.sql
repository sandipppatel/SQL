
CREATE PROCEDURE [USP_SC_Get_OfrRcvAdditionalCompensationTxn]
 --=============================================
-- Author		: Aravindhan
-- Create date	: 02-Sep-2022
-- Description	: Get all additional Comp txn 
-- EXEC USP_SC_Get_OfrRcvAdditionalCompensationTxn
-- =============================================
@OfferReceivedInformationID INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
	   [OfferReceivedAdditionalCompensationTxnID]
      ,[OfferReceivedInformationID]
      ,[FulfillDate]
      ,[PayRateAmount]
      ,[Notes]
      ,[CreatedBy]
      ,[CreatedDate]
      ,[CompanyID]
      ,[AdditionalCompensationID]
  FROM [dbo].[OfferReceivedAdditionalCompensationTxn] WITH(NOLOCK)
  WHERE OfferReceivedInformationID = @OfferReceivedInformationID
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

