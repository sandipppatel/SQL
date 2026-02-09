




CREATE PROCEDURE [Usp_SC_IU_OfferReceivedAdditionalCompensationTxn]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 27 JUL 2022
	-- Description	: Insert or update Offer Received additioonal Compensation	 
	-- =============================================
	@dtTable TT_SC_OfferReceivedAdditionalCompensationTxn  READONLY
	

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
			IF  EXISTS (Select 1 from @dtTable dt where OfferReceivedAdditionalCompensationTxnID = 0)
			BEGIN
				INSERT INTO [dbo].OfferReceivedAdditionalCompensationTxn(
					OfferReceivedInformationID
					,FulfillDate
					,PayRateAmount
					,Notes
					,CreatedBy
					,CreatedDate
					,CompanyID
					,AdditionalCompensationID
					)
				SELECT OfferReceivedInformationID
					,FulfillDate
					,PayRateAmount
					,Notes
					,CreatedBy
					,GETDATE()
					,CompanyID
					,AdditionalCompensationID
				FROM @dtTable WHERE OfferReceivedAdditionalCompensationTxnID=0
			END

			ELSE
			BEGIN
			UPDATE [dbo].OfferReceivedAdditionalCompensationTxn
							SET OfferReceivedInformationID=a.OfferReceivedInformationID
					,FulfillDate=a.FulfillDate
					,PayRateAmount=a.PayRateAmount
					,Notes=a.Notes
					,CompanyID=a.CompanyID
					,AdditionalCompensationID=a.AdditionalCompensationID
						FROM @dtTable a
							WHERE a.OfferReceivedAdditionalCompensationTxnID <> 0
								AND a.OfferReceivedAdditionalCompensationTxnID = OfferReceivedAdditionalCompensationTxn.OfferReceivedAdditionalCompensationTxnID	
				
			END
		SELECT 1;
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

