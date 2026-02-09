-- =============================================
-- Author:		Haresh Kyada
-- Create date: 04-12-2015
-- Description: Insert/update Usp_IU_OfferAcceptedContractTXN
-- Parameters	:	Exec [Usp_IU_OfferAcceptedContractTXN]  
-- =============================================
CREATE PROCEDURE [Usp_IU_OfferAcceptedContractTXN]
	@OfferAcceptedContractTxnID INT=0
	,@ContractOrOfferLetter VARBINARY(MAX)=NULL
	,@OfferAcceptedID INT =0
	,@VendorID INT =NULL
	,@ContractTypeID INT =0
	,@SubContractTypeID INT =0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
			IF @VendorID=0
				BEGIN
					SET @VendorID=NULL
				END					
			IF @ContractTypeID<>0 AND @SubContractTypeID<>0 AND @OfferAcceptedID<>0
				BEGIN						
					IF(NOT EXISTS(SELECT 1 FROM OfferAcceptedContractTxn WITH(NOLOCK) WHERE OfferAcceptedID=@OfferAcceptedID
						--AND ContractTypeID=@ContractTypeID 
						AND SubContractTypeID=@SubContractTypeID))
						BEGIN
							IF @OfferAcceptedContractTxnID=0
								BEGIN
									INSERT INTO OfferAcceptedContractTxn
										(
										OfferAcceptedID,
										ContractOrOfferLetter,
										ContractTypeID,
										SubContractTypeID,
										VendorID
										)
										VALUES
										(
										@OfferAcceptedID,
										@ContractOrOfferLetter,
										@ContractTypeID,
										@SubContractTypeID,
										@VendorID
										)
									SET @OfferAcceptedContractTxnID=IDENT_CURRENT('OfferAcceptedContractTxn')
									SELECT @OfferAcceptedContractTxnID as OfferAcceptedContractTxnID
								END
						END
					ELSE
						BEGIN							
							SELECT @OfferAcceptedContractTxnID=OfferAcceptedContractTxnID FROM OfferAcceptedContractTxn WITH(NOLOCK) WHERE OfferAcceptedID=@OfferAcceptedID
								--AND ContractTypeID=@ContractTypeID 
								AND SubContractTypeID=@SubContractTypeID
							IF @OfferAcceptedContractTxnID<>0
								BEGIN
									UPDATE OfferAcceptedContractTxn 
										SET OfferAcceptedID=@OfferAcceptedID
											,ContractOrOfferLetter=@ContractOrOfferLetter
											,ContractTypeID=@ContractTypeID
											,SubContractTypeID=@SubContractTypeID
											,VendorID=@VendorID
										WHERE OfferAcceptedContractTxnID=@OfferAcceptedContractTxnID					
									SELECT @OfferAcceptedContractTxnID as OfferAcceptedContractTxnID
								END
						END
				END	
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

