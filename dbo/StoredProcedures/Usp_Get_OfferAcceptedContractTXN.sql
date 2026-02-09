-- =============================================
-- Author:		Haresh Kyada
-- Create date: 06-12-2015
-- Description: Insert/update Usp_Get_OfferAcceptedContractTXN
-- Parameters	:	Exec [Usp_Get_OfferAcceptedContractTXN]  1
-- =============================================
CREATE PROCEDURE [Usp_Get_OfferAcceptedContractTXN]
	@OfferAcceptedContractTxnID INT =0	
	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		SELECT  OfferAcceptedContractTxnID
		,ContractOrOfferLetter
		,ocTxn.OfferAcceptedID
		,VendorID
		,ContractTypeID
		,SubContractTypeID
		,FileNames=concat(nullif(CM.FirstName,''),+ '_' + CM.LastName)

		FROM OfferAcceptedContractTXN ocTxn WITH(NOLOCK)
			INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
				ON oTxn.OfferAcceptedID=ocTxn.OfferAcceptedID
			INNER JOIN  EmploymentOfferAcceptedTXN eTxn WITH(NOLOCK)
				ON eTxn.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID
			INNER JOIN EmploymentMaster EM WITH(NOLOCK)
				ON em.EmploymentMasterID=eTxn.EmploymentMasterID
			INNER JOIN CandidateMaster CM WITH(NOLOCK)
				ON cm.CandidateID=em.CandidateID
		WHERE ocTxn.OfferAcceptedContractTxnID=@OfferAcceptedContractTxnID

		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

