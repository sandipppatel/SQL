
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 06-12-2015
-- Description: Insert/update Usp_OfferAcceptedContractTXN_ByOfferAccpeted
-- Parameters	:	Exec [Usp_OfferAcceptedContractTXN_ByOfferAccpeted]  1
-- =============================================
CREATE PROCEDURE [Usp_OfferAcceptedContractTXN_ByOfferAccpeted]
	@OfferAcceptedID INT =0	
	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		SELECT OfferAcceptedContractTxnID,OfferAcceptedID,VendorID,ContractTypeID,SubContractTypeID
			FROM OfferAcceptedContractTXN oTxn WITH(NOLOCK)
				WHERE oTxn.OfferAcceptedID=@OfferAcceptedID

		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

