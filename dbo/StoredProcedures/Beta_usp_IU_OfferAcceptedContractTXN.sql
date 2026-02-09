CREATE PROCEDURE [Beta_usp_IU_OfferAcceptedContractTXN]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 02/06/20169
-- Description	: Insert or update ContractMaster for individual and generate contract notes as PDF
/*
	Parameters	: Exec [Beta_usp_IU_OfferAcceptedContractTXN] 
*/
-- =============================================
@OfferAcceptedContractTxnID INT=0
,@ContractOrOfferLetter VARBINARY(MAX)=NULL
,@OfferAcceptedID INT =0
,@VendorID INT =NULL
,@ContractTypeID INT =0
,@SubContractTypeID INT =0
,@CompanyID TINYINT = 0
,@PaidHolidays INT=0
,@VacationHolidays INT=0
,@PaymentCycleID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE  @EmploymentOATXNID INT=0,@OfferAcceptedTxnID INT=0
		IF @VendorID=0
				BEGIN
					SET @VendorID=NULL
				END					
			IF @ContractTypeID<>0 AND @SubContractTypeID<>0 AND @OfferAcceptedID<>0
				BEGIN						
					IF(NOT EXISTS(SELECT 1 FROM OfferAcceptedContractTxn WITH(NOLOCK) 
						WHERE OfferAcceptedID=@OfferAcceptedID
							AND SubContractTypeID=@SubContractTypeID
							AND CompanyID=@CompanyID))
						BEGIN
							IF @OfferAcceptedContractTxnID=0
								BEGIN
									INSERT INTO OfferAcceptedContractTxn
										(
										OfferAcceptedID,
										ContractOrOfferLetter,
										ContractTypeID,
										SubContractTypeID,
										VendorID,
										CompanyID,
										PaymentCycleID
										)
										VALUES
										(
										@OfferAcceptedID,
										@ContractOrOfferLetter,
										@ContractTypeID,
										@SubContractTypeID,
										@VendorID
										,@CompanyID
										,@PaymentCycleID
										)
									SET @OfferAcceptedContractTxnID=IDENT_CURRENT('OfferAcceptedContractTxn')
									IF(@OfferAcceptedContractTxnID IS NOT NULL)
									BEGIN
										IF(@PaidHolidays <> 0 AND @VacationHolidays<>0)
										BEGIN
											INSERT INTO InHouseConsultantHolidayTxn(OfferAcceptedContractTxnID,PaidHolidays,VacationHolidays)
											VALUES (@OfferAcceptedContractTxnID,@PaidHolidays,@VacationHolidays)
										END
									END																
								END
						END
					ELSE
						BEGIN							
							SELECT @OfferAcceptedContractTxnID=OfferAcceptedContractTxnID 
								FROM OfferAcceptedContractTxn WITH(NOLOCK) 
									WHERE OfferAcceptedID=@OfferAcceptedID
										AND SubContractTypeID=@SubContractTypeID
										AND CompanyID=@CompanyID
							IF @OfferAcceptedContractTxnID<>0
								BEGIN
									UPDATE OfferAcceptedContractTxn 
										SET OfferAcceptedID=@OfferAcceptedID
											,ContractOrOfferLetter=@ContractOrOfferLetter
											,ContractTypeID=@ContractTypeID
											,SubContractTypeID=@SubContractTypeID
											,VendorID=@VendorID
											,PaymentCycleID=@PaymentCycleID
										WHERE OfferAcceptedContractTxnID=@OfferAcceptedContractTxnID					
											AND CompanyID=@CompanyID
									IF(EXISTS (SELECT 1 FROM InHouseConsultantHolidayTxn WHERE OfferAcceptedContractTxnID=@OfferAcceptedContractTxnID))
									BEGIN
										UPDATE InHouseConsultantHolidayTxn
										SET PaidHolidays=@PaidHolidays,
										VacationHolidays=@VacationHolidays
										WHERE OfferAcceptedContractTxnID=@OfferAcceptedContractTxnID
									END
								END
						END
				END	
			SELECT @OfferAcceptedContractTxnID AS OfferAcceptedContractTxnID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

